import 'dart:async';
import 'dart:io';

import 'package:arene_api_client/arene_api_client.dart';
import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/settings/gift_sounds_preference.dart';
import 'package:arene_mobile/core/widgets/arene_card.dart';
import 'package:arene_mobile/features/duels/duels.dart';
import 'package:arene_mobile/features/live/data/fake_live_repository.dart';
import 'package:arene_mobile/features/live/data/live_announcements_repository.dart';
import 'package:arene_mobile/features/live/data/gift_cry_player.dart';
import 'package:arene_mobile/features/live/domain/gift_cry_queue.dart';
import 'package:arene_mobile/features/live/domain/live_battle.dart';
import 'package:arene_mobile/features/live/presentation/live_page.dart';
import 'package:arene_mobile/features/live/presentation/live_providers.dart';

import 'support/fake_live_video_session.dart';
import 'support/monde_essai.dart';

import 'package:arene_mobile/features/shop/shop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/polices.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(chargerPolicesArene);

  test('un cadeau modifie l’énergie, jamais les points', () {
    const initial = LiveBattleState(scoreA: 7, scoreB: 4, energyA: 20);
    final confirmed = LiveGiftConfirmed(
      gift: FakeLiveRepository.gifts.last,
      camp: DuelCamp.a,
      confirmation: 1,
      donorName: 'Afiavi',
    ).applyTo(initial);
    final energy = const LiveEnergyTick(
      camp: DuelCamp.a,
      percentage: 60,
    ).applyTo(confirmed);

    expect(energy.scoreA, 7);
    expect(energy.scoreB, 4);
    expect(energy.energyA, 60);
    expect(confirmed.lastConfirmedGift?.donorName, 'Afiavi');
  });

  test(
    'la file garde l’ordre et signale les cadeaux audio excédentaires',
    () async {
      final firstStarted = Completer<void>();
      final releaseFirst = Completer<void>();
      final played = <int>[];
      final overflowed = <int>[];
      final queue = GiftCryQueue(
        play: (gift) async {
          played.add(gift.confirmation);
          if (gift.confirmation == 1) {
            firstStarted.complete();
            await releaseFirst.future;
          }
        },
        onError: (_, _, _) {},
        onOverflow: (gift) => overflowed.add(gift.confirmation),
      );

      expect(queue.enqueue(_confirmedGift(1)), isTrue);
      await firstStarted.future;
      expect(queue.enqueue(_confirmedGift(2)), isTrue);
      expect(queue.enqueue(_confirmedGift(3)), isTrue);
      expect(queue.enqueue(_confirmedGift(4)), isTrue);
      expect(queue.enqueue(_confirmedGift(5)), isFalse);
      expect(overflowed, [5]);

      releaseFirst.complete();
      await queue.drained;
      expect(played, [1, 2, 3, 4]);
    },
  );

  test(
    'la file signale une erreur puis continue avec le cadeau suivant',
    () async {
      final played = <int>[];
      final failed = <int>[];
      final queue = GiftCryQueue(
        play: (gift) async {
          played.add(gift.confirmation);
          if (gift.confirmation == 1) throw Exception('Audio indisponible.');
        },
        onError: (gift, _, _) => failed.add(gift.confirmation),
        onOverflow: (_) {},
      );

      queue.enqueue(_confirmedGift(1));
      queue.enqueue(_confirmedGift(2));
      await queue.drained;

      expect(played, [1, 2]);
      expect(failed, [1]);
    },
  );

  test('produit des sons WAV distincts et courts pour le catalogue', () {
    final sounds = [
      for (final gift in giftCatalog) GiftCryWaveform.forGift(gift.id),
    ];

    expect(sounds.every((sound) => sound.length <= 27 * 1024), isTrue);
    expect(sounds.map((sound) => String.fromCharCodes(sound.take(4))).toSet(), {
      'RIFF',
    });
    expect(
      sounds.map((sound) => Object.hashAll(sound)).toSet(),
      hasLength(giftCatalog.length),
    );
  });

  test('le tambour est limité à dix coups par seconde', () async {
    final repository = FakeLiveRepository();
    addTearDown(repository.dispose);
    final events = <LiveEvent>[];
    final firstEventReceived = Completer<void>();
    final subscription = repository.watchEvents('1').listen((event) {
      events.add(event);
      if (!firstEventReceived.isCompleted) firstEventReceived.complete();
    });
    await firstEventReceived.future;
    await Future<void>.delayed(Duration.zero);

    await Future.wait<void>([
      for (var index = 0; index < 11; index++)
        repository.sendDrum('1', DuelCamp.a),
    ]);
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();

    final energyLevels = events
        .whereType<LiveEnergyTick>()
        .where((event) => event.camp == DuelCamp.a)
        .map((event) => event.percentage)
        .toList();
    expect(energyLevels.take(10), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    expect(energyLevels, isNot(contains(11)));
  });

  test('le vote est fermé hors fenêtre et unique par manche', () async {
    final repository = FakeLiveRepository();
    addTearDown(repository.dispose);

    await expectLater(
      repository.castVote('1', DuelCamp.a),
      throwsA(isA<StateError>()),
    );
    repository.openVote('1');
    await repository.castVote('1', DuelCamp.a);
    await expectLater(
      repository.castVote('1', DuelCamp.b),
      throwsA(isA<StateError>()),
    );
    repository.closeVote('1');
    await expectLater(
      repository.castVote('1', DuelCamp.b),
      throwsA(isA<StateError>()),
    );
  });

  testWidgets('signale au serveur le passage dont l’image a été reçue', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = FakeLiveRepository();
    addTearDown(repository.dispose);
    await _pumpDirect(tester, repository);

    repository.emitEvent(
      '1',
      const LivePassageStarted(
        round: 2,
        activeCamp: DuelCamp.b,
        remainingSeconds: 120,
        spectatorCount: 3214,
        scoreA: 2,
        scoreB: 1,
      ),
    );
    await tester.pump();
    expect(repository.watchedPassages, [('1', DuelCamp.a), ('1', DuelCamp.b)]);
    await tester.pumpWidget(const SizedBox.shrink());
    repository.dispose();
  });

  testWidgets('refuse le vote local sans les deux présences confirmées', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = FakeLiveRepository(
      openingEvent: const LiveVoteOpened(voterCount: 48_213, secondsLeft: 60),
      campIdentities: _campIdentities,
      withCreatorPhotos: true,
    );
    addTearDown(repository.dispose);
    await _pumpDirect(tester, repository);
    final previousImageHttpClient = debugNetworkImageHttpClientProvider;
    debugNetworkImageHttpClientProvider = _imageHttpClient;
    await _precacheCreatorPhotos(tester);
    debugNetworkImageHttpClientProvider = previousImageHttpClient;

    expect(
      find.text('Regarde les deux passages pour voter à la prochaine manche'),
      findsOneWidget,
    );
    expect(find.byType(ElevatedButton), findsNothing);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/direct-pas-de-vote.png'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    repository.dispose();
  });

  testWidgets('affiche la reconnexion du direct', (tester) async {
    _setViewport(tester);
    final repository = FakeLiveRepository();
    late FakeLiveVideoSession videoSession;
    addTearDown(repository.dispose);
    await _pumpDirect(
      tester,
      repository,
      videoSessionFactory: () => videoSession = FakeLiveVideoSession(),
    );
    await _precacheDirectVideo(tester);
    videoSession.simulateReconnection();
    await tester.pump();

    expect(find.text('Connexion faible, on te reconnecte…'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/direct-reconnexion.png'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    repository.dispose();
  });

  testWidgets('annonce le direct à l’accueil puis permet de le rejoindre', (
    tester,
  ) async {
    _setViewport(tester);
    final previousImageHttpClient = debugNetworkImageHttpClientProvider;
    debugNetworkImageHttpClientProvider = _imageHttpClient;
    final router = createAreneRouter(initialLocation: '/accueil');
    final repository = FakeLiveRepository();
    addTearDown(router.dispose);
    addTearDown(repository.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: ProviderScope(
          overrides: [
            liveRepositoryProvider.overrideWithValue(repository),
            liveVideoSessionFactoryProvider.overrideWithValue(
              FakeLiveVideoSession.new,
            ),
            liveAnnouncementsProvider.overrideWith(
              (ref) async => LiveAnnouncements(
                live: [_liveAnnouncement()],
                upcoming: const [],
              ),
            ),
            giftCryPlayerProvider.overrideWithValue(_TestGiftCryPlayer()),
            giftSoundsPreferenceStoreProvider.overrideWithValue(
              _TestGiftSoundsPreferenceStore(),
            ),
          ],
          child: AreneApp(router: router),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await _precacheAnnouncementImages(tester);
    await tester.pump(const Duration(seconds: 1));
    debugNetworkImageHttpClientProvider = previousImageHttpClient;
    expect(find.text('EN DIRECT'), findsOneWidget);
    expect(find.text('Zenith'), findsWidgets);
    expect(find.text('Nova'), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Image && widget.image is NetworkImage,
      ),
      findsAtLeastNWidgets(2),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/direct-annonce.png'),
    );
    await tester.tap(find.text('Rejoindre'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(LivePage), findsOneWidget);
    expect(find.text('Manche 2'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    repository.dispose();
  });

  testWidgets('affiche le direct, les cadeaux et le vote à 390 × 844', (
    tester,
  ) async {
    _setViewport(tester);
    final passageRepository = FakeLiveRepository(
      campIdentities: _campIdentities,
    );
    addTearDown(passageRepository.dispose);
    await _pumpDirect(tester, passageRepository);
    await _precacheDirectVideo(tester);
    await _precacheLiveGifts(tester);

    expect(find.text('Camp Zenith'), findsAtLeastNWidgets(1));
    expect(find.text('Camp Nova'), findsAtLeastNWidgets(1));
    expect(find.text('3 214 votants'), findsOneWidget);
    expect(find.text('Accueil'), findsOneWidget);
    expect(find.text('Duels'), findsOneWidget);
    expect(find.text('Défis'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/direct-plein-ecran.png'),
    );

    await tester.tap(find.text('Tambour').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Camp Zenith'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithIcon(IconButton, Icons.card_giftcard));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 300));
    await _precacheLiveGifts(tester);
    expect(
      find.text('Les cadeaux font vibrer l’arène, jamais gagner.'),
      findsOneWidget,
    );
    expect(find.text('Gratuit'), findsOneWidget);
    expect(find.textContaining('FCFA'), findsNothing);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/direct-cadeaux.png'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    passageRepository.dispose();
    final votingRepository = FakeLiveRepository(
      campIdentities: _campIdentities,
      withCreatorPhotos: true,
    );
    addTearDown(votingRepository.dispose);
    await _pumpDirect(tester, votingRepository);
    final previousImageHttpClient = debugNetworkImageHttpClientProvider;
    debugNetworkImageHttpClientProvider = _imageHttpClient;
    await _precacheCreatorPhotos(tester);
    debugNetworkImageHttpClientProvider = previousImageHttpClient;
    votingRepository.emitEvent(
      '1',
      const LivePassageStarted(
        round: 2,
        activeCamp: DuelCamp.b,
        remainingSeconds: 120,
        spectatorCount: 3214,
        scoreA: 2,
        scoreB: 1,
      ),
    );
    await tester.pump();
    votingRepository.openVote('1');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Vote ouvert'), findsOneWidget);
    expect(find.text('60 s'), findsOneWidget);
    expect(find.text('VS'), findsOneWidget);
    expect(find.textContaining('Le résultat reste secret'), findsOneWidget);
    final votePanel = find.ancestor(
      of: find.textContaining('Vote ouvert'),
      matching: find.byType(AreneCard),
    );
    final votePanelText = tester
        .widgetList<Text>(
          find.descendant(of: votePanel, matching: find.byType(Text)),
        )
        .map((text) => text.data ?? '')
        .join(' ');
    expect(votePanelText, isNot(contains('%')));
    final voteButtons = find.byType(OutlinedButton);
    expect(voteButtons, findsNWidgets(2));
    expect(
      tester.getSize(voteButtons.at(0)).height,
      tester.getSize(voteButtons.at(1)).height,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/direct-vote-manche-avant.png'),
    );
    await tester.tap(find.byType(OutlinedButton).first);
    await tester.pump();
    expect(find.text('Voter pour Camp Zenith'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/direct-vote-manche-apres.png'),
    );
    await tester.pumpWidget(const SizedBox.shrink());
    votingRepository.dispose();
  });

  testWidgets('annonce le nom public reçu avec la confirmation', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = FakeLiveRepository();
    final player = _TestGiftCryPlayer();
    addTearDown(repository.dispose);
    await _pumpDirect(tester, repository, player: player);

    await repository.sendGift(
      '1',
      FakeLiveRepository.gifts[1],
      DuelCamp.a,
      idempotencyKey: 'live-gift-request-1',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Afiavi offre Tambour !'), findsOneWidget);
    expect(player.played.single.donorName, 'Afiavi');
    await tester.pumpWidget(const SizedBox.shrink());
    repository.dispose();
  });

  testWidgets('le réglage coupé garde l’annonce visuelle sans son', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = FakeLiveRepository();
    final player = _TestGiftCryPlayer();
    addTearDown(repository.dispose);
    await _pumpDirect(tester, repository, player: player, soundsEnabled: false);

    await repository.sendGift(
      '1',
      FakeLiveRepository.gifts[1],
      DuelCamp.a,
      idempotencyKey: 'live-gift-request-2',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Afiavi offre Tambour !'), findsOneWidget);
    expect(player.played, isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    repository.dispose();
  });

  testWidgets('signale visuellement une rafale au-delà de la file', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = FakeLiveRepository();
    final player = _TestGiftCryPlayer(blockFirst: true);
    addTearDown(repository.dispose);
    await _pumpDirect(tester, repository, player: player);

    await repository.sendGift(
      '1',
      FakeLiveRepository.gifts[1],
      DuelCamp.a,
      idempotencyKey: 'live-gift-request-3',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await player.firstStarted.future;

    for (var index = 0; index < 4; index++) {
      await repository.sendGift(
        '1',
        FakeLiveRepository.gifts[1],
        DuelCamp.a,
        idempotencyKey: 'live-gift-request-${index + 4}',
      );
    }
    await tester.pump();

    expect(find.text('Son momentanément indisponible'), findsOneWidget);
    player.releaseFirst.complete();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox.shrink());
    repository.dispose();
  });
}

Future<void> _pumpDirect(
  WidgetTester tester,
  FakeLiveRepository repository, {
  _TestGiftCryPlayer? player,
  bool soundsEnabled = true,
  FakeLiveVideoSession Function()? videoSessionFactory,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        liveRepositoryProvider.overrideWithValue(repository),
        liveVideoSessionFactoryProvider.overrideWithValue(
          videoSessionFactory ?? FakeLiveVideoSession.new,
        ),
        giftCryPlayerProvider.overrideWithValue(player ?? _TestGiftCryPlayer()),
        giftSoundsPreferenceStoreProvider.overrideWithValue(
          _TestGiftSoundsPreferenceStore(enabled: soundsEnabled),
        ),
      ],
      child: TickerMode(
        enabled: false,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneTheme(),
          home: const LivePage(battleId: '1'),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

LiveGiftConfirmed _confirmedGift(int confirmation) => LiveGiftConfirmed(
  gift: FakeLiveRepository.gifts[1],
  camp: DuelCamp.a,
  confirmation: confirmation,
  donorName: 'Afiavi',
);

class _TestGiftCryPlayer implements GiftCryPlayer {
  _TestGiftCryPlayer({this.blockFirst = false});

  final bool blockFirst;
  final firstStarted = Completer<void>();
  final releaseFirst = Completer<void>();
  final played = <LiveGiftConfirmed>[];

  @override
  Future<void> play(LiveGiftConfirmed confirmation) async {
    played.add(confirmation);
    if (blockFirst && played.length == 1) {
      firstStarted.complete();
      await releaseFirst.future;
    }
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

class _TestGiftSoundsPreferenceStore implements GiftSoundsPreferenceStore {
  const _TestGiftSoundsPreferenceStore({this.enabled = true});

  final bool enabled;

  @override
  Future<bool?> readEnabled() async => enabled;

  @override
  Future<void> writeEnabled(bool enabled) async {}
}

void _setViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _precacheLiveGifts(WidgetTester tester) async {
  final context = tester.element(find.byType(LivePage));
  final imageSize = (56 * MediaQuery.devicePixelRatioOf(context)).round();
  for (final gift in giftCatalog) {
    unawaited(
      precacheImage(
        ResizeImage(
          AssetImage(gift.image),
          width: imageSize,
          height: imageSize,
        ),
        context,
      ),
    );
  }
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _precacheDirectVideo(WidgetTester tester) async {
  final context = tester.element(find.byType(LivePage));
  unawaited(precacheImage(FakeLiveVideoSession.videoFrameImage, context));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _precacheCreatorPhotos(WidgetTester tester) async {
  final context = tester.element(find.byType(LivePage));
  unawaited(
    precacheImage(
      const NetworkImage('https://images.example.test/zenith'),
      context,
    ),
  );
  unawaited(
    precacheImage(
      const NetworkImage('https://images.example.test/nova'),
      context,
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _precacheAnnouncementImages(WidgetTester tester) async {
  final context = tester.element(find.byType(MaterialApp));
  for (final url in [
    'https://images.example.test/zenith',
    'https://images.example.test/nova',
  ]) {
    unawaited(precacheImage(NetworkImage(url), context));
  }
  await tester.pump(const Duration(milliseconds: 300));
}

PublicLiveBattleResponse _liveAnnouncement() => PublicLiveBattleResponse(
  id: '1',
  status: PublicLiveBattleResponseStatusEnum.LIVE,
  startedAt: DateTime(2026, 11, 6, 20),
  campA: PublicLiveCampResponse(
    creatorId: 'zenith',
    creatorName: 'Zenith',
    avatarUrl: 'https://images.example.test/zenith',
    campName: 'Camp Zenith',
    campColorId: PublicLiveCampResponseCampColorIdEnum.violet,
  ),
  campB: PublicLiveCampResponse(
    creatorId: 'nova',
    creatorName: 'Nova',
    avatarUrl: 'https://images.example.test/nova',
    campName: 'Camp Nova',
    campColorId: PublicLiveCampResponseCampColorIdEnum.lagoon,
  ),
  specialEvent: false,
  viewers: 3214,
);

const _campIdentities = LiveCampIdentitiesConfigured(
  creatorAName: 'Zenith',
  campAName: 'Camp Zenith',
  campAColorId: 'violet',
  creatorBName: 'Nova',
  campBName: 'Camp Nova',
  campBColorId: 'lagoon',
);

HttpClient _imageHttpClient() => _LiveImageHttpClient({
  '/zenith': File(
    '${Directory.current.path}/../../.local/medias-essai/orion-profil.jpg',
  ).readAsBytesSync(),
  '/nova': File(
    '${Directory.current.path}/../../.local/medias-essai/nova-profil.jpg',
  ).readAsBytesSync(),
});

class _LiveImageHttpClient implements HttpClient {
  _LiveImageHttpClient(this.images);

  final Map<String, List<int>> images;

  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    final bytes = images[url.path];
    if (bytes == null) {
      throw HttpException('Image de golden inconnue : ${url.path}', uri: url);
    }
    return _LiveImageHttpRequest(bytes);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _LiveImageHttpRequest implements HttpClientRequest {
  _LiveImageHttpRequest(this.bytes);

  final List<int> bytes;

  @override
  HttpHeaders get headers => _LiveImageHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _LiveImageHttpResponse(bytes);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _LiveImageHttpResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _LiveImageHttpResponse(this.bytes);

  final List<int> bytes;

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => bytes.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  HttpHeaders get headers => _LiveImageHttpHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(bytes).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _LiveImageHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
