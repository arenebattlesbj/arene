import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/network/my_profile_avatar_provider.dart';
import 'package:arene_mobile/features/duels/data/feed_repository.dart';
import 'package:arene_mobile/features/duels/presentation/duel_feed.dart';
import 'package:arene_mobile/features/duels/presentation/feed_controller.dart';
import 'package:arene_mobile/features/home/presentation/home_page.dart';
import 'package:arene_mobile/features/posts/data/fake_post_repository.dart';
import 'package:arene_mobile/features/posts/presentation/post_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// Le faux lecteur utilise l’interface transitive de video_player.
// ignore: depend_on_referenced_packages
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

void main() {
  late VideoPlayerPlatform previousVideoPlatform;
  late _FakeVideoPlayerPlatform videoPlatform;

  setUp(() {
    previousVideoPlatform = VideoPlayerPlatform.instance;
    videoPlatform = _FakeVideoPlayerPlatform();
    VideoPlayerPlatform.instance = videoPlatform;
  });

  tearDown(() {
    VideoPlayerPlatform.instance = previousVideoPlatform;
  });

  test('le compositeur respecte les règles de sponsor sur 200 éléments', () {
    final source = List.generate(200, (index) {
      final type = index == 20 || index == 21
          ? FeedItemType.sponsorise
          : index == 22
          ? FeedItemType.live
          : switch (index % 17) {
              0 => FeedItemType.live,
              1 => FeedItemType.ceremony,
              5 || 11 => FeedItemType.sponsorise,
              _ => FeedItemType.duel,
            };
      return FeedEntry(id: 'item-$index', type: type);
    });

    final composed = const FeedComposer().compose(source);
    final sponsorIndices = [
      for (var index = 0; index < composed.length; index++)
        if (composed[index].type == FeedItemType.sponsorise) index,
    ];

    expect(composed.first.type, isNot(FeedItemType.sponsorise));
    for (var index = 1; index < composed.length; index++) {
      final item = composed[index];
      if (item.type != FeedItemType.sponsorise) continue;
      expect(composed[index - 1].type, isNot(FeedItemType.sponsorise));
      expect(composed[index - 1].type, isNot(FeedItemType.live));
      expect(composed[index - 1].type, isNot(FeedItemType.ceremony));
      if (index + 1 < composed.length) {
        expect(composed[index + 1].type, isNot(FeedItemType.live));
        expect(composed[index + 1].type, isNot(FeedItemType.ceremony));
      }
    }
    for (var index = 0; index + 5 < composed.length; index++) {
      final count = composed
          .skip(index)
          .take(6)
          .where((item) => item.type == FeedItemType.sponsorise)
          .length;
      expect(count, lessThanOrEqualTo(1));
    }
    expect(sponsorIndices, isNotEmpty);
  });

  test('les pages du dépôt ne répètent aucun élément', () async {
    final repository = FakeFeedRepository(delay: Duration.zero);
    final firstPage = await repository.page(null);
    final secondPage = await repository.page(firstPage.nextCursor);
    final ids = [
      ...firstPage.items,
      ...secondPage.items,
    ].map((item) => item.id).toList();

    expect(firstPage.items, hasLength(10));
    expect(secondPage.items, hasLength(10));
    expect(ids.toSet(), hasLength(ids.length));
    expect(firstPage.nextCursor, isNotNull);
  });

  test(
    'le contrôleur suit les curseurs serveur sans répéter ni perdre de page',
    () async {
      final repository = _CursorFeedRepository();
      final controller = FeedController(repository);

      await controller.initialize();
      expect(controller.state.items.map((item) => item.id), [
        'post-1',
        'post-2',
      ]);
      await controller.loadNext();

      expect(repository.cursors, [null, 'server-page-2']);
      expect(controller.state.items.map((item) => item.id), [
        'post-1',
        'post-2',
        'post-3',
      ]);
      expect(controller.state.hasMore, isFalse);
      await controller.loadNext();
      expect(repository.cursors, [null, 'server-page-2']);
      controller.dispose();
    },
  );

  test('compte les nouveautés puis les efface après actualisation', () async {
    final repository = _MemoryFeedRepository(items: _publications(3));
    final controller = FeedController(repository);

    await controller.initialize();
    await controller.checkForNewItems();
    expect(controller.state.newItemsCount, 1);

    await controller.refresh();
    expect(controller.state.newItemsCount, 0);
    controller.dispose();
  });

  test('reprend le fil après plus de 45 minutes en arrière-plan', () async {
    final repository = _MemoryFeedRepository(items: _publications(3));
    var now = DateTime.utc(2027, 1, 1, 12);
    final controller = FeedController(repository, clock: () => now);
    await controller.initialize();

    controller.didChangeAppLifecycleState(AppLifecycleState.paused);
    now = now.add(const Duration(minutes: 45));
    controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);
    expect(repository.calls, 1);

    controller.didChangeAppLifecycleState(AppLifecycleState.paused);
    now = now.add(const Duration(minutes: 46));
    controller.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await Future<void>.delayed(Duration.zero);
    expect(repository.calls, 2);
    controller.dispose();
  });

  testWidgets('charge le paquet suivant quand il reste trois éléments', (
    tester,
  ) async {
    final repository = _MemoryFeedRepository(items: _publications(30));
    await _pumpHome(tester, repository);

    expect(repository.calls, 1);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('feed-entry-item-7')),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(repository.calls, greaterThanOrEqualTo(2));
  });

  testWidgets('affiche le texte et les images signées des publications', (
    tester,
  ) async {
    final repository = _MemoryFeedRepository(
      items: [
        _publication(
          id: 'post-image',
          body: 'Une publication réelle',
          media: [
            {
              'mediaId': 'image-1',
              'mediaType': 'image',
              'variants': {'image': 'https://media.example/image.jpg'},
            },
          ],
        ),
      ],
    );
    await _pumpHome(tester, repository);

    expect(
      find.text('Une publication réelle', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('feed-post-image-image-1')),
      findsOneWidget,
    );
    expect(find.text('Publication indisponible'), findsNothing);
  });

  testWidgets('une image expirée ne déclenche qu’un seul rafraîchissement', (
    tester,
  ) async {
    final repository = _MemoryFeedRepository(
      items: [
        _publication(
          id: 'expired-image',
          body: 'Image à renouveler',
          media: [
            {
              'mediaId': 'expired-1',
              'mediaType': 'image',
              'variants': {'image': 'https://media.example/expired.jpg'},
            },
          ],
        ),
      ],
    );
    await _pumpHome(tester, repository);
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
  });

  testWidgets('ne charge pas une vidéo du fil avant le toucher', (
    tester,
  ) async {
    final repository = _MemoryFeedRepository(
      items: [
        _publication(
          id: 'post-video',
          body: 'Publication vidéo',
          media: [
            {
              'mediaId': 'video-1',
              'mediaType': 'video',
              'variants': {'360p': 'https://media.example/video.mp4'},
            },
          ],
        ),
      ],
    );
    await _pumpHome(tester, repository);

    expect(find.text('Publication vidéo', findRichText: true), findsOneWidget);
    expect(find.text('Lire la vidéo'), findsOneWidget);
    expect(videoPlatform.createCount, 0);
    expect(videoPlatform.playingPlayers, isEmpty);
  });

  testWidgets('une seule vidéo du fil est lue à la fois', (tester) async {
    final repository = _MemoryFeedRepository(
      items: [
        _publication(
          id: 'video-post-1',
          body: 'Première vidéo',
          media: [
            {
              'mediaId': 'video-1',
              'mediaType': 'video',
              'variants': {'360p': 'https://media.example/video-1.mp4'},
            },
          ],
        ),
        _publication(
          id: 'video-post-2',
          body: 'Deuxième vidéo',
          media: [
            {
              'mediaId': 'video-2',
              'mediaType': 'video',
              'variants': {'360p': 'https://media.example/video-2.mp4'},
            },
          ],
        ),
      ],
    );
    await _pumpHome(tester, repository);

    await tester.tap(find.byKey(const ValueKey('feed-post-video-play')).first);
    await tester.pumpAndSettle();
    expect(videoPlatform.playingPlayers, {0});

    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('feed-entry-video-post-2')),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('feed-post-video-play')).last);
    await tester.pumpAndSettle();

    expect(videoPlatform.playingPlayers, {1});
  });

  testWidgets('refuse une URL vidéo non HTTPS', (tester) async {
    final repository = _MemoryFeedRepository(
      items: [
        _publication(
          id: 'video-insecure',
          body: 'Vidéo non sécurisée',
          media: [
            {
              'mediaId': 'video-http',
              'mediaType': 'video',
              'variants': {'360p': 'http://media.example/video.mp4'},
            },
          ],
        ),
      ],
    );
    await _pumpHome(tester, repository);

    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
    expect(videoPlatform.createCount, 0);
  });

  testWidgets('signale une vidéo sans variante signée', (tester) async {
    final repository = _MemoryFeedRepository(
      items: [
        _publication(
          id: 'video-missing-url',
          body: 'Vidéo sans adresse',
          media: [
            {
              'mediaId': 'video-no-url',
              'mediaType': 'video',
              'variants': const {},
            },
          ],
        ),
      ],
    );
    await _pumpHome(tester, repository);

    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
    expect(videoPlatform.createCount, 0);
  });

  testWidgets('affiche une erreur explicite si la lecture échoue', (
    tester,
  ) async {
    videoPlatform.failInitialization = true;
    final repository = _MemoryFeedRepository(
      items: [
        _publication(
          id: 'video-failure',
          body: 'Vidéo inaccessible',
          media: [
            {
              'mediaId': 'video-fail',
              'mediaType': 'video',
              'variants': {'360p': 'https://media.example/fail.mp4'},
            },
          ],
        ),
      ],
    );
    await _pumpHome(tester, repository);

    await tester.tap(find.text('Lire la vidéo'));
    await tester.pumpAndSettle();

    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
  });

  testWidgets('n’affiche pas une image sans URL HTTPS signée', (tester) async {
    final repository = _MemoryFeedRepository(
      items: [
        _publication(
          id: 'post-image-without-url',
          body: 'Image sans adresse',
          media: [
            {
              'mediaId': 'image-without-url',
              'mediaType': 'image',
              'variants': const {},
            },
          ],
        ),
      ],
    );
    await _pumpHome(tester, repository);

    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
  });

  testWidgets('signale une image signée qui ne peut pas être chargée', (
    tester,
  ) async {
    final repository = _MemoryFeedRepository(
      items: [
        _publication(
          id: 'post-image-unavailable',
          body: 'Image inaccessible',
          media: [
            {
              'mediaId': 'image-unavailable',
              'mediaType': 'image',
              'variants': {'image': 'https://media.example/unavailable.jpg'},
            },
          ],
        ),
      ],
    );
    await _pumpHome(tester, repository);

    await tester.pumpAndSettle();

    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
  });

  testWidgets('ne fabrique pas une publication si le contenu serveur manque', (
    tester,
  ) async {
    final repository = _MemoryFeedRepository(
      items: [
        FeedEntry(
          id: 'post-missing',
          type: FeedItemType.publication,
          title: 'Nom inventé',
          description: 'Texte inventé',
        ),
      ],
    );
    await _pumpHome(tester, repository);

    expect(find.text('Publication indisponible'), findsNothing);
    expect(find.text('Nom inventé'), findsNothing);
    expect(find.text('Texte inventé'), findsNothing);
  });

  testWidgets('signale un contenu serveur invalide', (tester) async {
    final repository = _MemoryFeedRepository(
      items: [
        FeedEntry(
          id: 'post-invalid',
          type: FeedItemType.publication,
          serverContent: {
            'body': 12,
            'media': const [],
            'visibility': 'public',
          },
        ),
      ],
    );
    await _pumpHome(tester, repository);

    expect(find.text('Publication indisponible'), findsNothing);
  });

  testWidgets('tirer vers le bas recharge le fil', (tester) async {
    final repository = _MemoryFeedRepository(items: _publications(20));
    await _pumpHome(tester, repository);

    await tester.drag(
      find.byKey(const ValueKey('home-feed')),
      const Offset(0, 500),
    );
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
    expect(find.text('Nouveau 1', findRichText: true), findsOneWidget);
  });

  testWidgets('Tendances et Suivis chargent leur mode de fil', (tester) async {
    final repository = _MemoryFeedRepository(items: _publications(30));
    await _pumpHome(tester, repository);
    expect(find.text('Pour toi'), findsOneWidget);
    expect(find.text('Tendances'), findsOneWidget);
    expect(find.text('Suivis'), findsOneWidget);
    expect(
      find.text('Tendances et Suivis ne sont pas encore disponibles.'),
      findsNothing,
    );
    await tester.tap(find.text('Tendances'));
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
    expect(find.text('Ça buzz'), findsOneWidget);
    expect(find.text('Bientôt disponible'), findsNothing);
    expect(
      find.text('Tendances et Suivis ne sont pas encore disponibles.'),
      findsNothing,
    );
  });

  testWidgets('le rappel des votes et les verdicts suivent l’état du serveur', (
    tester,
  ) async {
    final reminderRepository = _MemoryFeedRepository(
      items: _publications(2),
      remainingDuelsToVote: 2,
    );
    await _pumpHome(tester, reminderRepository);
    expect(find.text('Il te reste 2 duels à voter'), findsOneWidget);
    expect(find.text('Les verdicts sont révélés'), findsNothing);

    final verdictRepository = _MemoryFeedRepository(
      items: _publications(2),
      verdictsAvailable: true,
    );
    await _pumpHome(tester, verdictRepository);
    expect(find.text('Les verdicts sont révélés'), findsOneWidget);
    expect(find.text('Il te reste 2 duels à voter'), findsNothing);
  });

  testWidgets('le fil Pour toi propose des créateurs à découvrir', (tester) async {
    final repository = _MemoryFeedRepository(
      items: _publications(1),
      suggestedCreators: const [
        FeedCreator(id: 'creator-nova', name: 'Nova', followers: 42),
      ],
    );
    await _pumpHome(tester, repository);
    await tester.scrollUntilVisible(
      find.text('Créateurs à découvrir'),
      120,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('Créateurs à découvrir'), findsOneWidget);
    expect(find.text('Nova'), findsOneWidget);
  });

  testWidgets(
    'les contenus de direct et de cérémonie incomplets ne sont pas affichés',
    (tester) async {
      final repository = _MemoryFeedRepository(
        items: [
          FeedEntry(id: 'live-1', type: FeedItemType.live),
          FeedEntry(id: 'ceremony-1', type: FeedItemType.ceremony),
        ],
      );
      await _pumpHome(tester, repository);

      expect(find.text('MayaStyle'), findsOneWidget);
      expect(find.textContaining('indisponible'), findsNothing);
      expect(find.text('Rejoindre'), findsNothing);
    },
  );

  testWidgets('aucune nouveauté n’est annoncée par un minuteur local', (
    tester,
  ) async {
    final repository = _MemoryFeedRepository(items: _publications(30));
    await _pumpHome(tester, repository);

    await tester.pump(const Duration(seconds: 45));

    expect(find.text('Nouveaux duels'), findsNothing);
    expect(repository.calls, 1);
  });

  testWidgets('le plein écran Duel n’affiche pas de nouveauté simulée', (
    tester,
  ) async {
    final repository = _MemoryFeedRepository(items: _publications(20));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [feedRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          theme: areneTheme(),
          home: const DuelFeedScreen(initialDuelId: 'missing'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 45));

    expect(find.text('Nouveaux duels'), findsNothing);
    expect(find.byKey(const ValueKey('new-duels-pill')), findsNothing);
    expect(repository.calls, 1);
  });

  testWidgets('une erreur de chargement affiche Réessayer', (tester) async {
    final repository = _MemoryFeedRepository(
      items: _publications(20),
      failures: 1,
    );
    await _pumpHome(tester, repository);

    expect(find.text('Impossible de charger le fil.'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    expect(repository.calls, 2);
    expect(find.byKey(const ValueKey('feed-entry-item-0')), findsOneWidget);
  });
}

Future<void> _pumpHome(
  WidgetTester tester,
  _MemoryFeedRepository repository,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        feedRepositoryProvider.overrideWithValue(repository),
        myProfileAvatarProvider.overrideWith(
          (ref) async => const MyProfileAvatar(initial: '?'),
        ),
        postRepositoryProvider.overrideWith((ref) => FakePostRepository()),
      ],
      child: MaterialApp(theme: areneTheme(), home: const HomePage()),
    ),
  );
  await tester.pumpAndSettle();
}

