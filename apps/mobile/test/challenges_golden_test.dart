import 'package:arene_mobile/core/design/arene_images.dart';
import 'package:arene_mobile/core/design/arene_text.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/widgets/arene_bottom_bar.dart';
import 'package:arene_mobile/features/challenges/data/fake_challenge_repository.dart';
import 'package:arene_mobile/features/challenges/presentation/challenges_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/monde_essai.dart';
import 'support/polices.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(chargerPolicesArene);

  testWidgets('golden clair de l’onglet Défis à 390 × 844', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final now = DateTime(2026, 10, 29, 21);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(
          challenges: FakeChallengeRepository(
            clock: () => now,
            flashEndsAt: now.add(const Duration(minutes: 7)),
          ),
        ),
        child: _goldenApp(areneThemeClair(), ChallengesPage(clock: () => now)),
      ),
    );
    await tester.pumpAndSettle();
    await _precache(tester, AreneImages.icones.defiFlash);
    await _precache(tester, AreneImages.icones.vote);
    await _precache(tester, AreneImages.icones.flair);
    await _precache(tester, AreneImages.icones.serie);
    await _precache(tester, AreneImages.icones.gelDeSerie);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/defis-clair.png'),
    );
  });

  testWidgets('les deux vues de l’onglet Défis à 390 × 844', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final now = DateTime(2026, 10, 29, 21);
    final repository = FakeChallengeRepository(
      clock: () => now,
      flashEndsAt: now.add(const Duration(minutes: 7)),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(challenges: repository),
        child: _goldenApp(areneTheme(), ChallengesPage(clock: () => now)),
      ),
    );
    await tester.pumpAndSettle();
    await _precache(tester, AreneImages.icones.defiFlash);
    await _precache(tester, AreneImages.icones.vote);
    await _precache(tester, AreneImages.icones.flair);
    await _precache(tester, AreneImages.icones.serie);
    await _precache(tester, AreneImages.icones.gelDeSerie);
    expect(find.text('Défi flash · 7 min'), findsOneWidget);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Défis')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.text('Défis'),
            ),
          )
          .style
          ?.fontFamily,
      AreneText.family,
    );
    expect(find.text('Quêtes du jour'), findsOneWidget);
    _expectFontSize(tester, 'Ta meilleure danse sur Gbê', 22);
    _expectFontSize(tester, 'Quêtes du jour', 18);
    _expectFontSize(tester, 'Relever le défi', 17);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/defis.png'),
    );

    final weekSection = find.text('La suite de la semaine');
    await tester.scrollUntilVisible(
      weekSection,
      200,
      scrollable: find.byType(Scrollable),
    );
    await Scrollable.ensureVisible(
      tester.element(weekSection),
      alignment: 0,
    );
    await tester.pumpAndSettle();
    expect(weekSection, findsOneWidget);
    expect(find.text('Rendez-vous du dimanche · 18 h'), findsOneWidget);
    expect(find.text('Ton plus beau coucher de soleil'), findsOneWidget);
    expect(find.text('Choisis ton camp'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/defis-suite.png'),
    );
  });

  testWidgets('golden clair de la suite Défis à 390 × 844', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final now = DateTime(2026, 10, 29, 21);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(
          challenges: FakeChallengeRepository(
            clock: () => now,
            flashEndsAt: now.add(const Duration(minutes: 7)),
          ),
        ),
        child: _goldenApp(areneThemeClair(), ChallengesPage(clock: () => now)),
      ),
    );
    await tester.pumpAndSettle();
    await _precache(tester, AreneImages.icones.serie);
    await _precache(tester, AreneImages.icones.gelDeSerie);
    final sundayMeetup = find.text('Rendez-vous du dimanche · 18 h');
    await tester.scrollUntilVisible(
      sundayMeetup,
      200,
      scrollable: find.byType(Scrollable),
    );
    await Scrollable.ensureVisible(tester.element(sundayMeetup), alignment: .1);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/defis-suite-clair.png'),
    );
  });
}

Widget _goldenApp(ThemeData theme, Widget page) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: theme,
  home: Scaffold(
    body: page,
    bottomNavigationBar: AreneBottomBar(
      currentIndex: 2,
      onDestinationSelected: (_) {},
      onPublish: () {},
    ),
  ),
);

void _expectFontSize(WidgetTester tester, String text, double size) {
  final finder = find.text(text);
  expect(finder, findsOneWidget);
  expect(tester.widget<Text>(finder).style?.fontSize, size);
}

Future<void> _precache(WidgetTester tester, String image) async {
  await tester.runAsync(
    () => precacheImage(
      AssetImage(image),
      tester.element(find.byType(ChallengesPage)),
    ),
  );
  await tester.pump();
}
