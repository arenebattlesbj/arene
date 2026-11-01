import 'package:arene_mobile/core/network/device_key_store.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'conserve la même clé appareil entre les accès et les restaurations',
    () async {
      final storage = _MemorySecureStorage();
      final firstStore = SecureDeviceKeyStore(storage: storage);

      final firstKey = await firstStore.getOrCreate();
      final concurrentKeys = await Future.wait([
        firstStore.getOrCreate(),
        firstStore.getOrCreate(),
      ]);
      final restoredKey = await SecureDeviceKeyStore(storage: storage)
          .getOrCreate();

      expect(firstKey, hasLength(43));
      expect(concurrentKeys, [firstKey, firstKey]);
      expect(restoredKey, firstKey);
      expect(storage.values, {'device_key': firstKey});
    },
  );
}

class _MemorySecureStorage extends FlutterSecureStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }
}
