import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/widgets/arene_bottom_bar.dart';
import 'package:arene_mobile/features/duels/data/duel_repository.dart';
import 'package:arene_mobile/features/duels/domain/duel.dart';
import 'package:arene_mobile/features/duels/domain/vote_state.dart';
import 'package:arene_mobile/features/duels/presentation/duel_providers.dart';
import 'package:arene_mobile/features/duels/presentation/duels_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/polices.dart';

void main() {
  test('accumule les pages sans doublon et termine au curseur nul', () async {
    final repository = _PagedRepository();
    final controller = DuelsController(repository);

    await controller.loadNext();
    expect(controller.state.items.map((duel) => duel.id), ['duel-a']);
    expect(controller.state.hasMore, isTrue);

    await controller.loadNext();
    expect(controller.state.items.map((duel) => duel.id), ['duel-a', 'duel-b']);
    expect(controller.state.hasMore, isFalse);
    expect(repository.cursors, [null, 'page-2']);

    await controller.loadNext();
    expect(repository.cursors, [null, 'page-2']);
    controller.dispose();
  });

  test(
    'une erreur de page conserve les duels et permet un nouvel essai',
    () async {
      final repository = _PagedRepository(failSecondPageOnce: true);
      final controller = DuelsController(repository);

      await controller.loadNext();
      await controller.loadNext();
      expect(controller.state.items.map((duel) => duel.id), ['duel-a']);
      expect(controller.state.error, 'Réseau indisponible.');
      expect(controller.state.hasMore, isTrue);

      await controller.loadNext();
      expect(controller.state.items.map((duel) => duel.id), [
        'duel-a',
        'duel-b',
      ]);
      expect(controller.state.error, isNull);
      expect(repository.cursors, [null, 'page-2', 'page-2']);
      controller.dispose();
    },
  );

  testWidgets('la page duels charge la suite en plein écran', (tester) async {
    final repository = _PagedRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [duelRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(theme: areneTheme(), home: const DuelsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('duels-page-view')), findsOneWidget);
    expect(find.text('Qui livre la meilleure danse ?'), findsOneWidget);
    expect(find.text('Charger la suite'), findsNothing);
    // Dans l'onglet, la barre de navigation et le retour sont ceux de
    // l'application : l'écran du duel n'en ajoute pas (anomalie du 5 novembre).
    expect(find.byType(AreneBottomBar), findsNothing);
    expect(find.byTooltip('Retour'), findsNothing);

    await tester.drag(
      find.byKey(const ValueKey('duels-page-view')),
      const Offset(0, -600),
    );
    await tester.pumpAndSettle();

    expect(repository.cursors, contains('page-2'));
    expect(find.text('Qui livre la meilleure danse ?'), findsNothing);
    expect(find.text('Qui livre le meilleur remix ?'), findsOneWidget);
  });

  testWidgets('fin après le dernier duel et golden du vrai écran', (
    tester,
  ) async {
    await chargerPolicesArene();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final repository = _PagedRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [duelRepositoryProvider.overrideWithValue(repository)],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneTheme(),
          home: const DuelsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byKey(const ValueKey('duels-page-view')),
      const Offset(0, -844),
    );
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey('duels-page-view')),
      const Offset(0, -844),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Tu as vu tous les duels du jour. Verdict à 21 h.'),
      findsOneWidget,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../goldens/duels-fin.png'),
    );
  });

  testWidgets('aucun duel affiche son état vide réel', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          duelRepositoryProvider.overrideWithValue(_EmptyRepository()),
        ],
        child: MaterialApp(theme: areneTheme(), home: const DuelsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Pas de duel en cours. Reviens demain matin !'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('duels-page-view')), findsNothing);
  });
}

class _EmptyRepository implements DuelRepository {
  @override
  Future<List<Duel>> fetchDuels() async => const [];

  @override
  Future<VoteReceipt> submitVote(String duelId, String candidateId) =>
      throw UnimplementedError();
}

class _PagedRepository implements PaginatedDuelRepository {
  _PagedRepository({this.failSecondPageOnce = false});

  final bool failSecondPageOnce;
  final List<String?> cursors = [];
  var _failedSecondPage = false;

  @override
  Future<DuelPage> fetchDuelsPage(String? cursor) async {
    cursors.add(cursor);
    if (cursor == 'page-2' && failSecondPageOnce && !_failedSecondPage) {
      _failedSecondPage = true;
      throw const DuelRepositoryException('Réseau indisponible.');
    }
    if (cursor == null) {
      return DuelPage(items: [_duelA], nextCursor: 'page-2');
    }
    return const DuelPage(items: [_duelA, _duelB], nextCursor: null);
  }

  @override
  Future<List<Duel>> fetchDuels() async => [_duelA, _duelB];

  @override
  Future<VoteReceipt> submitVote(String duelId, String candidateId) =>
      throw UnimplementedError();
}

const _candidateA = DuelCandidate(
  id: 'candidate-a',
  name: 'Afi',
  camp: DuelCamp.a,
  initial: 'A',
);
const _candidateB = DuelCandidate(
  id: 'candidate-b',
  name: 'Nova',
  camp: DuelCamp.b,
  initial: 'N',
);

const _duelA = Duel(
  id: 'duel-a',
  question: 'Qui livre la meilleure danse ?',
  category: 'Danse',
  campA: _candidateA,
  campB: _candidateB,
  voterCount: 15,
);
const _duelB = Duel(
  id: 'duel-b',
  question: 'Qui livre le meilleur remix ?',
  category: 'Musique',
  campA: _candidateA,
  campB: _candidateB,
  voterCount: 12,
);
