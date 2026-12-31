package com.smartcoffee.customer

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Context
import android.util.AtomicFile
import android.security.KeyPairGeneratorSpec
import java.io.File
import java.math.BigInteger
import java.nio.charset.StandardCharsets
import java.security.KeyPairGenerator
import java.security.KeyStore
import java.util.Calendar
import javax.crypto.Cipher
import javax.security.auth.x500.X500Principal

class MainActivity : FlutterActivity() {
    private val channelName = "com.smartcoffee.customer/session"
    private val preferencesChannelName = "com.smartcoffee.customer/preferences"
    private val preferencesName = "smart_coffee_customer_preferences"
    private val selectedStoreKey = "selected_store_id"
    private val storeIdPattern = Regex("^[A-Za-z0-9._-]{1,128}$")
    private val keyAlias = "smart-coffee-refresh-cookie"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                try {
                    when (call.method) {
                        "initializeSessionStore" -> result.success(null)
                        "storeRefreshCookie" -> {
                            val value = call.argument<String>("value")
                                ?: throw IllegalArgumentException()
                            val host = call.argument<String>("host")
                                ?: throw IllegalArgumentException()
                            val expiresAt = call.argument<Number>("expiresAt")?.toLong()
                                ?: throw IllegalArgumentException()
                            storeCookie("$value|$expiresAt", host)
                            result.success(null)
                        }
                        "readRefreshCookie" -> result.success(readCookie())
                        "clearRefreshCookie" -> {
                            AtomicFile(File(noBackupFilesDir, "refresh-cookie.bin")).delete()
                            AtomicFile(File(noBackupFilesDir, "refresh-cookie.host")).delete()
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (_: Exception) {
                    result.error("SECURE_SESSION_STORAGE", "Secure session storage failed", null)
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, preferencesChannelName)
            .setMethodCallHandler { call, result ->
                try {
                    val preferences = getSharedPreferences(preferencesName, Context.MODE_PRIVATE)
                    when (call.method) {
                        "readSelectedStoreId" ->
                            result.success(preferences.getString(selectedStoreKey, null))
                        "storeSelectedStoreId" -> {
                            val storeId = call.argument<String>("storeId")
                                ?: throw IllegalArgumentException()
                            if (!storeIdPattern.matches(storeId)) {
                                throw IllegalArgumentException()
                            }
                            if (!preferences.edit().putString(selectedStoreKey, storeId).commit()) {
                                throw IllegalStateException()
                            }
                            result.success(null)
                        }
                        "clearSelectedStoreId" -> {
                            if (!preferences.edit().remove(selectedStoreKey).commit()) {
                                throw IllegalStateException()
                            }
                            result.success(null)
                        }
                        else -> result.notImplemented()
                    }
                } catch (_: Exception) {
                    result.error("STORE_PREFERENCE_STORAGE", "Store preference storage failed", null)
                }
            }
    }

    private fun keyStore(): KeyStore = KeyStore.getInstance("AndroidKeyStore").apply { load(null) }

    private fun ensureKey() {
        if (keyStore().containsAlias(keyAlias)) return
        val start = Calendar.getInstance()
        val end = Calendar.getInstance().apply { add(Calendar.YEAR, 30) }
        val spec = KeyPairGeneratorSpec.Builder(this)
            .setAlias(keyAlias)
            .setSubject(X500Principal("CN=SmartCoffeeRefreshCookie"))
            .setSerialNumber(BigInteger.ONE)
            .setStartDate(start.time)
            .setEndDate(end.time)
            .build()
        KeyPairGenerator.getInstance("RSA", "AndroidKeyStore").apply {
            initialize(spec)
        }.generateKeyPair()
    }

    private fun storeCookie(plain: String, host: String) {
        ensureKey()
        val key = keyStore().getCertificate(keyAlias).publicKey
        val cipher = Cipher.getInstance("RSA/ECB/PKCS1Padding")
        cipher.init(Cipher.ENCRYPT_MODE, key)
        val encrypted = android.util.Base64.encode(
            cipher.doFinal(plain.toByteArray(StandardCharsets.UTF_8)), android.util.Base64.NO_WRAP
        )
        val file = AtomicFile(File(noBackupFilesDir, "refresh-cookie.bin"))
        val stream = file.startWrite()
        try {
            stream.write(encrypted)
            file.finishWrite(stream)
            AtomicFile(File(noBackupFilesDir, "refresh-cookie.host")).let { hostFile ->
                val hostStream = hostFile.startWrite()
                try {
                    hostStream.write(host.toByteArray(StandardCharsets.UTF_8))
                    hostFile.finishWrite(hostStream)
                } catch (error: Exception) {
                    hostFile.failWrite(hostStream)
                    throw error
                }
            }
        } catch (error: Exception) {
            file.failWrite(stream)
            throw error
        }
    }

    private fun readCookie(): Map<String, Any>? {
        val file = File(noBackupFilesDir, "refresh-cookie.bin")
        if (!file.exists()) return null
        val store = keyStore()
        if (!store.containsAlias(keyAlias)) {
            AtomicFile(file).delete()
            return null
        }
        val encrypted = android.util.Base64.decode(file.readBytes(), android.util.Base64.NO_WRAP)
        val cipher = Cipher.getInstance("RSA/ECB/PKCS1Padding")
        cipher.init(Cipher.DECRYPT_MODE, store.getKey(keyAlias, null))
        val value = String(cipher.doFinal(encrypted), StandardCharsets.UTF_8)
        val split = value.lastIndexOf('|')
        if (split <= 0) throw IllegalStateException()
        val hostFile = File(noBackupFilesDir, "refresh-cookie.host")
        if (!hostFile.exists()) throw IllegalStateException()
        return mapOf(
            "value" to value.substring(0, split),
            "expiresAt" to value.substring(split + 1).toLong(),
            "host" to String(hostFile.readBytes(), StandardCharsets.UTF_8)
        )
    }
}
