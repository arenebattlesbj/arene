import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/features/challenges/data/challenge_repository.dart';
import 'package:arene_mobile/features/challenges/data/fake_challenge_repository.dart';
import 'package:arene_mobile/features/challenges/domain/challenge.dart';
import 'package:arene_mobile/features/challenges/presentation/challenge_providers.dart';
import 'package:arene_mobile/features/challenges/presentation/challenges_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final now = DateTime(2026, 10, 29, 21);

void main() {
  test('le temps restant est calculé depuis l’heure de fin', () {
    final challenge = FlashChallenge(
      title: 'Ta meilleure danse sur Gbê',
      category: 'Défi flash',
      endsAt: now.add(const Duration(minutes: 7)),
    );

    expect(challenge.remainingLabel(now), 'Défi flash · 7 min');
    expect(
      challenge.remainingLabel(now.add(const Duration(minutes: 5, seconds: 1))),
      'Défi flash · 2 min',
    );
    expect(
      challenge.remainingLabel(now.add(const Duration(minutes: 7))),
      'Défi terminé · vote en cours',
    );
  });

  testWidgets('une quête achevée affiche une coche verte', (tester) async {
    final repository = FakeChallengeRepository(
      clock: () => now,
      flashEndsAt: now.add(const Duration(minutes: 7)),
    );
    await _pumpPage(tester, repository);

    expect(find.text('Voter'), findsOneWidget);
    expect(find.text('Pronostiquer'), findsOneWidget);
    expect(find.text('Partager'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('+flair et 1 gel de série'), findsOneWidget);
  });

  testWidgets('le camp est enregistré seulement après confirmation', (
    tester,
  ) async {
    final repository = FakeChallengeRepository(
      clock: () => now,
      flashEndsAt: now.add(const Duration(minutes: 7)),
    );
    await _pumpPage(tester, repository);
    await tester.scrollUntilVisible(
      find.text('Team Zinli'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(find.text('Team Zinli'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Team Zinli'));
    await tester.pumpAndSettle();

    expect(find.text('Rejoindre Team Zinli'), findsOneWidget);
    expect(await repository.fetchJoinedCamp(), isNull);

    await tester.tap(find.text('Rejoindre Team Zinli'));
    await tester.pumpAndSettle();

    expect(await repository.fetchJoinedCamp(), ChallengeCamp.zinli);
    expect(find.text('Tu as rejoint Team Zinli'), findsOneWidget);
  });

  testWidgets(
    'les réponses serveur vides ne sont pas remplacées par des exemples',
    (tester) async {
      await _pumpPage(tester, _ServerChallengeRepository());

      expect(
        find.text('Aucun défi n’est ouvert actuellement.'),
        findsOneWidget,
      );
      expect(
        find.text('Aucune quête disponible actuellement.'),
        findsOneWidget,
      );
      expect(
        find.text('Aucun rendez-vous photo n’est ouvert actuellement.'),
        findsOneWidget,
      );
      expect(
        find.text('Aucun camp n’est disponible cette semaine.'),
        findsOneWidget,
      );
      expect(find.text('Ta meilleure danse sur Gbê'), findsNothing);
      expect(find.text('+flair et 1 gel de série'), findsNothing);
    },
  );

  testWidgets('un échec de participation ne confirme pas le choix localement', (
    tester,
  ) async {
    await _pumpPage(
      tester,
      _ServerChallengeRepository(failJoin: true, campAvailable: true),
    );
    await tester.scrollUntilVisible(
      find.text('Camp A serveur'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Camp A serveur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rejoindre Camp A serveur'));
    await tester.pumpAndSettle();

    expect(find.text('Tu as rejoint Camp A serveur'), findsNothing);
    expect(
      find.text('Impossible de rejoindre ce camp : refus du serveur.'),
      findsOneWidget,
    );
  });
}

Future<void> _pumpPage(
  WidgetTester tester,
  ChallengeRepository repository,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [challengeRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: areneTheme(),
        home: ChallengesPage(clock: () => now),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _ServerChallengeRepository implements ChallengeRepository {
  _ServerChallengeRepository({
    this.failJoin = false,
    this.campAvailable = false,
  });

  final bool failJoin;
  final bool campAvailable;

  @override
  Future<DailyChallenges> fetchDailyChallenges() async => const DailyChallenges(
    quests: [],
    activeChallenges: [],
    isServerData: true,
  );

  @override
  Future<ChallengeWeeklyCamp?> fetchCurrentCamp() async => !campAvailable
      ? null
      : ChallengeWeeklyCamp(
          weekStart: '2026-10-26',
          nameA: 'Camp A serveur',
          nameB: 'Camp B serveur',
          membersA: 10,
          membersB: 12,
          selectedSide: null,
          startsAt: DateTime.utc(2026, 10, 26),
          endsAt: DateTime.utc(2026, 11, 2),
        );

  @override
  Future<ChallengeCamp?> fetchJoinedCamp() async => null;

  @override
  Future<void> joinCamp(ChallengeCamp camp) async {
    if (failJoin) {
      throw const ChallengeRepositoryException('refus du serveur.');
    }
  }
}
