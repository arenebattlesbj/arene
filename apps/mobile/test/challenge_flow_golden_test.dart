import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/design/arene_text.dart';
import 'package:arene_mobile/features/challenges/data/fake_challenge_repository.dart';
import 'package:arene_mobile/features/challenges/presentation/challenge_flow_pages.dart';
import 'package:arene_mobile/features/challenges/presentation/challenge_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/polices.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(chargerPolicesArene);

  testWidgets('golden sombre de Relever le défi à 390 × 844', (tester) async {
    await _prepareViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          challengeRepositoryProvider.overrideWithValue(
            FakeChallengeRepository(),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneTheme(),
          home: const ChallengeSubmissionPage(challengeId: 'flash-demo'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.text('Relever le défi'),
            ),
          )
          .style
          ?.fontFamily,
      AreneText.family,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/defi-flash-relever.png'),
    );
  });

  testWidgets('golden clair de Relever le défi à 390 × 844', (tester) async {
    await _prepareViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          challengeRepositoryProvider.overrideWithValue(
            FakeChallengeRepository(),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneThemeClair(),
          home: const ChallengeSubmissionPage(challengeId: 'flash-demo'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/defi-flash-relever-clair.png'),
    );
  });

  testWidgets('golden sombre du vote des défis à 390 × 844', (tester) async {
    await _prepareViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          challengeRepositoryProvider.overrideWithValue(
            FakeChallengeRepository(challengePhase: 'voting'),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneTheme(),
          home: const ChallengeVotePage(challengeId: 'flash-demo'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/defi-vote.png'),
    );
  });

  testWidgets('golden clair du vote des défis à 390 × 844', (tester) async {
    await _prepareViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          challengeRepositoryProvider.overrideWithValue(
            FakeChallengeRepository(challengePhase: 'voting'),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneThemeClair(),
          home: const ChallengeVotePage(challengeId: 'flash-demo'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/defi-vote-clair.png'),
    );
  });
}

Future<void> _prepareViewport(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}
