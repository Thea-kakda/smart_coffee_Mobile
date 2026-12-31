import 'package:flutter/services.dart';

import '../application/selected_store_storage.dart';

final class NativeSelectedStoreStorage implements SelectedStoreStorage {
  NativeSelectedStoreStorage({MethodChannel? channel})
    : _channel =
          channel ??
          const MethodChannel('com.smartcoffee.customer/preferences');

  final MethodChannel _channel;

  static final _storeIdPattern = RegExp(r'^[A-Za-z0-9._-]{1,128}$');

  @override
  Future<String?> readSelectedStoreId() async {
    final value = await _channel.invokeMethod<String>('readSelectedStoreId');
    if (value == null || value.isEmpty) return null;
    if (!_storeIdPattern.hasMatch(value)) {
      await clearSelectedStoreId();
      return null;
    }
    return value;
  }

  @override
  Future<void> writeSelectedStoreId(String storeId) async {
    if (!_storeIdPattern.hasMatch(storeId)) {
      throw const FormatException('Invalid selected store identifier.');
    }
    await _channel.invokeMethod<void>('storeSelectedStoreId', {
      'storeId': storeId,
    });
  }

  @override
  Future<void> clearSelectedStoreId() =>
      _channel.invokeMethod<void>('clearSelectedStoreId');
}
