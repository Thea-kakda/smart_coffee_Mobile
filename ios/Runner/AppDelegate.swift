import Flutter
import UIKit
import Security

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "com.smartcoffee.customer/session",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "initializeSessionStore":
          self.initializeSessionStore(result: result)
        case "storeRefreshCookie":
          guard let arguments = call.arguments as? [String: Any],
                let value = arguments["value"] as? String,
                let host = arguments["host"] as? String,
                let expiresAt = arguments["expiresAt"] as? Int64 else {
            result(FlutterError(code: "INVALID_SESSION_DATA", message: nil, details: nil))
            return
          }
          self.storeRefreshCookie("\(value)|\(expiresAt)|\(host.lowercased())", result: result)
        case "readRefreshCookie":
          self.readRefreshCookie(result: result)
        case "clearRefreshCookie":
          self.clearRefreshCookie(result: result)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
      let preferencesChannel = FlutterMethodChannel(
        name: "com.smartcoffee.customer/preferences",
        binaryMessenger: controller.binaryMessenger
      )
      preferencesChannel.setMethodCallHandler { call, result in
        self.handlePreferences(call: call, result: result)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private let keychainService = "com.smartcoffee.customer.refresh-session"
  private let keychainAccount = "refresh-cookie"
  private let selectedStoreKey = "selected_store_id"
  private let storeIdPattern = "^[A-Za-z0-9._-]{1,128}$"

  private func handlePreferences(call: FlutterMethodCall, result: FlutterResult) {
    let defaults = UserDefaults.standard
    switch call.method {
    case "readSelectedStoreId":
      result(defaults.string(forKey: selectedStoreKey))
    case "storeSelectedStoreId":
      guard let arguments = call.arguments as? [String: Any],
            let storeId = arguments["storeId"] as? String,
            storeId.range(of: storeIdPattern, options: .regularExpression) != nil else {
        result(FlutterError(code: "INVALID_STORE_ID", message: nil, details: nil))
        return
      }
      defaults.set(storeId, forKey: selectedStoreKey)
      result(nil)
    case "clearSelectedStoreId":
      defaults.removeObject(forKey: selectedStoreKey)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func initializeSessionStore(result: FlutterResult) {
    do {
      let manager = FileManager.default
      let support = try manager.url(
        for: .applicationSupportDirectory,
        in: .userDomainMask,
        appropriateFor: nil,
        create: true
      )
      try manager.createDirectory(at: support, withIntermediateDirectories: true)
      var values = URLResourceValues()
      values.isExcludedFromBackup = true
      var excludedSupport = support
      try excludedSupport.setResourceValues(values)
      let marker = support.appendingPathComponent("session-store-v1")
      if !manager.fileExists(atPath: marker.path) {
        _ = SecItemDelete(baseQuery() as CFDictionary)
        try Data([1]).write(to: marker, options: .atomic)
      }
      result(nil)
    } catch {
      result(FlutterError(code: "SECURE_SESSION_STORAGE", message: nil, details: nil))
    }
  }

  private func baseQuery() -> [String: Any] {
    [kSecClass as String: kSecClassGenericPassword,
     kSecAttrService as String: keychainService,
     kSecAttrAccount as String: keychainAccount]
  }

  private func storeRefreshCookie(_ value: String, result: FlutterResult) {
    guard let data = value.data(using: .utf8) else {
      result(FlutterError(code: "SECURE_SESSION_STORAGE", message: nil, details: nil))
      return
    }
    let query = baseQuery()
    let attributes: [String: Any] = [
      kSecValueData as String: data,
      kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
    ]
    let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
    let finalStatus: OSStatus
    if status == errSecItemNotFound {
      var add = query
      attributes.forEach { add[$0.key] = $0.value }
      finalStatus = SecItemAdd(add as CFDictionary, nil)
    } else {
      finalStatus = status
    }
    result(finalStatus == errSecSuccess ? nil : FlutterError(
      code: "SECURE_SESSION_STORAGE", message: nil, details: nil
    ))
  }

  private func readRefreshCookie(result: FlutterResult) {
    var query = baseQuery()
    query[kSecReturnData as String] = true
    query[kSecMatchLimit as String] = kSecMatchLimitOne
    var item: CFTypeRef?
    let status = SecItemCopyMatching(query as CFDictionary, &item)
    guard status == errSecSuccess, let data = item as? Data,
          let value = String(data: data, encoding: .utf8),
          let lastSplit = value.lastIndex(of: "|"),
          let previousSplit = value[..<lastSplit].lastIndex(of: "|"),
          let expiry = Int64(value[value.index(after: previousSplit)..<lastSplit]) else {
      if status == errSecItemNotFound { result(nil) }
      else { result(FlutterError(code: "SECURE_SESSION_STORAGE", message: nil, details: nil)) }
      return
    }
    result(["value": String(value[..<previousSplit]),
            "expiresAt": expiry,
            "host": String(value[value.index(after: lastSplit)...])])
  }

  private func clearRefreshCookie(result: FlutterResult) {
    let status = SecItemDelete(baseQuery() as CFDictionary)
    result(status == errSecSuccess || status == errSecItemNotFound ? nil : FlutterError(
      code: "SECURE_SESSION_STORAGE", message: nil, details: nil
    ))
  }
}
