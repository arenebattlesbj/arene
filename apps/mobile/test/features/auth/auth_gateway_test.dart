import 'dart:convert';
import 'dart:typed_data';

import 'package:arene_mobile/core/network/arene_network_client.dart';
import 'package:arene_mobile/core/network/token_store.dart';
import 'package:arene_mobile/features/auth/data/auth_gateway.dart';
import 'package:arene_mobile/features/auth/data/identity_sign_in_gateway.dart';
import 'package:arene_mobile/features/auth/domain/auth_session.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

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

class _FakeIdentitySignInGateway implements IdentitySignInGateway {
  const _FakeIdentitySignInGateway(this.token);

  final String? token;

  @override
  Future<String?> acquireToken(SocialProvider provider) async => token;
}

class _TestAdapter implements HttpClientAdapter {
  _TestAdapter(this.respond);

  final Future<ResponseBody> Function(RequestOptions options) respond;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => respond(options);

  @override
  void close({bool force = false}) {}
}

ResponseBody _jsonResponse(int status, Object body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

Map<String, dynamic> _meResponse() => {
  'id': 'user-1',
  'email': 'nova@example.com',
  'emailVerifiedAt': '2026-10-30T12:00:00.000Z',
  'pseudo': 'Nova',
  'phone': null,
  'createdAt': '2026-10-29T12:00:00.000Z',
  'roles': ['membre'],
};

/// Réponses réelles du serveur : des jetons, ou bien un défi de double
/// vérification, jamais les deux à la fois (oneOf dans OpenAPI).
/// Formes exactes renvoyées par le serveur (OpenAPI : oneOf) : des jetons seuls,
/// ou un défi seul. Jamais un objet qui contient les deux.
Map<String, dynamic> _loginResponse({
  bool requiresTwoFactor = false,
  String accessToken = 'access-test',
  String refreshToken = 'refresh-test',
  String challengeId = '',
  String emailMasked = '',
}) => requiresTwoFactor
    ? {
        'requiresTwoFactor': true,
        'challengeId': challengeId,
        'emailMasked': emailMasked,
      }
    : {
        'accessToken': accessToken,
        'refreshToken': refreshToken,
        'expiresIn': 900,
      };

void main() {
  group('ApiAuthGateway', () {
    test('connecte, persiste les jetons et charge le compte serveur', () async {
      final store = _MemoryTokenStore();
      RequestOptions? loginRequest;
      RequestOptions? profileRequest;
      final adapter = _TestAdapter((options) async {
        if (options.path == '/auth/connexion') {
          loginRequest = options;
          return _jsonResponse(201, _loginResponse());
        }
        if (options.path == '/moi') {
          profileRequest = options;
          return _jsonResponse(200, _meResponse());
        }
        throw StateError('Route inattendue : ${options.path}');
      });
      final gateway = ApiAuthGateway(
        client: AreneNetworkClient(
          baseUrl: 'https://api.arene.test',
          tokenStore: store,
          deviceKey: 'device-key-test-123456789012345',
          dio: Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
            ..httpClientAdapter = adapter,
          refreshDio: Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
            ..httpClientAdapter = adapter,
        ),
        tokenStore: store,
        deviceKey: 'device-key-test-123456789012345',
        identitySignInGateway: const _FakeIdentitySignInGateway(null),
      );

      final result = await gateway.login('nova@example.com', 'password-123');

      expect(result.user?.id, 'user-1');
      expect(result.challenge, isNull);
      expect(store.accessToken, 'access-test');
      expect(store.refreshToken, 'refresh-test');
      final body = jsonDecode(loginRequest!.data as String) as Map;
      expect(body['identifier'], 'nova@example.com');
      expect(body['password'], 'password-123');
      expect(body['deviceKey'], 'device-key-test-123456789012345');
      expect(profileRequest?.headers['Authorization'], isNotNull);
    });

    test('ne persiste aucun jeton avant la fin du défi de connexion', () async {
      final store = _MemoryTokenStore();
      var profileRequested = false;
      final adapter = _TestAdapter((options) async {
        if (options.path == '/auth/connexion') {
          return _jsonResponse(
            201,
            _loginResponse(
              requiresTwoFactor: true,
              accessToken: '',
              refreshToken: '',
              challengeId: 'challenge-1',
              emailMasked: 'n***@example.com',
            ),
          );
        }
        profileRequested = true;
        throw StateError('Le profil ne doit pas être chargé avant le défi.');
      });
      final gateway = _gateway(store, adapter);

      final result = await gateway.login('nova@example.com', 'password-123');

      expect(result.user, isNull);
      expect(result.challenge?.challengeId, 'challenge-1');
      expect(store.accessToken, isNull);
      expect(store.refreshToken, isNull);
      expect(profileRequested, isFalse);
    });

    test('vérifie l’adresse e-mail avant de créer une session', () async {
      final store = _MemoryTokenStore();
      RequestOptions? verificationRequest;
      final adapter = _TestAdapter((options) async {
        if (options.path == '/auth/verification') {
          verificationRequest = options;
          return _jsonResponse(200, {
            'accessToken': 'access-verified',
            'refreshToken': 'refresh-verified',
            'expiresIn': 900,
          });
        }
        if (options.path == '/moi') return _jsonResponse(200, _meResponse());
        throw StateError('Route inattendue : ${options.path}');
      });
      final gateway = _gateway(store, adapter);

      final user = await gateway.verifyEmail('nova@example.com', '123456');

      expect(user.email, 'nova@example.com');
      expect(store.accessToken, 'access-verified');
      final body = jsonDecode(verificationRequest!.data as String) as Map;
      expect(body, {'email': 'nova@example.com', 'code': '123456'});
    });

    test(
      'inscrit l’appareil et le téléphone facultatif auprès du serveur',
      () async {
        final store = _MemoryTokenStore();
        RequestOptions? registrationRequest;
        final adapter = _TestAdapter((options) async {
          registrationRequest = options;
          return _jsonResponse(201, {
            'message': 'Code de vérification envoyé.',
          });
        });
        final gateway = _gateway(store, adapter);

        await gateway.register(
          pseudo: 'Nova',
          email: 'nova@example.com',
          password: 'password-123',
          phone: '+22997000000',
        );

        final body = jsonDecode(registrationRequest!.data as String) as Map;
        expect(registrationRequest?.path, '/auth/inscription');
        expect(body['pseudo'], 'Nova');
        expect(body['email'], 'nova@example.com');
        expect(body['phone'], '+22997000000');
        expect(body['deviceKey'], 'device-key-test-123456789012345');
        expect(store.accessToken, isNull);
      },
    );

    test('renvoie le code de vérification à l’adresse saisie', () async {
      final store = _MemoryTokenStore();
      RequestOptions? resendRequest;
      final adapter = _TestAdapter((options) async {
        resendRequest = options;
        return _jsonResponse(202, {
          'message':
              'Si cette adresse peut être vérifiée, un code sera envoyé.',
        });
      });
      final gateway = _gateway(store, adapter);

      await gateway.resendVerificationCode('nova@example.com');

      expect(resendRequest?.path, '/auth/verification/renvoyer');
      final requestBody = resendRequest!.data;
      final body = requestBody is String
          ? jsonDecode(requestBody) as Map
          : requestBody as Map;
      expect(body, {'email': 'nova@example.com'});
    });

    test(
      'demande la vérification à la connexion sans créer de session',
      () async {
        final store = _MemoryTokenStore();
        final adapter = _TestAdapter((options) async {
          expect(options.path, '/auth/connexion');
          return _jsonResponse(403, {
            'code': 'EMAIL_NOT_VERIFIED',
            'email': 'nova@example.com',
          });
        });
        final gateway = _gateway(store, adapter);

        final result = await gateway.login('nova@example.com', 'password-123');

        expect(result.pendingEmail, 'nova@example.com');
        expect(result.user, isNull);
        expect(store.accessToken, isNull);
        expect(store.refreshToken, isNull);
      },
    );

    test('termine le défi avant de persister les jetons', () async {
      final store = _MemoryTokenStore();
      RequestOptions? challengeRequest;
      final adapter = _TestAdapter((options) async {
        if (options.path == '/auth/connexion/verification') {
          challengeRequest = options;
          return _jsonResponse(200, {
            'accessToken': 'access-challenge',
            'refreshToken': 'refresh-challenge',
            'expiresIn': 900,
          });
        }
        return _jsonResponse(200, _meResponse());
      });

      final result = await _gateway(
        store,
        adapter,
      ).verifyLoginChallenge('challenge-1', '123456');

      expect(result.user?.id, 'user-1');
      expect(store.accessToken, 'access-challenge');
      final body = jsonDecode(challengeRequest!.data as String) as Map;
      expect(body, {'challengeId': 'challenge-1', 'code': '123456'});
    });

    test('échange le jeton Google avec le serveur', () async {
      final store = _MemoryTokenStore();
      RequestOptions? providerRequest;
      final adapter = _TestAdapter((options) async {
        if (options.path == '/auth/google') {
          providerRequest = options;
          return _jsonResponse(201, _loginResponse());
        }
        if (options.path == '/moi') return _jsonResponse(200, _meResponse());
        throw StateError('Route inattendue : ${options.path}');
      });
      final gateway = ApiAuthGateway(
        client: AreneNetworkClient(
          baseUrl: 'https://api.arene.test',
          tokenStore: store,
          deviceKey: 'device-key-test-123456789012345',
          dio: Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
            ..httpClientAdapter = adapter,
          refreshDio: Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
            ..httpClientAdapter = adapter,
        ),
        tokenStore: store,
        deviceKey: 'device-key-test-123456789012345',
        identitySignInGateway: const _FakeIdentitySignInGateway(
          'google-id-token-test',
        ),
      );

      final result = await gateway.signInWithProvider(SocialProvider.google);

      expect(result.user?.id, 'user-1');
      final body = jsonDecode(providerRequest!.data as String) as Map;
      expect(body['token'], 'google-id-token-test');
      expect(body['deviceKey'], 'device-key-test-123456789012345');
    });

    test('échange le jeton Facebook avec le serveur', () async {
      final store = _MemoryTokenStore();
      RequestOptions? providerRequest;
      final adapter = _TestAdapter((options) async {
        if (options.path == '/auth/facebook') {
          providerRequest = options;
          return _jsonResponse(201, _loginResponse());
        }
        if (options.path == '/moi') return _jsonResponse(200, _meResponse());
        throw StateError('Route inattendue : ${options.path}');
      });
      final gateway = ApiAuthGateway(
        client: AreneNetworkClient(
          baseUrl: 'https://api.arene.test',
          tokenStore: store,
          deviceKey: 'device-key-test-123456789012345',
          dio: Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
            ..httpClientAdapter = adapter,
          refreshDio: Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
            ..httpClientAdapter = adapter,
        ),
        tokenStore: store,
        deviceKey: 'device-key-test-123456789012345',
        identitySignInGateway: const _FakeIdentitySignInGateway(
          'facebook-access-token-test',
        ),
      );

      final result = await gateway.signInWithProvider(SocialProvider.facebook);

      expect(result.user?.id, 'user-1');
      final body = jsonDecode(providerRequest!.data as String) as Map;
      expect(providerRequest?.path, '/auth/facebook');
      expect(body['token'], 'facebook-access-token-test');
      expect(body['deviceKey'], 'device-key-test-123456789012345');
    });
  });
}

ApiAuthGateway _gateway(_MemoryTokenStore store, HttpClientAdapter adapter) =>
    ApiAuthGateway(
      client: AreneNetworkClient(
        baseUrl: 'https://api.arene.test',
        tokenStore: store,
        deviceKey: 'device-key-test-123456789012345',
        dio: Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
          ..httpClientAdapter = adapter,
        refreshDio: Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
          ..httpClientAdapter = adapter,
      ),
      tokenStore: store,
      deviceKey: 'device-key-test-123456789012345',
      identitySignInGateway: const _FakeIdentitySignInGateway(null),
    );