List<FeedEntry> _publications(int count) => List.generate(
  count,
  (index) => _publication(id: 'item-$index', body: 'Publication $index'),
);

FeedEntry _publication({
  required String id,
  required String body,
  List<Object?> media = const [],
}) => FeedEntry(
  id: id,
  type: FeedItemType.publication,
  serverContent: {
    'id': id,
    'ownerId': 'creator-fixture',
    'ownerName': 'MayaStyle',
    'ownerFollowed': false,
    'ownerVerified': false,
    'isMine': false,
    'body': body,
    'media': media,
    'visibility': 'public',
    'createdAt': '2026-10-30T20:00:00.000Z',
    'likeCount': 0,
    'commentCount': 0,
    'liked': false,
    'saved': false,
  },
);

class _MemoryFeedRepository implements FeedRepository {
  _MemoryFeedRepository({
    required List<FeedEntry> items,
    this.failures = 0,
    this.remainingDuelsToVote = 0,
    this.verdictsAvailable = false,
    this.suggestedCreators = const [],
  }) : _items = List.of(items);

  final List<FeedEntry> _items;
  final int remainingDuelsToVote;
  final bool verdictsAvailable;
  final List<FeedCreator> suggestedCreators;
  int failures;
  var calls = 0;
  var _hasRequestedFirstPage = false;
  var _refreshNumber = 0;

