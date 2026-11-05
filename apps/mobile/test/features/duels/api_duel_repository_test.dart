import 'dart:convert';
import 'dart:typed_data';

import 'package:arene_mobile/core/network/arene_network_client.dart';
import 'package:arene_mobile/core/network/token_store.dart';
import 'package:arene_mobile/features/duels/data/api_duel_repository.dart';
import 'package:arene_mobile/features/duels/data/duel_repository.dart';
import 'package:arene_mobile/features/duels/data/feed_repository.dart';
import 'package:arene_mobile/features/duels/domain/duel.dart';
import 'package:dio/dio.dart';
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
  final refreshDio = Dio(BaseOptions(baseUrl: 'https://api.arene.test'));
  return AreneNetworkClient(
    baseUrl: 'https://api.arene.test',
    tokenStore: _MemoryTokenStore(),
    deviceKey: 'device-key-test',
    dio: dio,
    refreshDio: refreshDio,
  );
}

void main() {
  test('mappe une page de duels et son état de vote personnel', () async {
    final repository = ApiDuelRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(200, {
              'items': [_duelJson(selectedCandidateId: 'candidate-a')],
              'nextCursor': null,
            }),
          ),
        ),
      ),
    );

    final duels = await repository.fetchDuels();

    expect(duels, hasLength(1));
    expect(duels.single.campA.name, 'Afi');
    expect(duels.single.campA.campName, 'Les Éclairs');
    expect(duels.single.campA.campColorId, 'violet');
    expect(duels.single.selectedCandidateId, 'candidate-a');
    expect(duels.single.trend, isNull);
    expect(duels.single.verdictTime, '21 h');
  });

  test(
    'mappe le pronostic enregistré par le serveur et son état ouvert',
    () async {
      final repository = ApiDuelRepository(
        Future.value(
          _client(
            _TestAdapter(
              (_) async => _jsonResponse(200, {
                'items': [_duelJson(pronosticCandidateId: 'candidate-b')],
                'nextCursor': null,
              }),
            ),
          ),
        ),
      );

      final duel = (await repository.fetchDuels()).single;

      expect(duel.pronosticCandidateId, 'candidate-b');
      expect(duel.predictionAvailable, isTrue);
    },
  );

  test('envoie un pronostic et vérifie la confirmation serveur', () async {
    RequestOptions? request;
    final repository = ApiDuelRepository(
      Future.value(
        _client(
          _TestAdapter((options) async {
            request = options;
            return _jsonResponse(201, {
              'duelId': 'duel-1',
              'candidateId': 'candidate-a',
              'recorded': true,
            });
          }),
        ),
      ),
    );

    await repository.submitPrediction('duel-1', 'candidate-a');

    expect(request?.path, '/duels/duel-1/pronostics');
    expect(request?.method, 'POST');
    expect(request?.data, {'candidateId': 'candidate-a'});
  });

  test('ne transforme pas un refus serveur de pronostic en succès', () async {
    final repository = ApiDuelRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(409, {
              'message': 'Ton pronostic est déjà enregistré.',
            }),
          ),
        ),
      ),
    );

    await expectLater(
      repository.submitPrediction('duel-1', 'candidate-a'),
      throwsA(isA<DuelRepositoryException>()),
    );
  });

  test('transmet le curseur serveur pour la page suivante des Duels', () async {
    RequestOptions? request;
    final repository = ApiDuelRepository(
      Future.value(
        _client(
          _TestAdapter((options) async {
            request = options;
            return _jsonResponse(200, {
              'items': [_duelJson()],
              'nextCursor': 'next-duels',
            });
          }),
        ),
      ),
    );

    final page = await repository.fetchDuelsPage('cursor-1');

    expect(request?.path, '/duels');
    expect(request?.queryParameters['cursor'], 'cursor-1');
    expect(page.items, hasLength(1));
    expect(page.nextCursor, 'next-duels');
  });

  test('transmet au modèle le lien signé du média image', () async {
    final duel = _duelJson();
    final candidates = duel['candidates']! as List<Object?>;
    final firstCandidate = Map<String, Object?>.from(candidates.first! as Map)
      ..['media'] = {
        'mediaId': 'media-a',
        'mediaType': 'image',
        'width': 640,
        'height': 480,
        'durationSeconds': null,
        'variants': {'image': 'https://media.arene.test/signed/photo'},
      };
    duel['candidates'] = [firstCandidate, candidates.last];
    final repository = ApiDuelRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(200, {
              'items': [duel],
              'nextCursor': null,
            }),
          ),
        ),
      ),
    );

    final result = await repository.fetchDuels();

    expect(
      result.single.campA.imageUrl,
      'https://media.arene.test/signed/photo',
    );
  });

  test('mappe la variante vidéo signée de plus faible résolution', () async {
    final duel = _duelJson();
    final candidates = duel['candidates']! as List<Object?>;
    final firstCandidate = Map<String, Object?>.from(candidates.first! as Map)
      ..['media'] = {
        'mediaId': 'media-a',
        'mediaType': 'video',
        'width': 640,
        'height': 480,
        'durationSeconds': 12,
        'variants': {
          'poster': 'https://media.arene.test/signed/video-poster.jpg',
          '720p': 'https://media.arene.test/signed/video-720',
          '360p': 'https://media.arene.test/signed/video-360',
        },
      };
    duel['candidates'] = [firstCandidate, candidates.last];
    final repository = ApiDuelRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(200, {
              'items': [duel],
              'nextCursor': null,
            }),
          ),
        ),
      ),
    );

    final result = await repository.fetchDuels();

    expect(result.single.campA.mediaType, DuelMediaType.video);
    expect(
      result.single.campA.videoUrl,
      'https://media.arene.test/signed/video-360',
    );
    expect(
      result.single.campA.posterUrl,
      'https://media.arene.test/signed/video-poster.jpg',
    );
  });

  test('rejette une URL vidéo qui n’est pas HTTPS', () async {
    final duel = _duelJson();
    final candidates = duel['candidates']! as List<Object?>;
    final firstCandidate = Map<String, Object?>.from(candidates.first! as Map)
      ..['media'] = {
        'mediaId': 'media-a',
        'mediaType': 'video',
        'width': 640,
        'height': 480,
        'durationSeconds': 12,
        'variants': {'360p': 'http://media.arene.test/video'},
      };
    duel['candidates'] = [firstCandidate, candidates.last];
    final repository = ApiDuelRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(200, {
              'items': [duel],
              'nextCursor': null,
            }),
          ),
        ),
      ),
    );

    await expectLater(
      repository.fetchDuels(),
      throwsA(isA<DuelRepositoryException>()),
    );
  });

  test(
    'transmet le curseur du fil et mappe les publications serveur',
    () async {
      RequestOptions? request;
      final repository = ApiDuelRepository(
        Future.value(
          _client(
            _TestAdapter((options) async {
              request = options;
              return _jsonResponse(200, {
                'items': [
                  {
                    'id': 'post-1',
                    'type': 'publication',
                    'createdAt': '2026-10-30T20:00:00.000Z',
                    'content': _postJson(),
                    'sponsored': false,
                    'sponsorBrandName': null,
                  },
                ],
                'nextCursor': 'next-page',
                'remainingDuelsToVote': 2,
                'verdictsAvailable': false,
              });
            }),
          ),
        ),
      );

      final page = await repository.page('cursor-1');

      expect(request?.path, '/feed');
      expect(request?.queryParameters['cursor'], 'cursor-1');
      expect(page.nextCursor, 'next-page');
      expect(page.items.single.serverContent?['body'], 'Texte réel');
      expect(page.remainingDuelsToVote, 2);
      expect(page.verdictsAvailable, false);
    },
  );

  test(
    'conserve les éléments live non pris en charge sans inventer leur contenu',
    () async {
      final repository = ApiDuelRepository(
        Future.value(
          _client(
            _TestAdapter(
              (_) async => _jsonResponse(200, {
                'items': [
                  _liveFeedItem('live-1'),
                  _duelFeedItem(),
                  _liveFeedItem('ceremony-1', type: 'ceremony'),
                ],
                'nextCursor': 'next-page',
              }),
            ),
          ),
        ),
      );

      final page = await repository.page(null);

      expect(page.items.map((item) => item.id), [
        'live-1',
        'duel-1',
        'ceremony-1',
      ]);
      expect(page.items[0].type, FeedItemType.live);
      expect(page.items[0].title, isNull);
      expect(page.items[2].type, FeedItemType.ceremony);
      expect(page.items[2].title, isNull);
      expect(page.nextCursor, 'next-page');
    },
  );

  test('signale un direct malformé au lieu de l’ignorer', () async {
    final live = _liveFeedItem('live-1')..remove('createdAt');
    final repository = ApiDuelRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(200, {
              'items': [live],
              'nextCursor': null,
            }),
          ),
        ),
      ),
    );

    await expectLater(
      repository.page(null),
      throwsA(isA<FeedRepositoryException>()),
    );
  });

  test(
    'réutilise la clé d’idempotence après erreur et verrouille après succès',
    () async {
      final keys = <String?>[];
      var attempts = 0;
      final repository = ApiDuelRepository(
        Future.value(
          _client(
            _TestAdapter((options) async {
              if (options.method == 'POST') {
                keys.add(options.headers['idempotency-key'] as String?);
                attempts++;
                if (attempts == 1) {
                  return _jsonResponse(503, {'message': 'Indisponible'});
                }
                return _jsonResponse(201, {
                  'duelId': 'duel-1',
                  'selectedCandidateId': 'candidate-a',
                  'receipt': {'number': 42, 'time': '2026-10-30T20:41:00.000Z'},
                  'voterCount': 11,
                  'trend': {'campAPercentage': 52, 'campBPercentage': 48},
                });
              }
              return _jsonResponse(404, {'message': 'Route inconnue'});
            }),
          ),
        ),
      );

      await expectLater(
        repository.submitVote('duel-1', 'candidate-a'),
        throwsA(isA<DuelRepositoryException>()),
      );
      final receipt = await repository.submitVote('duel-1', 'candidate-a');

      expect(keys, hasLength(2));
      expect(keys.first, isNotEmpty);
      expect(keys.first, keys.last);
      expect(receipt.number, 42);
      expect(receipt.time, '21 h 41');
      expect(receipt.campAPercentage, 52);
      await expectLater(
        repository.submitVote('duel-1', 'candidate-a'),
        throwsA(isA<DuelRepositoryException>()),
      );
      expect(attempts, 2);
    },
  );

  test('ne transforme pas un JSON invalide en liste vide', () async {
    final repository = ApiDuelRepository(
      Future.value(
        _client(
          _TestAdapter(
            (_) async => _jsonResponse(200, {
              'items': [_duelJson()..remove('question')],
              'nextCursor': null,
            }),
          ),
        ),
      ),
    );

    await expectLater(
      repository.fetchDuels(),
      throwsA(isA<DuelRepositoryException>()),
    );
  });
}

