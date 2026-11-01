import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_failure.dart';
import 'arene_network_client.dart';
import 'device_key_store.dart';
import 'token_store.dart';

final networkTokenStoreProvider = Provider<TokenStore>(
  (ref) => SecureTokenStore(),
);

final networkDeviceKeyStoreProvider = Provider<DeviceKeyStore>(
  (ref) => SecureDeviceKeyStore(),
);

final areneNetworkClientProvider = FutureProvider<AreneNetworkClient>((
  ref,
) async {
  final baseUrl = _validatedBaseUrl(
    const String.fromEnvironment('ARENE_API_BASE_URL'),
  );
  final tokenStore = ref.watch(networkTokenStoreProvider);
  final deviceKey = await ref
      .watch(networkDeviceKeyStoreProvider)
      .getOrCreate();
  return AreneNetworkClient(
    baseUrl: baseUrl,
    tokenStore: tokenStore,
    deviceKey: deviceKey,
  );
}, retry: (_, _) => null);

String _validatedBaseUrl(String baseUrl) {
  final value = baseUrl.trim();
  final uri = Uri.tryParse(value);
  final localHttpHost = const {
    'localhost',
    '127.0.0.1',
    '10.0.2.2',
    '::1',
  }.contains(uri?.host);
  if (uri == null ||
      !uri.hasScheme ||
      !uri.hasAuthority ||
      uri.host.isEmpty ||
      (uri.scheme != 'https' &&
          !(kDebugMode && uri.scheme == 'http' && localHttpHost)) ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment) {
    throw const ApiFailure(
      'L’URL de l’API est absente ou invalide. Configure ARENE_API_BASE_URL.',
    );
  }
  return value.replaceFirst(RegExp(r'/+$'), '');
}
