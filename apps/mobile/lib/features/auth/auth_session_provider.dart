import 'package:arene_api_client/arene_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_failure.dart';
import '../../core/network/arene_network_client.dart';
import '../../core/network/device_key_store.dart';
import '../../core/network/token_store.dart';
import '../../core/network/notification_api_service.dart';
import 'data/auth_gateway.dart';
import 'data/identity_sign_in_gateway.dart';
import 'data/password_recovery_gateway.dart';
import 'domain/auth_session.dart';

final apiRuntimeConfigProvider = Provider<ApiRuntimeConfig>(
  (ref) => const ApiRuntimeConfig(
    baseUrl: String.fromEnvironment('ARENE_API_BASE_URL'),
  ),
);

final tokenStoreProvider = Provider<TokenStore>((ref) => SecureTokenStore());

final deviceKeyStoreProvider = Provider<DeviceKeyStore>(
  (ref) => SecureDeviceKeyStore(),
);

final identitySignInGatewayProvider = Provider<IdentitySignInGateway>(
  (ref) => NativeIdentitySignInGateway(),
);

final authGatewayProvider = FutureProvider<AuthGateway>((ref) async {
  final baseUrl = ref.read(apiRuntimeConfigProvider).validatedBaseUrl();
  final tokenStore = ref.read(tokenStoreProvider);
  final deviceKey = await ref.read(deviceKeyStoreProvider).getOrCreate();
  return ApiAuthGateway(
    client: AreneNetworkClient(
      baseUrl: baseUrl,
      tokenStore: tokenStore,
      deviceKey: deviceKey,
    ),
    tokenStore: tokenStore,
    deviceKey: deviceKey,
    identitySignInGateway: ref.read(identitySignInGatewayProvider),
  );
});

final passwordRecoveryGatewayProvider = Provider<PasswordRecoveryGateway>((
  ref,
) {
  final baseUrl = ref.read(apiRuntimeConfigProvider).validatedBaseUrl();
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );
  return ApiPasswordRecoveryGateway(
    api: AreneApiClient(dio: dio).getAuthentificationApi(),
  );
});

final authSessionProvider =
    NotifierProvider<AuthSessionController, AuthSessionState>(
      AuthSessionController.new,
    );

class AuthSessionController extends Notifier<AuthSessionState> {
  @override
  AuthSessionState build() => const AuthSessionState();

  Future<void> restore() async {
    final config = ref.read(apiRuntimeConfigProvider);
    if (!config.isConfigured) return;

    final tokenStore = ref.read(tokenStoreProvider);
    final accessToken = await tokenStore.readAccessToken();
    final refreshToken = await tokenStore.readRefreshToken();
    if ((accessToken == null || accessToken.isEmpty) &&
        (refreshToken == null || refreshToken.isEmpty)) {
      return;
    }

    state = const AuthSessionState(isLoading: true);
    try {
      final gateway = await ref.read(authGatewayProvider.future);
      state = AuthSessionState(user: await gateway.currentUser());
    } on ApiFailure catch (failure) {
      if (failure.statusCode == 401 || failure.statusCode == 403) {
        await tokenStore.clear();
      }
      state = AuthSessionState(errorMessage: failure.message);
    } finally {
      if (state.isLoading) state = state.copyWith(isLoading: false);
    }
  }

  Future<void> login(String identifier, String password) async {
    await _runFlow((gateway) => gateway.login(identifier, password));
  }

  Future<void> signInWithProvider(SocialProvider provider) async {
    await _runFlow((gateway) => gateway.signInWithProvider(provider));
  }

  Future<void> register({
    required String pseudo,
    required String email,
    required String password,
    String? phone,
  }) async {
    if (state.isLoading) return;
    state = const AuthSessionState(isLoading: true);
    try {
      await (await _gateway()).register(
        pseudo: pseudo,
        email: email,
        password: password,
        phone: phone,
      );
      state = AuthSessionState(pendingEmail: email);
    } on ApiFailure catch (failure) {
      state = AuthSessionState(errorMessage: failure.message);
    } finally {
      if (state.isLoading) state = state.copyWith(isLoading: false);
    }
  }