Map<String, Object?> _duelJson({
  String? selectedCandidateId,
  String? pronosticCandidateId,
}) => {
  'id': 'duel-1',
  'question': 'Qui a livré la meilleure danse ?',
  'category': 'Danse',
  'state': 'open',
  'opensAt': '2026-10-30T19:00:00.000Z',
  'votingClosesAt': '2026-10-30T19:55:00.000Z',
  'verdictAt': '2026-10-30T20:00:00.000Z',
  'voterCount': 10,
  'launchedBy': {'name': 'Arène', 'isArene': true},
  'selectedCandidateId': selectedCandidateId,
  'trend': null,
  'pronosticCandidateId': pronosticCandidateId,
  'sponsored': false,
  'sponsorBrandName': null,
  'candidates': [
    {
      'id': 'candidate-a',
      'name': 'Afi',
      'camp': 'A',
      'campName': 'Les Éclairs',
      'campColorId': 'violet',
      'media': null,
    },
    {
      'id': 'candidate-b',
      'name': 'Nova',
      'camp': 'B',
      'campName': 'Les Requins',
      'campColorId': 'electric_blue',
      'media': null,
    },
  ],
};

Map<String, Object?> _postJson() => {
  'id': 'post-1',
  'ownerId': 'owner-1',
  'ownerName': 'MayaStyle',
  'ownerFollowed': false,
  'ownerVerified': true,
  'isMine': false,
  'body': 'Texte réel',
  'visibility': 'public',
  'status': 'published',
  'createdAt': '2026-10-30T20:00:00.000Z',
  'mediaIds': [],
  'likeCount': 3,
  'commentCount': 1,
  'liked': false,
  'saved': false,
  'media': [],
};

Map<String, Object?> _liveFeedItem(String id, {String type = 'live'}) => {
  'id': id,
  'type': type,
  'createdAt': '2026-10-30T20:00:00.000Z',
  'content': {'id': id},
  'sponsored': false,
  'sponsorBrandName': null,
};

Map<String, Object?> _duelFeedItem() => {
  'id': 'duel-1',
  'type': 'duel',
  'createdAt': '2026-10-30T20:00:00.000Z',
  'content': _duelJson(),
  'sponsored': false,
  'sponsorBrandName': null,
};
