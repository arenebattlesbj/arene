import 'dart:async';
import 'dart:io';

import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/settings/gift_sounds_preference.dart';
import 'package:arene_mobile/core/widgets/arene_card.dart';
import 'package:arene_mobile/features/duels/duels.dart';
import 'package:arene_mobile/features/live/data/fake_live_repository.dart';
import 'package:arene_mobile/features/live/data/gift_cry_player.dart';
import 'package:arene_mobile/features/live/domain/gift_cry_queue.dart';
import 'package:arene_mobile/features/live/domain/live_battle.dart';
import 'package:arene_mobile/features/live/presentation/live_page.dart';
import 'package:arene_mobile/features/live/presentation/live_providers.dart';
import 'package:arene_mobile/features/shop/shop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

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

  testWidgets(
    'le lien de l’accueil ouvre le grand direct',
    skip: true, // Attend F-045 : l’accueil n’annonce un grand direct que si le serveur en publie un.
    (tester) async {
      final router = createAreneRouter(initialLocation: '/accueil');
      final repository = FakeLiveRepository();
      addTearDown(router.dispose);
      addTearDown(repository.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            liveRepositoryProvider.overrideWithValue(repository),
            giftCryPlayerProvider.overrideWithValue(_TestGiftCryPlayer()),
            giftSoundsPreferenceStoreProvider.overrideWithValue(
              _TestGiftSoundsPreferenceStore(),
            ),
          ],
          child: AreneApp(router: router),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rejoindre'));
      await tester.pumpAndSettle();

      expect(find.byType(LivePage), findsOneWidget);
      expect(find.text('Manche 2 sur 3 · 02:00'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      repository.dispose();
    },
  );

  testWidgets(
    'les trois écrans du direct à 390 × 844',
    skip: true, // Défaut connu : le direct affiche « Flux vidéo non connecté · Le fournisseur vidéo reste à choisir » et attend sa connexion temps réel.
    (tester) async {
      _setViewport(tester);
      final passageRepository = FakeLiveRepository(
        campIdentities: _campIdentities,
      );
      addTearDown(passageRepository.dispose);
      await _pumpDirect(tester, passageRepository);
      await _precacheLiveGifts(tester);

      expect(find.text('Camp Zenith'), findsNWidgets(2));
      expect(find.text('Camp Nova'), findsNWidgets(2));
      expect(find.byType(Scaffold), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/direct-passage.png'),
      );

      await tester.tap(find.widgetWithText(OutlinedButton, 'Camp Zenith'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cadeaux'));
      await tester.pumpAndSettle();
      await _precacheLiveGifts(tester);
      expect(
        find.text('Les cadeaux font vibrer l’arène, jamais gagner.'),
        findsOneWidget,
      );
      expect(find.text('Gratuit'), findsOneWidget);
      expect(find.textContaining('FCFA'), findsNWidgets(8));
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/direct-cadeaux.png'),
      );

      await tester.pumpWidget(const SizedBox.shrink());
      passageRepository.dispose();
      final votingRepository = FakeLiveRepository(
        openingEvent: const LiveVoteOpened(voterCount: 48_213, secondsLeft: 60),
        campIdentities: _campIdentities,
      );
      addTearDown(votingRepository.dispose);
      await _pumpDirect(tester, votingRepository);
      await tester.pumpAndSettle();
      expect(find.text('Vote ouvert · 60 s'), findsOneWidget);
      expect(
        find.text(
          '48,2 k votants · Le résultat reste secret jusqu’au moment de vérité',
        ),
        findsOneWidget,
      );
      final votePanel = find.ancestor(
        of: find.text('Vote ouvert · 60 s'),
        matching: find.byType(AreneCard),
      );
      final votePanelText = tester
          .widgetList<Text>(
            find.descendant(of: votePanel, matching: find.byType(Text)),
          )
          .map((text) => text.data ?? '')
          .join(' ');
      expect(votePanelText, isNot(contains('%')));
      final voteButtons = find.byType(ElevatedButton);
      expect(voteButtons, findsNWidgets(2));
      expect(
        tester.getSize(voteButtons.at(0)).height,
        tester.getSize(voteButtons.at(1)).height,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/direct-vote.png'),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      votingRepository.dispose();
    },
  );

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
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        liveRepositoryProvider.overrideWithValue(repository),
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
  await tester.pumpAndSettle();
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
    await tester.runAsync(
      () => precacheImage(
        ResizeImage(
          AssetImage(gift.image),
          width: imageSize,
          height: imageSize,
        ),
        context,
      ),
    );
  }
  await tester.pump();
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Poppins')
    ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Medium.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Bold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-ExtraBold.ttf'));
  await loader.load();

  final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
  final iconFont = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  final bytes = iconFont.readAsBytesSync();
  final iconData = ByteData.view(
    bytes.buffer,
    bytes.offsetInBytes,
    bytes.lengthInBytes,
  );
  await (FontLoader('MaterialIcons')..addFont(Future.value(iconData))).load();
}

const _campIdentities = LiveCampIdentitiesConfigured(
  creatorAName: 'Zenith',
  campAName: 'Camp Zenith',
  campAColorId: 'violet',
  creatorBName: 'Nova',
  campBName: 'Camp Nova',
  campBColorId: 'lagoon',
);
