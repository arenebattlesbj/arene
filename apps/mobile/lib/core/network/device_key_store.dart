import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class DeviceKeyStore {
  Future<String> getOrCreate();
}

class SecureDeviceKeyStore implements DeviceKeyStore {
  static const _deviceKeyName = 'device_key';

  final FlutterSecureStorage storage;
  String? _cachedKey;
  Future<String>? _creation;

  SecureDeviceKeyStore({this.storage = const FlutterSecureStorage()});

  @override
  Future<String> getOrCreate() {
    final cached = _cachedKey;
    if (cached != null) return Future.value(cached);

    final pending = _creation;
    if (pending != null) return pending;

    late final Future<String> creation;
    creation = _loadOrCreate().whenComplete(() {
      if (identical(_creation, creation)) _creation = null;
    });
    _creation = creation;
    return creation;
  }

  Future<String> _loadOrCreate() async {
    final storedKey = await storage.read(key: _deviceKeyName);
    if (storedKey != null && storedKey.length >= 32) {
      _cachedKey = storedKey;
      return storedKey;
    }

    final bytes = List<int>.generate(32, (_) => Random.secure().nextInt(256));
    final deviceKey = base64Url.encode(bytes).replaceAll('=', '');
    await storage.write(key: _deviceKeyName, value: deviceKey);
    _cachedKey = deviceKey;
    return deviceKey;
  }
}
