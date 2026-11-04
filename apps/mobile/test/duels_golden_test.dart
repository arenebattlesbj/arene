import 'dart:io';

import 'package:arene_mobile/core/design/arene_images.dart';
import 'package:arene_mobile/core/design/arene_text.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/design/tokens.dart';
import 'package:arene_mobile/core/widgets/arene_bottom_bar.dart';
import 'package:arene_mobile/core/widgets/arene_crown_refresh.dart';
import 'package:arene_mobile/core/widgets/arene_logo.dart';
import 'package:arene_mobile/features/duels/data/fake_duel_repository.dart';
import 'package:arene_mobile/features/duels/domain/duel.dart';
import 'package:arene_mobile/features/duels/presentation/duel_card.dart';
import 'package:arene_mobile/features/duels/presentation/duel_feed.dart';
import 'package:arene_mobile/features/duels/presentation/duel_media.dart';
import 'package:arene_mobile/features/duels/presentation/pronostic_card.dart';
import 'package:arene_mobile/features/home/presentation/home_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/monde_essai.dart';

void main() {
  final duel = FakeDuelRepository.sampleDuels.first;

  testWidgets('goldens clairs de l’accueil et de la carte de duel', (
    tester,
  ) async {
    await _loadFonts();
    _setViewport(tester);

    await _pumpGolden(tester, const HomePage(), theme: areneThemeClair());
    await tester.runAsync(() async {
      await precacheImage(
        AssetImage(AreneImages.coupes.heureDuVerdict),
        tester.element(find.byType(Scaffold).first),
      );
    });
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/accueil-clair.png'),
    );

    await _pumpGolden(
      tester,
      DuelCard(duel: duel, compact: true),
      theme: areneThemeClair(),
    );
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/carte-duel-clair.png'),
    );
  });

  testWidgets('goldens du fil et du parcours de vote à 390 × 844', (
    tester,
  ) async {
    await _loadFonts();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await _pumpGolden(tester, const HomePage());
    await tester.runAsync(() async {
      await precacheImage(
        AssetImage(AreneImages.coupes.heureDuVerdict),
        tester.element(find.byType(Scaffold).first),
      );
    });
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/accueil.png'),
    );

    await tester.runAsync(() async {
      await precacheImage(
        ResizeImage(
          AssetImage(AreneImages.coupes.heureDuVerdict),
          width: 52,
          height: 52,
        ),
        tester.element(find.byType(Scaffold).first),
      );
    });
    await _pumpGolden(tester, DuelScreen(duel: duel));
    await tester.pumpAndSettle();
    final duelLogo = find.descendant(
      of: find.byType(DuelScreen),
      matching: find.byType(AreneLogo),
    );
    expect(duelLogo, findsOneWidget);
    expect(tester.getCenter(duelLogo).dx, closeTo(195, 1));
    expect(
      tester.getSize(find.byType(DuelMedia).first).height,
      greaterThan(390),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/duel-avant.png'),
    );

    await _pumpGolden(tester, _buildDuelFeed());
    await tester.runAsync(() async {
      await precacheImage(
        ResizeImage(
          AssetImage(AreneImages.coupes.heureDuVerdict),
          width: 52,
          height: 52,
        ),
        tester.element(find.byType(MaterialApp)),
      );
    });
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/fil-duels.png'),
    );

    await _pumpGolden(tester, DuelScreen(duel: duel));
    await tester.tap(
      find.bySemanticsLabel(RegExp(r'^Choisir (Les Novas|Camp B)$')),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/duel-choix.png'),
    );

    await tester.tap(find.text('Voter pour Nova'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Voix enregistrée'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/duel-vote.png'),
    );

    await _pumpGolden(tester, PronosticCard(duel: duel, fullScreen: true));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/pronostic.png'),
    );
  });

  testWidgets('goldens des états du duel sans écrans modifiés', (tester) async {
    await _loadFonts();
    _setViewport(tester);

    final duel = FakeDuelRepository.sampleDuels.first;
    await _pumpGolden(tester, DuelCard(duel: duel, compact: true));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/carte-duel.png'),
    );

    final votedDuel = Duel(
      id: duel.id,
      question: duel.question,
      category: duel.category,
      campA: duel.campA,
      campB: duel.campB,
      voterCount: duel.voterCount,
      launchedBy: const DuelLaunchedBy(name: 'Arène', isArene: true),
      selectedCandidateId: duel.campB.id,
      trend: const DuelTrend(campAPercentage: 52, campBPercentage: 48),
    );
    await _pumpGolden(
      tester,
      DuelCard(duel: votedDuel, compact: true),
      theme: areneTheme(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/carte-duel-vote.png'),
    );

    await _pumpGolden(
      tester,
      DuelCard(duel: duel, compact: true),
      theme: areneThemeClair(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/carte-duel-clair.png'),
    );
    await _pumpGolden(
      tester,
      DuelCard(duel: votedDuel, compact: true),
      theme: areneThemeClair(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/carte-duel-vote-clair.png'),
    );

    final videoDuel = Duel(
      id: 'video',
      question: 'Qui a le meilleur freestyle ?',
      category: 'Musique',
      campA: DuelCandidate(
        id: 'nova',
        name: 'Nova',
        camp: DuelCamp.a,
        campName: 'Les Novas',
        initial: 'N',
        mediaType: DuelMediaType.video,
        posterUrl: AreneImages.coupes.heureDuVerdict,
        videoUrl: 'https://example.invalid/nova.mp4',
      ),
      campB: DuelCandidate(
        id: 'orion',
        name: 'Orion',
        camp: DuelCamp.b,
        campName: 'Les Orions',
        initial: 'O',
        mediaType: DuelMediaType.video,
        posterUrl: AreneImages.coupes.heureDuVerdict,
        videoUrl: 'https://example.invalid/orion.mp4',
      ),
      voterCount: 8204,
      votingClosesAt: DateTime(2026, 11, 4, 20, 34),
    );
    await _pumpGolden(tester, DuelScreen(duel: videoDuel));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/duel-video.png'),
    );

    await _pumpGolden(tester, _buildDuelFeed());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/duels-onglet.png'),
    );
  });

  testWidgets('goldens des règles et de la barre', (tester) async {
    await _loadFonts();
    _setViewport(tester);

    final duel = FakeDuelRepository.sampleDuels.first;
    await _pumpGolden(tester, DuelScreen(duel: duel));
    await tester.tap(find.byTooltip('Plus d’options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Règles du duel'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/regles-duel.png'),
    );

    await _pumpGolden(tester, DuelScreen(duel: duel), theme: areneThemeClair());
    await tester.tap(find.byTooltip('Plus d’options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Règles du duel'));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/regles-duel-clair.png'),
    );

    await _pumpGolden(
      tester,
      Scaffold(
        backgroundColor: areneTheme().scaffoldBackgroundColor,
        bottomNavigationBar: AreneBottomBar(
          currentIndex: 0,
          homeNewCount: 3,
          onDestinationSelected: (_) {},
          onPublish: () {},
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/barre-accueil-compteur.png'),
    );
    await _pumpGolden(
      tester,
      Scaffold(
        backgroundColor: areneThemeClair().scaffoldBackgroundColor,
        bottomNavigationBar: AreneBottomBar(
          currentIndex: 0,
          homeNewCount: 9,
          onDestinationSelected: (_) {},
          onPublish: () {},
        ),
      ),
      theme: areneThemeClair(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/barre-accueil-compteur-clair.png'),
    );

    await _pumpGolden(
      tester,
      const Scaffold(body: Center(child: AreneCrownRefresh())),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 450));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/couronne-actualisation.png'),
    );
    await _pumpGolden(
      tester,
      const Scaffold(body: Center(child: AreneCrownRefresh())),
      theme: areneThemeClair(),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 450));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/couronne-actualisation-clair.png'),
    );
  });

  testWidgets('goldens des états d’actualisation de l’accueil', (tester) async {
    _setViewport(tester);
    await _pumpGolden(
      tester,
      Scaffold(
        backgroundColor: areneTheme().scaffoldBackgroundColor,
        bottomNavigationBar: AreneBottomBar(
          currentIndex: 0,
          homeNewCount: 3,
          onDestinationSelected: (_) {},
          onPublish: () {},
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/barre-accueil-compteur.png'),
    );
    await _pumpGolden(
      tester,
      Scaffold(
        backgroundColor: areneThemeClair().scaffoldBackgroundColor,
        bottomNavigationBar: AreneBottomBar(
          currentIndex: 0,
          homeNewCount: 9,
          onDestinationSelected: (_) {},
          onPublish: () {},
        ),
      ),
      theme: areneThemeClair(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/barre-accueil-compteur-clair.png'),
    );
    await _pumpGolden(
      tester,
      const Scaffold(body: Center(child: AreneCrownRefresh())),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 450));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/couronne-actualisation.png'),
    );
    await _pumpGolden(
      tester,
      const Scaffold(body: Center(child: AreneCrownRefresh())),
      theme: areneThemeClair(),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 450));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/couronne-actualisation-clair.png'),
    );
  });

  test(
    'l’échelle typographique et les marges viennent du système de design',
    () {
      expect(AreneText.titleLarge.fontSize, 22);
      expect(AreneText.titleMedium.fontSize, 18);
      expect(AreneText.labelLarge.fontSize, 17);
      expect(AreneText.bodyMedium.fontSize, 15);
      expect(AreneText.labelMedium.fontSize, 13);
      expect(AreneTokens.space16, 16);
      expect(AreneTokens.buttonHeight, 52);
      expect(AreneTokens.vsBadgeSize, 56);
    },
  );

  testWidgets('glisser vers le haut affiche le duel suivant', (tester) async {
    _setViewport(tester);
    await _pumpGolden(tester, _buildDuelFeed());

    expect(find.byKey(const ValueKey('active-duel-dance')), findsOneWidget);
    await tester.drag(
      find.byKey(const ValueKey('duel-feed')),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('active-duel-dance')), findsNothing);
    expect(find.byKey(const ValueKey('active-duel-chant')), findsOneWidget);
  });

  testWidgets('glisser vers Nova le sélectionne sans changer de duel', (
    tester,
  ) async {
    _setViewport(tester);
    await _pumpGolden(tester, _buildDuelFeed());

    await tester.dragFrom(
      tester.getCenter(find.text('Nova').first),
      const Offset(220, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('Voter pour Nova'), findsOneWidget);
    expect(find.byKey(const ValueKey('active-duel-dance')), findsOneWidget);
    expect(find.byKey(const ValueKey('active-duel-chant')), findsNothing);
  });
}

