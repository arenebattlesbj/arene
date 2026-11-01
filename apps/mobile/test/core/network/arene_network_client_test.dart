import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:arene_mobile/core/network/api_failure.dart';
import 'package:arene_mobile/core/network/arene_network_client.dart';
import 'package:arene_mobile/core/network/token_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

typedef _ResponseHandler = Future<ResponseBody> Function(
  RequestOptions options,
);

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

class _TestAdapter implements HttpClientAdapter {
  final _ResponseHandler respond;

  _TestAdapter(this.respond);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return respond(options);
  }

  @override
  void close({bool force = false}) {}
}

Dio _dio(HttpClientAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
      ..httpClientAdapter = adapter;

ResponseBody _jsonResponse(int status, Object? body) => ResponseBody.fromString(
  jsonEncode(body),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

void main() {
  group('AreneNetworkClient', () {
    test('ajoute le jeton d’accès aux requêtes protégées', () async {
      final store = _MemoryTokenStore()..accessToken = 'access-1';
      RequestOptions? sent;
      final adapter = _TestAdapter((options) async {
        sent = options;
        return _jsonResponse(200, {'ok': true});
      });
      final client = AreneNetworkClient(
        baseUrl: 'https://api.arene.test',
        tokenStore: store,
        deviceKey: 'device-key-123456',
        dio: _dio(adapter),
        refreshDio: _dio(adapter),
      );

      await client.dio.get<void>('/battles');

      expect(sent?.headers['Authorization'], 'Bearer access-1');
      expect(client.api.dio, same(client.dio));
    });

    test('renouvelle une session refusée puis rejoue la requête', () async {
      final store = _MemoryTokenStore()
        ..accessToken = 'access-old'
        ..refreshToken = 'refresh-old';
      var protectedRequests = 0;
      var refreshRequests = 0;
      final adapter = _TestAdapter((options) async {
        if (options.path == '/auth/renouveler') {
          refreshRequests += 1;
          expect(options.data, {
            'refreshToken': 'refresh-old',
            'deviceKey': 'device-key-123456',
          });
          return _jsonResponse(200, {
            'accessToken': 'access-new',
            'refreshToken': 'refresh-new',
            'expiresIn': 900,
          });
        }
        protectedRequests += 1;
        if (options.headers['Authorization'] == 'Bearer access-new') {
          return _jsonResponse(200, {'ok': true});
        }
        return _jsonResponse(401, {'message': 'Jeton invalide.'});
      });
      final client = AreneNetworkClient(
        baseUrl: 'https://api.arene.test',
        tokenStore: store,
        deviceKey: 'device-key-123456',
        dio: _dio(adapter),
        refreshDio: _dio(adapter),
      );

      await client.dio.get<void>('/battles');

      expect(refreshRequests, 1);
      expect(protectedRequests, 2);
      expect(store.accessToken, 'access-new');
      expect(store.refreshToken, 'refresh-new');
    });

    test(
      'partage le même renouvellement entre des réponses 401 simultanées',
      () async {
        final store = _MemoryTokenStore()
          ..accessToken = 'access-old'
          ..refreshToken = 'refresh-old';
        var refreshRequests = 0;
        final adapter = _TestAdapter((options) async {
          if (options.path == '/auth/renouveler') {
            refreshRequests += 1;
            await Future<void>.delayed(const Duration(milliseconds: 20));
            return _jsonResponse(200, {
              'accessToken': 'access-new',
              'refreshToken': 'refresh-new',
              'expiresIn': 900,
            });
          }
          if (options.headers['Authorization'] == 'Bearer access-new') {
            return _jsonResponse(200, {'ok': true});
          }
          return _jsonResponse(401, {'message': 'Jeton invalide.'});
        });
        final client = AreneNetworkClient(
          baseUrl: 'https://api.arene.test',
          tokenStore: store,
          deviceKey: 'device-key-123456',
          dio: _dio(adapter),
          refreshDio: _dio(adapter),
        );

        await Future.wait([
          client.dio.get<void>('/battles/one'),
          client.dio.get<void>('/battles/two'),
        ]);

        expect(refreshRequests, 1);
        expect(store.accessToken, 'access-new');
      },
    );

    test(
      'efface les jetons et signale explicitement un renouvellement refusé',
      () async {
        final store = _MemoryTokenStore()
          ..accessToken = 'access-old'
          ..refreshToken = 'refresh-invalid';
        final adapter = _TestAdapter((options) async {
          if (options.path == '/auth/renouveler') {
            return _jsonResponse(401, {
              'message': 'Jeton de renouvellement révoqué.',
            });
          }
          return _jsonResponse(401, {'message': 'Jeton invalide.'});
        });
        final client = AreneNetworkClient(
          baseUrl: 'https://api.arene.test',
          tokenStore: store,
          deviceKey: 'device-key-123456',
          dio: _dio(adapter),
          refreshDio: _dio(adapter),
        );

        await expectLater(
          client.dio.get<void>('/battles'),
          throwsA(
            isA<DioException>().having(
              (error) => error.error,
              'erreur',
              isA<ApiFailure>().having(
                (failure) => failure.message,
                'message',
                'Jeton de renouvellement révoqué.',
              ),
            ),
          ),
        );

        expect(store.accessToken, isNull);
        expect(store.refreshToken, isNull);
      },
    );

    test(
      'révoque localement avant de demander la déconnexion au serveur',
      () async {
        final store = _MemoryTokenStore()
          ..accessToken = 'access-1'
          ..refreshToken = 'refresh-1';
        RequestOptions? logoutRequest;
        final adapter = _TestAdapter((options) async {
          logoutRequest = options;
          expect(store.accessToken, isNull);
          expect(store.refreshToken, isNull);
          return ResponseBody.fromString('', 204);
        });
        final client = AreneNetworkClient(
          baseUrl: 'https://api.arene.test',
          tokenStore: store,
          deviceKey: 'device-key-123456',
          dio: _dio(adapter),
          refreshDio: _dio(adapter),
        );

        await client.logout();

        expect(logoutRequest?.path, '/auth/deconnexion');
        expect(logoutRequest?.data, {'refreshToken': 'refresh-1'});
      },
    );
  });

  group('ApiFailure', () {
    test('traduit les erreurs réseau courantes en français', () {
      final failure = ApiFailure.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/battles'),
          type: DioExceptionType.connectionTimeout,
        ),
      );

      expect(failure.message, 'La connexion prend trop de temps. Réessaie.');
    });

    test('conserve le message métier fourni par le serveur', () {
      final failure = ApiFailure.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/battles'),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/battles'),
            statusCode: 409,
            data: {
              'code': 'BATTLE_NOT_READY',
              'message': 'La bataille n’est pas prête.',
            },
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      expect(failure.statusCode, 409);
      expect(failure.message, 'La bataille n’est pas prête.');
    });

    test('ne masque pas un message serveur inattendu', () {
      final failure = ApiFailure.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/battles'),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/battles'),
            statusCode: 503,
            data: {'message': 'Service de base temporairement indisponible.'},
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      expect(failure.message, 'Service de base temporairement indisponible.');
    });
  });
}
