import 'dart:convert';
import 'dart:typed_data';

import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/network/arene_network_client.dart';
import 'package:arene_mobile/core/network/token_store.dart';
import 'package:arene_mobile/features/duels/domain/duel.dart';
import 'package:arene_mobile/features/verdict/data/api_verdict_repository.dart';
import 'package:arene_mobile/features/verdict/data/verdict_repository.dart';
import 'package:arene_mobile/features/verdict/domain/official_verdict.dart';
import 'package:arene_mobile/features/verdict/domain/verdict.dart';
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
              'myVoteCandidateId': 'candidate-b',
              'isDecisiveVoter': true,
              'predictionCorrect': true,
              'flairEarned': 20,
              'badgesEarned': [
                {
                  'code': 'voter-decisive-voice',
                  'family': 'voter',
                  'name': 'Voix décisive',
                },
              ],
              'duel': {
                'id': 'duel-1',
                'question': 'Quel talent fera vibrer l’arène ?',
                'category': 'Danse',
                'votingClosesAt': '2026-10-30T19:55:00.000Z',
                'verdictAt': '2026-10-30T20:00:00.000Z',
                'candidates': [
                  {
                    'id': 'candidate-a',
                    'name': 'Zenith',
                    'camp': 'A',
                    'campName': 'Les Lions',
                    'campColorId': 'electric_blue',
                    'profilePictureUrl': 'https://media.test/zenith',
                  },
                  {
                    'id': 'candidate-b',
                    'name': 'Nova',
                    'camp': 'B',
                    'campName': 'Les Étoiles',
                    'campColorId': 'lagoon',
                    'profilePictureUrl': 'https://media.test/nova',
                    'media': {
                      'mediaType': 'image',
                      'variants': {'image': 'https://media.test/nova-image'},
                    },
                  },
                ],
              },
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
    expect(verdict.duel?.campA.name, 'Zenith');
    expect(verdict.duel?.campA.campName, 'Les Lions');
    expect(verdict.duel?.campB.campColorId, 'lagoon');
    expect(verdict.duel?.campB.profilePictureUrl, 'https://media.test/nova');
    expect(verdict.duel?.campB.mediaType, DuelMediaType.image);
    expect(verdict.duel?.campB.imageUrl, 'https://media.test/nova-image');
    expect(verdict.myVoteCandidateId, 'candidate-b');
    expect(verdict.isDecisiveVoter, isTrue);
    expect(verdict.predictionCorrect, isTrue);
    expect(verdict.flairEarned, 20);
    expect(verdict.badgesEarned.single.code, 'voter-decisive-voice');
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

  test(
    'charge toutes les pages du jour avec les résultats et le résumé serveur',
    () async {
      var requestCount = 0;
      final repository = ApiVerdictRepository(
        Future.value(
          _client(
            _TestAdapter((options) async {
              requestCount++;
              expect(options.path, '/verdicts/today');
              expect(options.queryParameters['limit'], 50);
              if (requestCount == 1) {
                expect(options.queryParameters['cursor'], isNull);
                return _jsonResponse(200, {
                  'items': [
                    _dayVerdict(
                      id: 'duel-1',
                      status: 'pending',
                      winnerId: null,
                    ),
                  ],
                  'nextCursor': 'next-page',
                  'summary': _daySummary,
                });
              }
              expect(options.queryParameters['cursor'], 'next-page');
              return _jsonResponse(200, {
                'items': [
                  _dayVerdict(
                    id: 'duel-2',
                    status: 'revealed',
                    winnerId: 'nova',
                  ),
                ],
                'nextCursor': null,
                'summary': _daySummary,
              });
            }),
          ),
        ),
      );

      final day = await repository.fetchDayVerdicts();
      expect(requestCount, 2);
      expect(day.items, hasLength(2));
      expect(day.items.first.status, VerdictDayStatus.pending);
      expect(day.items.first.winner, isNull);
      expect(day.items.last.status, VerdictDayStatus.revealed);
      expect(day.items.last.winner?.name, 'Nova');
      expect(day.items.last.winner?.campColorId, 'lagoon');
      expect(
        day.items.last.winner?.profilePictureUrl,
        'https://media.test/nova',
      );
      expect(day.summary.text, _daySummary['text']);
      expect(day.summary.flairEarned, 40);
    },
  );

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
          overrides: [
            verdictRepositoryProvider.overrideWithValue(repository),
            verdictClockProvider.overrideWithValue(
              () => DateTime.utc(2026, 11, 5, 20),
            ),
          ],
          child: MaterialApp(
            theme: areneTheme(),
            home: const VerdictHourPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
      expect(find.text('Afi · Nova'), findsNothing);
    },
  );
}

const _daySummary = {
  'correctPredictions': 2,
  'totalPredictions': 3,
  'flairEarned': 40,
  'text': 'Tu avais vu juste 2 fois sur 3 · +40 flair',
};

Map<String, Object?> _dayVerdict({
  required String id,
  required String status,
  required String? winnerId,
}) => {
  'id': 'verdict-$id',
  'sourceType': 'duel',
  'sourceId': id,
  'status': status,
  'revealAt': '2026-11-05T20:00:00.000Z',
  'duel': {
    'id': id,
    'question': 'Qui va gagner ?',
    'category': 'Danse',
    'votingClosesAt': '2026-11-05T19:55:00.000Z',
    'verdictAt': '2026-11-05T20:00:00.000Z',
    'candidates': [
      {
        'id': 'zenith',
        'name': 'Zenith',
        'camp': 'A',
        'campName': 'Les Lions',
        'campColorId': 'electric_blue',
        'profilePictureUrl': 'https://media.test/zenith',
      },
      {
        'id': 'nova',
        'name': 'Nova',
        'camp': 'B',
        'campName': 'Les Étoiles',
        'campColorId': 'lagoon',
        'profilePictureUrl': 'https://media.test/nova',
      },
    ],
  },
  'myVoteCandidateId': 'nova',
  'isDecisiveVoter': false,
  if (status == 'revealed') ...{
    'result': {
      'sourceType': 'duel',
      'sourceId': id,
      'candidateAId': 'zenith',
      'candidateBId': 'nova',
      'winnerId': winnerId,
      'votesA': 986,
      'votesB': 1200,
      'voteMargin': 214,
    },
    'predictionCorrect': true,
    'flairEarned': 10,
    'badgesEarned': [],
  },
};