  Future<void> verifyEmail(String email, String code) async {
    if (state.isLoading) return;
    state = const AuthSessionState(isLoading: true);
    try {
      final user = await (await _gateway()).verifyEmail(email, code);
      state = AuthSessionState(user: user);
    } on ApiFailure catch (failure) {
      state = AuthSessionState(
        errorMessage: failure.message,
        pendingEmail: email,
      );
    } finally {
      if (state.isLoading) state = state.copyWith(isLoading: false);
    }
  }

  Future<bool> resendVerificationCode(String email) async {
    if (state.isLoading) return false;
    state = AuthSessionState(isLoading: true, pendingEmail: email);
    try {
      await (await _gateway()).resendVerificationCode(email);
      state = AuthSessionState(pendingEmail: email);
      return true;
    } on ApiFailure catch (failure) {
      state = AuthSessionState(
        errorMessage: failure.message,
        pendingEmail: email,
      );
      return false;
    } finally {
      if (state.isLoading) state = state.copyWith(isLoading: false);
    }
  }

  Future<void> verifyLoginChallenge(
    PendingLoginChallenge challenge,
    String code,
  ) async {
    if (state.isLoading) return;
    state = const AuthSessionState(isLoading: true);
    try {
      final result = await (await _gateway()).verifyLoginChallenge(
        challenge.challengeId,
        code,
      );
      state = _stateFromResult(result);
    } on ApiFailure catch (failure) {
      state = AuthSessionState(
        errorMessage: failure.message,
        pendingChallenge: challenge,
      );
    } finally {
      if (state.isLoading) state = state.copyWith(isLoading: false);
    }
  }

  Future<void> logout() async {
    if (state.isLoading) return;
    state = const AuthSessionState(isLoading: true);
    final tokenStore = ref.read(tokenStoreProvider);
    ApiFailure? failure;
    try {
      if (!ref.read(apiRuntimeConfigProvider).isConfigured) {
        await tokenStore.clear();
      } else {
        try {
          await (await ref.read(notificationPushTokenServiceProvider.future))
              .unregisterPushToken();
        } on ApiFailure catch (error) {
          failure = error;
        }
        try {
          await (await _gateway()).logout();
        } on ApiFailure catch (error) {
          failure ??= error;
          await tokenStore.clear();
        }
      }
    } on ApiFailure catch (error) {
      failure = error;
      await tokenStore.clear();
    } finally {
      state = AuthSessionState(errorMessage: failure?.message);
    }
  }

  Future<void> _runFlow(
    Future<AuthFlowResult> Function(AuthGateway gateway) action,
  ) async {
    if (state.isLoading) return;
    state = const AuthSessionState(isLoading: true);
    try {
      final result = await action(await _gateway());
      state = _stateFromResult(result);
    } on ApiFailure catch (failure) {
      state = AuthSessionState(errorMessage: failure.message);
    } finally {
      if (state.isLoading) state = state.copyWith(isLoading: false);
    }
  }

  Future<AuthGateway> _gateway() {
    ref.read(apiRuntimeConfigProvider).validatedBaseUrl();
    return ref.read(authGatewayProvider.future);
  }

  static AuthSessionState _stateFromResult(AuthFlowResult result) {
    if (result.cancelled) return const AuthSessionState();
    if (result.user != null) return AuthSessionState(user: result.user);
    if (result.challenge != null) {
      return AuthSessionState(pendingChallenge: result.challenge);
    }
    if (result.pendingEmail != null) {
      return AuthSessionState(pendingEmail: result.pendingEmail);
    }
    throw StateError('Le résultat d’authentification est incomplet.');
  }
}

class ApiRuntimeConfig {
  const ApiRuntimeConfig({required this.baseUrl});

  final String baseUrl;

  bool get isConfigured => baseUrl.trim().isNotEmpty;

  String validatedBaseUrl() {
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
}
