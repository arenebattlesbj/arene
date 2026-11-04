import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/features/duels/data/duel_repository.dart';
import 'package:arene_mobile/features/duels/domain/duel.dart';
import 'package:arene_mobile/features/duels/presentation/duel_providers.dart';
import 'package:arene_mobile/features/duels/presentation/pronostic_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('confirme le pronostic uniquement après le succès serveur', (
    tester,
  ) async {
    final repository = _PredictionRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          duelPredictionRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: areneTheme(),
          home: Scaffold(body: PronosticCard(duel: _duel())),
        ),
      ),
    );

    await tester.tap(find.text('Afi'));
    await tester.pump();
    await tester.tap(find.text('Enregistrer mon pronostic'));
    await tester.pumpAndSettle();

    expect(repository.submissions, 1);
    expect(find.textContaining('Pronostic enregistré'), findsOneWidget);
  });

  testWidgets('affiche l’échec serveur et permet un nouvel essai', (
    tester,
  ) async {
    final repository = _PredictionRepository(fail: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          duelPredictionRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: areneTheme(),
          home: Scaffold(body: PronosticCard(duel: _duel())),
        ),
      ),
    );

    await tester.tap(find.text('Afi'));
    await tester.pump();
    await tester.tap(find.text('Enregistrer mon pronostic'));
    await tester.pumpAndSettle();

    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
    expect(find.textContaining('Pronostic enregistré'), findsNothing);

    await tester.tap(find.text('Enregistrer mon pronostic'));
    await tester.pumpAndSettle();
    expect(repository.submissions, 2);
  });

  testWidgets('ne propose pas de pronostic lorsque le serveur ferme le duel', (
    tester,
  ) async {
    final repository = _PredictionRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          duelPredictionRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: areneTheme(),
          home: Scaffold(
            body: PronosticCard(duel: _duel(predictionAvailable: false)),
          ),
        ),
      ),
    );

    expect(
      find.text('Les pronostics sont fermés pour ce duel.'),
      findsOneWidget,
    );
    expect(find.text('Enregistrer mon pronostic'), findsNothing);
    expect(repository.submissions, 0);
  });

  testWidgets('verrouille le choix déjà enregistré par le serveur', (
    tester,
  ) async {
    final repository = _PredictionRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          duelPredictionRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          theme: areneTheme(),
          home: Scaffold(
            body: PronosticCard(
              duel: _duel(pronosticCandidateId: 'candidate-b'),
            ),
          ),
        ),
      ),
    );

    expect(find.textContaining('Pronostic enregistré'), findsOneWidget);
    expect(find.text('Enregistrer mon pronostic'), findsNothing);
    expect(repository.submissions, 0);
  });
}

class _PredictionRepository implements DuelPredictionRepository {
  _PredictionRepository({this.fail = false});

  final bool fail;
  var submissions = 0;

  @override
  @override
  Future<void> submitPrediction(String duelId, String candidateId) async {
    submissions++;
    if (fail) {
      throw const DuelRepositoryException('Le serveur a refusé le pronostic.');
    }
  }
}

Duel _duel({String? pronosticCandidateId, bool predictionAvailable = true}) =>
    Duel(
      id: 'duel-1',
      question: 'Qui danse le mieux ?',
      category: 'Danse',
      campA: const DuelCandidate(
        id: 'candidate-a',
        name: 'Afi',
        camp: DuelCamp.a,
        initial: 'A',
      ),
      campB: const DuelCandidate(
        id: 'candidate-b',
        name: 'Nova',
        camp: DuelCamp.b,
        initial: 'N',
      ),
      voterCount: 10,
      pronosticCandidateId: pronosticCandidateId,
      predictionAvailable: predictionAvailable,
    );
