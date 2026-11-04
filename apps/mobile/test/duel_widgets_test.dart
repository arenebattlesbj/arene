import 'dart:async';

import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/features/duels/data/duel_repository.dart';
import 'package:arene_mobile/features/duels/data/fake_duel_repository.dart';
import 'package:arene_mobile/features/duels/domain/duel.dart';
import 'package:arene_mobile/features/duels/domain/vote_state.dart';
import 'package:arene_mobile/features/duels/presentation/duel_card.dart';
import 'package:arene_mobile/features/duels/presentation/duel_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  final duel = FakeDuelRepository.sampleDuels.first;

  testWidgets('le compte à rebours utilise une heure fixe injectée', (
    tester,
  ) async {
    final timedDuel = Duel(
      id: duel.id,
      question: duel.question,
      category: duel.category,
      campA: duel.campA,
      campB: duel.campB,
      voterCount: duel.voterCount,
      votingClosesAt: DateTime(2026, 11, 4, 18, 1),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          duelRepositoryProvider.overrideWithValue(
            FakeDuelRepository(delay: Duration.zero),
          ),
          duelClockProvider.overrideWithValue(
            () => DateTime(2026, 11, 4, 18, 0),
          ),
        ],
        child: MaterialApp(
          theme: areneTheme(),
          home: DuelScreen(duel: timedDuel),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fin du vote dans 00:01:00'), findsOneWidget);
  });

  testWidgets('la tendance reste cachée et le choix nomme le camp choisi', (
    tester,
  ) async {
    await _pumpCard(tester, FakeDuelRepository(delay: Duration.zero), duel);

    expect(find.textContaining('%'), findsNothing);
    expect(find.text('Choisis ton favori'), findsOneWidget);

    await _choose(tester, 'Nova');
    await tester.pumpAndSettle();
    expect(find.text('Voter pour Nova'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);

    await _choose(tester, 'Zenith');
    await tester.pumpAndSettle();
    expect(find.text('Voter pour Zenith'), findsOneWidget);
    expect(find.text('Voter pour Nova'), findsNothing);
  });

  testWidgets('la carte affiche le camp voté puis ouvre le duel', (
    tester,
  ) async {
    final votedDuel = Duel(
      id: duel.id,
      question: duel.question,
      category: duel.category,
      campA: duel.campA,
      campB: duel.campB,
      voterCount: duel.voterCount,
      selectedCandidateId: duel.campB.id,
      trend: const DuelTrend(campAPercentage: 52, campBPercentage: 48),
    );
    final router = GoRouter(
      initialLocation: '/card',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(body: DuelScreen(duel: duel)),
        ),
        GoRoute(
          path: '/card',
          builder: (context, state) => Scaffold(
            body: SingleChildScrollView(
              child: DuelCard(duel: votedDuel, compact: true),
            ),
          ),
        ),
        GoRoute(
          path: '/duel/:id',
          builder: (context, state) =>
              Scaffold(body: Text('Duels ${state.pathParameters['id']}')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          duelRepositoryProvider.overrideWithValue(
            FakeDuelRepository(delay: Duration.zero),
          ),
        ],
        child: MaterialApp.router(theme: areneTheme(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tu as voté pour Nova'), findsOneWidget);

    final votedButton = find.ancestor(
      of: find.text('Tu as voté pour Nova'),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(votedButton).onPressed, isNotNull);
    await tester.tap(votedButton);
    await tester.pumpAndSettle();

    // Le duel s'ouvre par-dessus la carte (push) : l'écran du duel est affiché.
    expect(
      router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/duel/dance',
    );
    expect(find.text('Duels dance'), findsOneWidget);
  });

  testWidgets('toucher le média l’ouvre en grand sans choisir de camp', (
    tester,
  ) async {
    await _pumpCard(tester, FakeDuelRepository(delay: Duration.zero), duel);

    await tester.tap(
      find.bySemanticsLabel(RegExp('Voir la (photo|vidéo) de Nova en grand')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byType(InteractiveViewer).evaluate().isNotEmpty ||
          find.text('Image indisponible.').evaluate().isNotEmpty ||
          find.text('Une erreur est survenue. Réessaie.').evaluate().isNotEmpty,
      isTrue,
    );

    await tester.tap(
      find.byType(CloseButton).evaluate().isNotEmpty
          ? find.byType(CloseButton)
          : find.byType(BackButton),
    );
    await tester.pumpAndSettle();
    expect(find.text('Choisis ton favori'), findsOneWidget);
    expect(find.textContaining('Voter pour'), findsNothing);
  });

  testWidgets('la confirmation attend la réponse du dépôt', (tester) async {
    final repository = _CompletingRepository();
    await _pumpCard(tester, repository, duel);

    await _choose(tester, 'Nova');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voter pour Nova'));
    await tester.pump();

    expect(find.text('Envoi…'), findsOneWidget);
    expect(find.textContaining('Voix enregistrée'), findsNothing);
    expect(find.textContaining('%'), findsNothing);

    repository.completer.complete(_receipt);
    await tester.pumpAndSettle();
    expect(find.textContaining('Voix enregistrée'), findsOneWidget);
    expect(find.text('52 %'), findsOneWidget);
    expect(find.text('48 %'), findsOneWidget);
    expect(find.text('Résultat officiel à 21 h'), findsOneWidget);
  });

  testWidgets('une erreur permet de réessayer', (tester) async {
    final repository = _FailingOnceRepository();
    await _pumpCard(tester, repository, duel);

    await _choose(tester, 'Nova');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voter pour Nova'));
    await tester.pumpAndSettle();

    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Voix enregistrée'), findsOneWidget);
  });

  testWidgets('un vote enregistré ne permet plus de changer de candidat', (
    tester,
  ) async {
    await _pumpCard(tester, FakeDuelRepository(delay: Duration.zero), duel);

    await _choose(tester, 'Nova');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voter pour Nova'));
    await tester.pumpAndSettle();

    expect(find.text('Choisir'), findsNothing);
    expect(find.text('Tu as voté'), findsOneWidget);
    expect(find.text('Voter pour Zenith'), findsNothing);
    expect(find.textContaining('52 %'), findsOneWidget);
  });

  testWidgets('un vote serveur verrouille le duel sans inventer de reçu', (
    tester,
  ) async {
    final alreadyVotedDuel = Duel(
      id: duel.id,
      question: duel.question,
      category: duel.category,
      campA: duel.campA,
      campB: duel.campB,
      voterCount: duel.voterCount,
      selectedCandidateId: duel.campB.id,
      trend: const DuelTrend(campAPercentage: 52, campBPercentage: 48),
    );
    await _pumpCard(
      tester,
      FakeDuelRepository(delay: Duration.zero),
      alreadyVotedDuel,
    );

    expect(find.text('Tu as voté'), findsOneWidget);
    expect(find.text('Voter pour'), findsNothing);
    expect(find.textContaining('Voix enregistrée'), findsNothing);
    expect(find.textContaining('reçu n°'), findsNothing);
    expect(find.text('52 %'), findsOneWidget);
    expect(find.text('48 %'), findsOneWidget);
    expect(find.text('Résultat officiel à 21 h'), findsOneWidget);
  });
}

Future<void> _pumpCard(
  WidgetTester tester,
  DuelRepository repository,
  Duel duel,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        duelRepositoryProvider.overrideWithValue(repository),
        duelClockProvider.overrideWithValue(() => DateTime(2026, 11, 4, 18, 0)),
      ],
      child: MaterialApp(
        theme: areneTheme(),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: EdgeInsets.all(12),
            child: DuelCard(duel: duel),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const _receipt = VoteReceipt(
  time: '20 h 41',
  number: 48213,
  campAPercentage: 52,
  campBPercentage: 48,
);

class _CompletingRepository implements DuelRepository {
  final completer = Completer<VoteReceipt>();

  @override
  Future<List<Duel>> fetchDuels() async => FakeDuelRepository.sampleDuels;

  @override
  Future<VoteReceipt> submitVote(String duelId, String candidateId) =>
      completer.future;
}

class _FailingOnceRepository implements DuelRepository {
  var _attempts = 0;

  @override
  Future<List<Duel>> fetchDuels() async => FakeDuelRepository.sampleDuels;

  @override
  Future<VoteReceipt> submitVote(String duelId, String candidateId) async {
    _attempts++;
    if (_attempts == 1) {
      throw const DuelRepositoryException('Connexion indisponible.');
    }
    return _receipt;
  }
}

Future<void> _choose(WidgetTester tester, String creatorName) async {
  final panel = find
      .ancestor(of: find.text(creatorName).first, matching: find.byType(Column))
      .first;
  await tester.tap(
    find.descendant(
      of: panel,
      matching: find.widgetWithText(OutlinedButton, 'Choisir'),
    ),
  );
}
