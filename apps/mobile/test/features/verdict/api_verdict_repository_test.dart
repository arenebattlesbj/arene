import 'dart:convert';
import 'dart:typed_data';

import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/network/arene_network_client.dart';
import 'package:arene_mobile/core/network/token_store.dart';
import 'package:arene_mobile/features/verdict/data/api_verdict_repository.dart';
import 'package:arene_mobile/features/verdict/data/verdict_repository.dart';
import 'package:arene_mobile/features/verdict/domain/official_verdict.dart';
import 'package:arene_mobile/features/verdict/presentation/verdict_hour_page.dart';
import 'package:arene_mobile/features/verdict/presentation/verdict_providers.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

AreneNetworkClient _client(HttpClientAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
    ..httpClientAdapter = adapter;
  return AreneNetworkClient(
    baseUrl: 'https://api.arene.test',
    tokenStore: _MemoryTokenStore(),
    deviceKey: 'device-key-test',
    dio: dio,
  );
}

void main() {
  test('ne lit jamais le résultat d’un paquet scellé', () async {
    final repository = ApiVerdictRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(200, {
              'id': 'verdict-1',
              'sourceType': 'duel',
              'sourceId': 'duel-1',
              'status': 'sealed',
              'revealAt': '2026-10-30T20:00:00.000Z',
              'sealed': {
                'nonce': 'nonce',
                'ciphertext': 'encrypted-result',
                'authTag': 'tag',
              },
            }),
          ),
        ),
      ),
    );

    final verdict = await repository.fetchDuelVerdict('duel-1');

    expect(verdict.status, OfficialVerdictStatus.sealed);
    expect(verdict.winnerId, isNull);
    expect(verdict.votesA, isNull);
    expect(verdict.votesB, isNull);
  });

  test('mappe uniquement le résultat révélé et officiel', () async {
    final repository = ApiVerdictRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(200, {
              'id': 'verdict-1',
              'sourceType': 'duel',
              'sourceId': 'duel-1',
              'status': 'revealed',
              'revealAt': '2026-10-30T20:00:00.000Z',
              'revealedAt': '2026-10-30T20:00:01.000Z',
              'key': 'server-key',
              'result': {
                'sourceType': 'duel',
                'sourceId': 'duel-1',
                'candidateAId': 'candidate-a',
                'candidateBId': 'candidate-b',
                'winnerId': 'candidate-b',
                'votesA': 20,
                'votesB': 21,
                'decisiveVoterIds': ['private-voter-id'],
              },
            }),
          ),
        ),
      ),
    );

    final verdict = await repository.fetchDuelVerdict('duel-1');

    expect(verdict.status, OfficialVerdictStatus.revealed);
    expect(verdict.winnerId, 'candidate-b');
    expect(verdict.votesA, 20);
    expect(verdict.votesB, 21);
  });

  test('conserve l’égalité officielle sans inventer de vainqueur', () async {
    final repository = ApiVerdictRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(200, {
              'id': 'verdict-1',
              'sourceType': 'duel',
              'sourceId': 'duel-1',
              'status': 'revealed',
              'revealAt': '2026-10-30T20:00:00.000Z',
              'revealedAt': '2026-10-30T20:00:01.000Z',
              'key': 'server-key',
              'result': {
                'sourceType': 'duel',
                'sourceId': 'duel-1',
                'candidateAId': 'candidate-a',
                'candidateBId': 'candidate-b',
                'winnerId': null,
                'votesA': 20,
                'votesB': 20,
              },
            }),
          ),
        ),
      ),
    );

    final verdict = await repository.fetchDuelVerdict('duel-1');

    expect(verdict.status, OfficialVerdictStatus.revealed);
    expect(verdict.winnerId, isNull);
    expect(verdict.votesA, 20);
    expect(verdict.votesB, 20);
  });

  test('refuse un résultat qui ne correspond pas au duel demandé', () async {
    final repository = ApiVerdictRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(200, {
              'id': 'verdict-1',
              'sourceType': 'duel',
              'sourceId': 'other-duel',
              'status': 'revealed',
              'revealAt': '2026-10-30T20:00:00.000Z',
              'revealedAt': '2026-10-30T20:00:01.000Z',
              'key': 'server-key',
              'result': {},
            }),
          ),
        ),
      ),
    );

    await expectLater(
      repository.fetchDuelVerdict('duel-1'),
      throwsA(isA<VerdictRepositoryException>()),
    );
  });

  test('signale l’absence de route pour la liste journalière', () async {
    final repository = ApiVerdictRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(404, {'message': 'Route inconnue'}),
          ),
        ),
      ),
    );

    await expectLater(
      repository.fetchDayVerdicts(),
      throwsA(
        isA<VerdictRepositoryException>().having(
          (error) => error.message,
          'message',
          contains('liste des verdicts du jour'),
        ),
      ),
    );
  });

  test('lit le flair actuel depuis le profil renvoyé par le serveur', () async {
    final repository = ApiVerdictRepository(
      Future.value(
        _client(
          _TestAdapter((options) async {
            expect(options.path, '/glory/profile');
            return _jsonResponse(200, {'flair': 38});
          }),
        ),
      ),
    );

    expect(await repository.fetchCurrentFlair(), 38);
  });

  testWidgets(
    'affiche l’indisponibilité serveur sans verdicts de démonstration',
    (tester) async {
      final repository = ApiVerdictRepository(
        Future.value(
          _client(
            _TestAdapter(
              (_) async => _jsonResponse(404, {'message': 'Route inconnue'}),
            ),
          ),
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [verdictRepositoryProvider.overrideWithValue(repository)],
          child: MaterialApp(
            theme: areneTheme(),
            home: const VerdictHourPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('liste des verdicts du jour'), findsOneWidget);
      expect(find.text('Afi · Nova'), findsNothing);
    },
  );
}