void _setViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Widget _buildDuelFeed() => const DuelFeedScreen(initialDuelId: 'dance');

Future<void> _pumpGolden(
  WidgetTester tester,
  Widget content, {
  ThemeData? theme,
  bool settle = true,
}) async {
  final effectiveTheme = theme ?? areneTheme();
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  await tester.pumpWidget(
    ProviderScope(
      overrides: mondeEssai(clock: () => DateTime(2026, 11, 4, 18, 0)),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: effectiveTheme,
        home:
            content is DuelScreen ||
                content is DuelFeedScreen ||
                content is Scaffold ||
                (content is PronosticCard && content.fullScreen)
            ? content
            : Scaffold(
                backgroundColor: effectiveTheme.scaffoldBackgroundColor,
                body: content is HomePage
                    ? content
                    : SafeArea(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AreneTokens.space12),
                          child: Column(children: [content]),
                        ),
                      ),
                bottomNavigationBar: AreneBottomBar(
                  currentIndex: 0,
                  onDestinationSelected: (_) {},
                  onPublish: () {},
                ),
              ),
      ),
    ),
  );
  // Précharge les images (logo, trophée…) : sinon la capture dépend de l'ordre
  // des tests, selon qu'un test précédent les a déjà décodées ou non.
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  expect(tester.takeException(), isNull);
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
