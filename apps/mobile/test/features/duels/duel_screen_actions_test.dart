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

/// Écran plein écran d'un duel : chaque action fait une seule chose.
/// Toucher le média montre le média, « Choisir » choisit, « Voter pour… » vote.
void main() {
  final duel = FakeDuelRepository.sampleDuels.first;

  testWidgets('toucher le média ouvre le média, sans choisir ni voter', (
    tester,
  ) async {
    final repository = _CountingRepository();
    await _pumpScreen(tester, repository, duel);

    await tester.tap(
      find.bySemanticsLabel(RegExp('Voir la (photo|vidéo) de Nova en grand')),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Nova ·'), findsOneWidget);

    await tester.tap(find.byType(CloseButton));
    await tester.pumpAndSettle();
    expect(find.text('Choisis ton favori'), findsOneWidget);
    expect(find.textContaining('Voter pour'), findsNothing);
    expect(repository.votes, isEmpty);
  });

  testWidgets('en thème clair, le média en grand reste sombre et lisible', (
    tester,
  ) async {
    await _pumpScreen(
      tester,
      _CountingRepository(),
      duel,
      theme: areneThemeClair(),
    );

    await tester.tap(
      find.bySemanticsLabel(RegExp('Voir la (photo|vidéo) de Nova en grand')),
    );
    await tester.pumpAndSettle();

    final title = find.textContaining('Nova ·');
    expect(Theme.of(tester.element(title)).brightness, Brightness.dark);
    expect(
      Theme.of(tester.element(find.byType(CloseButton))).brightness,
      Brightness.dark,
    );
  });

  testWidgets(
    '« Choisir » choisit seulement ; le vote part avec « Voter pour »',
    (tester) async {
      final repository = _CountingRepository();
      await _pumpScreen(tester, repository, duel);

      await tester.tap(_chooseButton(duel.campB));
      await tester.pumpAndSettle();
      expect(find.text('Voter pour Nova'), findsOneWidget);
      expect(find.text('Choisi'), findsOneWidget);
      expect(repository.votes, isEmpty);

      await tester.tap(_chooseButton(duel.campA));
      await tester.pumpAndSettle();
      expect(find.text('Voter pour Zenith'), findsOneWidget);
      expect(repository.votes, isEmpty);

      await tester.tap(find.text('Voter pour Zenith'));
      await tester.pumpAndSettle();
      expect(repository.votes, ['${duel.id}:${duel.campA.id}']);
      expect(find.textContaining('Voix enregistrée'), findsOneWidget);
      expect(find.text('Tu as voté'), findsOneWidget);
      expect(find.text('Choisir'), findsNothing);
    },
  );

  testWidgets('toucher le nom ou le camp ne choisit rien', (tester) async {
    final repository = _CountingRepository();
    await _pumpScreen(tester, repository, duel);

    await tester.tap(find.text('Nova').first);
    await tester.tap(find.text(duel.campB.campName ?? 'Camp B').first);
    await tester.pumpAndSettle();
    expect(find.text('Choisis ton favori'), findsOneWidget);
    expect(repository.votes, isEmpty);
  });

  testWidgets('le compteur dit « 1 votant » et ajoute sa voix confirmée', (
    tester,
  ) async {
    final repository = _CountingRepository();
    await _pumpScreen(tester, repository, _withVoters(duel, 1));
    expect(find.textContaining('1 votant ·'), findsOneWidget);

    await tester.tap(_chooseButton(duel.campB));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voter pour Nova'));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 votants ·'), findsOneWidget);
  });
}

Finder _chooseButton(DuelCandidate candidate) => find.bySemanticsLabel(
  'Choisir ${candidate.campName ?? (candidate.camp == DuelCamp.a ? 'Camp A' : 'Camp B')}',
);

Duel _withVoters(Duel duel, int count) => Duel(
  id: duel.id,
  question: duel.question,
  category: duel.category,
  campA: duel.campA,
  campB: duel.campB,
  voterCount: count,
);

Future<void> _pumpScreen(
  WidgetTester tester,
  DuelRepository repository,
  Duel duel, {
  ThemeData? theme,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [duelRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: theme ?? areneTheme(),
        home: DuelScreen(duel: duel),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _CountingRepository implements DuelRepository {
  final votes = <String>[];

  @override
  Future<List<Duel>> fetchDuels() async => FakeDuelRepository.sampleDuels;

  @override
  Future<VoteReceipt> submitVote(String duelId, String candidateId) async {
    votes.add('$duelId:$candidateId');
    return const VoteReceipt(
      time: '20 h 41',
      number: 3,
      campAPercentage: 50,
      campBPercentage: 50,
    );
  }
}
