import 'dart:convert';
import 'dart:typed_data';

import 'package:arene_mobile/core/network/arene_network_client.dart';
import 'package:arene_mobile/core/network/api_failure.dart';
import 'package:arene_mobile/core/network/notification_api_service.dart';
import 'package:arene_mobile/core/network/token_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryTokenStore implements TokenStore {
  @override
  Future<String?> readAccessToken() async => 'access-token';

  @override
  Future<String?> readRefreshToken() async => null;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {}

  @override
  Future<void> clear() async {}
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

Dio _dio(HttpClientAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
      ..httpClientAdapter = adapter;

void main() {
  test('charge la première page avec la route générée', () async {
    RequestOptions? request;
    final adapter = _TestAdapter((options) async {
      request = options;
      return _jsonResponse(200, {
        'items': [_notificationJson()],
        'nextCursor': 'cursor-2',
      });
    });
    final dio = _dio(adapter);
    final service = ApiNotificationApiService(
      AreneNetworkClient(
        baseUrl: 'https://api.arene.test',
        tokenStore: _MemoryTokenStore(),
        deviceKey: 'device-key-test',
        dio: dio,
        refreshDio: _dio(
          _TestAdapter((options) async => _jsonResponse(200, {})),
        ),
      ),
    );

    final page = await service.loadInbox(limit: 20);

    expect(request?.path, '/notifications');
    expect(request?.queryParameters, {'limit': 20, 'filter': 'all'});
    expect(request?.headers['Authorization'], 'Bearer access-token');
    expect(page.items.single.id, 'notification-1');
    expect(page.nextCursor, 'cursor-2');
  });

  test(
    'transmet le curseur à la page suivante via le Dio authentifié',
    () async {
      RequestOptions? request;
      final adapter = _TestAdapter((options) async {
        request = options;
        return _jsonResponse(200, {
          'items': [_notificationJson(id: 'notification-2')],
          'nextCursor': null,
        });
      });
      final service = ApiNotificationApiService(
        AreneNetworkClient(
          baseUrl: 'https://api.arene.test',
          tokenStore: _MemoryTokenStore(),
          deviceKey: 'device-key-test',
          dio: _dio(adapter),
          refreshDio: _dio(
            _TestAdapter((options) async => _jsonResponse(200, {})),
          ),
        ),
      );

      final page = await service.loadInbox(cursor: 'cursor-2', limit: 20);

      expect(request?.path, '/notifications');
      expect(request?.queryParameters, {
        'limit': 20,
        'filter': 'all',
        'cursor': 'cursor-2',
      });
      expect(page.items.single.id, 'notification-2');
      expect(page.nextCursor, isNull);
    },
  );

  test('signale une page paginée invalide', () async {
    final service = ApiNotificationApiService(
      AreneNetworkClient(
        baseUrl: 'https://api.arene.test',
        tokenStore: _MemoryTokenStore(),
        deviceKey: 'device-key-test',
        dio: _dio(
          _TestAdapter(
            (options) async => _jsonResponse(200, {
              'items': [_notificationJson()..['createdAt'] = 'invalid-date'],
              'nextCursor': null,
            }),
          ),
        ),
        refreshDio: _dio(
          _TestAdapter((options) async => _jsonResponse(200, {})),
        ),
      ),
    );

    await expectLater(
      service.loadInbox(cursor: 'cursor-2'),
      throwsA(
        isA<ApiFailure>().having(
          (failure) => failure.message,
          'message',
          'Le serveur a renvoyé une notification invalide.',
        ),
      ),
    );
  });

  test('conserve les catégories de préférences futures inconnues', () async {
    final adapter = _TestAdapter((options) async {
      expect(options.path, '/notifications/preferences');
      return _jsonResponse(200, {
        'items': [
          {'category': 'badge', 'pushEnabled': true},
          {'category': 'future_category', 'pushEnabled': false},
        ],
      });
    });
    final service = ApiNotificationApiService(
      AreneNetworkClient(
        baseUrl: 'https://api.arene.test',
        tokenStore: _MemoryTokenStore(),
        deviceKey: 'device-key-test',
        dio: _dio(adapter),
        refreshDio: _dio(
          _TestAdapter((options) async => _jsonResponse(200, {})),
        ),
      ),
    );

    final preferences = await service.loadPreferences();

    expect(preferences.map((item) => item.category), [
      'badge',
      'future_category',
    ]);
    expect(preferences.last.pushEnabled, isFalse);
  });

  test('envoie une préférence puis expose les routes de lecture', () async {
    final requests = <RequestOptions>[];
    final adapter = _TestAdapter((options) async {
      requests.add(options);
      if (options.path == '/notifications/preferences') {
        return _jsonResponse(200, {'items': []});
      }
      if (options.path == '/notifications/notification-1/read') {
        return _jsonResponse(200, {'read': true});
      }
      if (options.path == '/notifications/read-all') {
        return _jsonResponse(200, {'updated': 1});
      }
      return _jsonResponse(404, {'message': 'Route inconnue.'});
    });
    final service = ApiNotificationApiService(
      AreneNetworkClient(
        baseUrl: 'https://api.arene.test',
        tokenStore: _MemoryTokenStore(),
        deviceKey: 'device-key-test',
        dio: _dio(adapter),
        refreshDio: _dio(
          _TestAdapter((options) async => _jsonResponse(200, {})),
        ),
      ),
    );

    await service.setPreference(category: 'future_category', pushEnabled: true);
    await service.markRead('notification-1');
    await service.markAllRead();

    expect(requests[0].method, 'PATCH');
    expect(requests[0].data, {
      'category': 'future_category',
      'pushEnabled': true,
    });
    expect(requests.map((request) => request.path), [
      '/notifications/preferences',
      '/notifications/notification-1/read',
      '/notifications/read-all',
    ]);
  });

  test('traduit les erreurs de l’API sans renvoyer une boîte vide', () async {
    final service = ApiNotificationApiService(
      AreneNetworkClient(
        baseUrl: 'https://api.arene.test',
        tokenStore: _MemoryTokenStore(),
        deviceKey: 'device-key-test',
        dio: _dio(
          _TestAdapter(
            (options) async =>
                _jsonResponse(503, {'message': 'Service indisponible.'}),
          ),
        ),
        refreshDio: _dio(
          _TestAdapter((options) async => _jsonResponse(200, {})),
        ),
      ),
    );

    await expectLater(
      service.loadInbox(),
      throwsA(
        isA<ApiFailure>().having(
          (failure) => failure.message,
          'message',
          'Service indisponible.',
        ),
      ),
    );
  });
}

Map<String, dynamic> _notificationJson({String id = 'notification-1'}) => {
  'id': id,
  'category': 'duel_verdict',
  'title': 'Le verdict approche',
  'body': 'Le résultat sera révélé à 21 h.',
  'routeType': 'duel',
  'routeId': 'duel-1',
  'createdAt': '2026-11-01T10:00:00.000Z',
  'readAt': null,
};
