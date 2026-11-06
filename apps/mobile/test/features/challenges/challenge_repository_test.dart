import 'dart:convert';
import 'dart:typed_data';

import 'package:arene_mobile/core/network/arene_network_client.dart';
import 'package:arene_mobile/core/network/token_store.dart';
import 'package:arene_mobile/features/challenges/data/challenge_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('le partage utilise l’adresse configurée du serveur', () async {
    final token = 'a' * 43;
    final adapter = _ShareAdapter(token);
    final dio = Dio(BaseOptions(baseUrl: 'https://public.arene.test/api/v1'))
      ..httpClientAdapter = adapter;
    final client = AreneNetworkClient(
      baseUrl: 'https://public.arene.test/api/v1',
      tokenStore: _MemoryTokenStore(),
      deviceKey: 'challenge-test-device',
      dio: dio,
      refreshDio: Dio(BaseOptions(baseUrl: 'https://public.arene.test')),
    );
    final repository = ApiChallengeRepository(Future.value(client));

    expect(
      await repository.createShareLink(),
      'https://public.arene.test/defis?partage=$token',
    );
    expect(adapter.request?.path, '/challenges/shares');
    expect(adapter.request?.headers['idempotency-key'], isNotEmpty);
  });
}

class _MemoryTokenStore implements TokenStore {
  @override
  Future<String?> readAccessToken() async => null;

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

class _ShareAdapter implements HttpClientAdapter {
  _ShareAdapter(this.token);

  final String token;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode({'shareId': 'share-id', 'token': token}),
      201,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