  @override
  Future<int> countNewPosts(DateTime after) async => 1;

  @override
  Future<FeedPage> page(
    String? cursor, {
    FeedMode mode = FeedMode.forYou,
  }) async {
    calls++;
    if (failures > 0) {
      failures--;
      throw const FeedRepositoryException('Réseau indisponible');
    }
    if (cursor == null && _hasRequestedFirstPage) {
      _refreshNumber++;
      _items.insert(
        0,
        _publication(id: 'new-$calls', body: 'Nouveau $_refreshNumber'),
      );
    }
    if (cursor == null) _hasRequestedFirstPage = true;
    final start = cursor == null ? 0 : int.parse(cursor);
    final end = (start + 10).clamp(0, _items.length);
    return FeedPage(
      items: List.unmodifiable(_items.sublist(start, end)),
      nextCursor: end < _items.length ? '$end' : null,
      remainingDuelsToVote: remainingDuelsToVote,
      verdictsAvailable: verdictsAvailable,
      suggestedCreators: suggestedCreators,
    );
  }
}

class _CursorFeedRepository implements FeedRepository {
  final cursors = <String?>[];

  @override
  Future<int> countNewPosts(DateTime after) async => 0;

  @override
  Future<FeedPage> page(
    String? cursor, {
    FeedMode mode = FeedMode.forYou,
  }) async {
    cursors.add(cursor);
    if (cursor == null) {
      return FeedPage(
        items: [
          _publication(id: 'post-1', body: 'Premier contenu'),
          _publication(id: 'post-2', body: 'Deuxième contenu'),
        ],
        nextCursor: 'server-page-2',
      );
    }
    if (cursor == 'server-page-2') {
      return FeedPage(
        items: [
          _publication(id: 'post-2', body: 'Deuxième contenu répété'),
          _publication(id: 'post-3', body: 'Troisième contenu'),
        ],
        nextCursor: null,
      );
    }
    throw const FeedRepositoryException('Curseur serveur inattendu.');
  }
}

class _FakeVideoPlayerPlatform extends VideoPlayerPlatform {
  var _nextPlayerId = 0;
  var createCount = 0;
  var failInitialization = false;
  final playingPlayers = <int>{};

  @override
  Future<void> init() async {}

  @override
  Future<int?> create(DataSource dataSource) async {
    createCount++;
    if (failInitialization) {
      throw PlatformException(code: 'test_failure');
    }
    return _nextPlayerId++;
  }

  @override
  Future<void> dispose(int playerId) async {
    playingPlayers.remove(playerId);
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => Stream.value(
    VideoEvent(
      eventType: VideoEventType.initialized,
      duration: const Duration(seconds: 8),
      size: const Size(640, 480),
    ),
  );

  @override
  Future<void> play(int playerId) async {
    playingPlayers.add(playerId);
  }

  @override
  Future<void> pause(int playerId) async {
    playingPlayers.remove(playerId);
  }

  @override
  Future<void> setLooping(int playerId, bool isLooping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> seekTo(int playerId, Duration position) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Widget buildView(int playerId) => const SizedBox.shrink();
}
