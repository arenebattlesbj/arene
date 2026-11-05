import 'package:arene_mobile/core/network/api_failure.dart';
import 'package:arene_mobile/core/network/notification_api_service.dart';
import 'package:arene_mobile/core/network/token_store.dart';
import 'package:arene_mobile/features/auth/auth_session_provider.dart';
import 'package:arene_mobile/features/auth/data/auth_gateway.dart';
import 'package:arene_mobile/features/auth/domain/auth_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'restaure le compte depuis la session vérifiée par le serveur',
    () async {
      final tokenStore = _MemoryTokenStore()
        ..accessToken = 'access-token'
        ..refreshToken = 'refresh-token';
      const user = AuthenticatedUser(
        id: 'user-1',
        email: 'nova@example.com',
        pseudo: 'Nova',
        roles: ['membre'],
      );
      final container = _container(
        tokenStore: tokenStore,
        gateway: _FakeAuthGateway(user: user),
      );
      addTearDown(container.dispose);

      await container.read(authSessionProvider.notifier).restore();

      expect(container.read(authSessionProvider).user?.id, user.id);
    },
  );

  test('efface une session refusée par le serveur', () async {
    final tokenStore = _MemoryTokenStore()
      ..accessToken = 'access-token'
      ..refreshToken = 'refresh-token';
    final container = _container(
      tokenStore: tokenStore,
      gateway: _FakeAuthGateway(
        currentUserError: const ApiFailure(
          'Session invalide.',
          statusCode: 401,
        ),
      ),
    );
    addTearDown(container.dispose);

    await container.read(authSessionProvider.notifier).restore();

    expect(tokenStore.accessToken, isNull);
    expect(tokenStore.refreshToken, isNull);
    expect(
      container.read(authSessionProvider).errorMessage,
      'Session invalide.',
    );
  });

  test('efface les jetons même si la déconnexion échoue', () async {
    final tokenStore = _MemoryTokenStore()
      ..accessToken = 'access-token'
      ..refreshToken = 'refresh-token';
    final container = _container(
      tokenStore: tokenStore,
      gateway: _FakeAuthGateway(
        logoutError: const ApiFailure('Serveur inaccessible.'),
      ),
    );
    addTearDown(container.dispose);

    await container.read(authSessionProvider.notifier).logout();

    expect(tokenStore.accessToken, isNull);
    expect(tokenStore.refreshToken, isNull);
    expect(
      container.read(authSessionProvider).errorMessage,
      'Serveur inaccessible.',
    );
  });
}

ProviderContainer _container({
  required TokenStore tokenStore,
  required AuthGateway gateway,
}) => ProviderContainer(
  overrides: [
    apiRuntimeConfigProvider.overrideWithValue(
      const ApiRuntimeConfig(baseUrl: 'https://api.arene.test'),
    ),
    tokenStoreProvider.overrideWithValue(tokenStore),
    authGatewayProvider.overrideWith((ref) async => gateway),
    notificationPushTokenServiceProvider.overrideWith(
      (ref) async => _NoopNotificationPushTokenService(),
    ),
  ],
);

class _NoopNotificationPushTokenService
    implements NotificationPushTokenService {
  @override
  Future<void> registerPushToken(String token) async {}

  @override
  Future<void> unregisterPushToken() async {}
}

class _MemoryTokenStore implements TokenStore {
  String? accessToken;
  String? refreshToken;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
  }
}

class _FakeAuthGateway implements AuthGateway {
  const _FakeAuthGateway({
    this.user = const AuthenticatedUser(
      id: 'user-1',
      email: 'nova@example.com',
      pseudo: 'Nova',
      roles: ['membre'],
    ),
    this.currentUserError,
    this.logoutError,
  });

  final AuthenticatedUser user;
  final ApiFailure? currentUserError;
  final ApiFailure? logoutError;

  @override
  Future<AuthenticatedUser> currentUser() async {
    if (currentUserError case final error?) throw error;
    return user;
  }

  @override
  Future<void> logout() async {
    if (logoutError case final error?) throw error;
  }

  @override
  Future<AuthFlowResult> login(String identifier, String password) async =>
      AuthFlowResult.authenticated(user);

  @override
  Future<void> register({
    required String pseudo,
    required String email,
    required String password,
    String? phone,
  }) async {}

  @override
  Future<void> resendVerificationCode(String email) async {}

  @override
  Future<AuthFlowResult> signInWithProvider(SocialProvider provider) async =>
      AuthFlowResult.authenticated(user);

  @override
  Future<AuthenticatedUser> verifyEmail(String email, String code) async =>
      user;

  @override
  Future<AuthFlowResult> verifyLoginChallenge(
    String challengeId,
    String code,
  ) async => AuthFlowResult.authenticated(user);
}
