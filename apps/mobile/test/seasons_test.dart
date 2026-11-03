import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/features/seasons/data/fake_season_repository.dart';
import 'package:arene_mobile/features/seasons/domain/season.dart';
import 'package:arene_mobile/features/seasons/presentation/seasons_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('le tableau forme le tour suivant avec les vainqueurs', () {
    final nextRound = advanceSeasonRound([
      FakeSeasonRepository.quarterFinals[0],
      const SeasonMatch(
        creatorA: SeasonCreator(
          name: 'Nova',
          points: 11940,
          talent: SeasonTalent.music,
        ),
        creatorB: SeasonCreator(
          name: 'Kenza',
          points: 11520,
          talent: SeasonTalent.fashion,
        ),
        winner: SeasonCreator(
          name: 'Nova',
          points: 11940,
          talent: SeasonTalent.music,
        ),
      ),
    ]);

    expect(nextRound, hasLength(1));
    expect(nextRound.single.creatorA.name, 'Zenith');
    expect(nextRound.single.creatorB.name, 'Nova');
    expect(
      advanceSeasonRound([FakeSeasonRepository.quarterFinals[1]]),
      isEmpty,
    );
  });

  test('le classement des tribus privilégie la participation', () {
    final sorted = sortSeasonTribes([
      const SeasonTribe(
        creatorName: 'Nova',
        activeSupporters: 900,
        energy: 100,
      ),
      const SeasonTribe(
        creatorName: 'Zenith',
        activeSupporters: 1200,
        energy: 40,
      ),
      const SeasonTribe(creatorName: 'Afi', activeSupporters: 1200, energy: 80),
    ]);

    expect(sorted.map((tribe) => tribe.creatorName), ['Afi', 'Zenith', 'Nova']);
  });

  testWidgets(
    'saison et classement signalent l’absence de route de découverte',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: areneTheme(), home: const SeasonPage()),
      );
      expect(
        find.textContaining('ne fournit pas encore la liste'),
        findsOneWidget,
      );
      expect(find.text('Saison 1 · Les Voix de Cotonou'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(theme: areneTheme(), home: const RankingPage()),
      );
      expect(
        find.textContaining('ne fournit pas encore de saison'),
        findsOneWidget,
      );
      expect(find.text('Zenith'), findsNothing);
    },
  );

  testWidgets(
    'le générique affiche uniquement les personnes reçues du serveur',
    (tester) async {
      await _pumpCredits(tester, _StubSeasonRepository());

      expect(find.text('MayaStyle'), findsOneWidget);
      expect(find.text('Nova'), findsNothing);
      expect(find.text('Les personnes ayant voté'), findsOneWidget);
    },
  );

  testWidgets('le générique permet de parcourir les pages serveur', (
    tester,
  ) async {
    await _pumpCredits(tester, _StubSeasonRepository(paginated: true));

    expect(find.text('Voix page 1'), findsOneWidget);
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Voix page 2'), findsOneWidget);
    await tester.tap(find.text('Précédent'));
    await tester.pumpAndSettle();
    expect(find.text('Voix page 1'), findsOneWidget);
  });

  testWidgets('un identifiant invalide et une liste vide sont explicites', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: areneTheme(),
          home: const SeasonCreditsPage(seasonId: '1'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Le générique de cette saison est indisponible.'),
      findsOneWidget,
    );

    await _pumpCredits(tester, _StubSeasonRepository(empty: true));
    expect(find.text('Aucun nom à afficher pour cette page.'), findsOneWidget);
  });
}

const _seasonId = 'c056af4d-a7a2-4c0c-8e17-c69a59af8d34';

Future<void> _pumpCredits(
  WidgetTester tester,
  SeasonRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [seasonRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        theme: areneTheme(),
        home: const SeasonCreditsPage(seasonId: _seasonId),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _StubSeasonRepository implements SeasonRepository {
  _StubSeasonRepository({this.paginated = false, this.empty = false});

  final bool paginated;
  final bool empty;

  @override
  Future<SeasonCreditsPageData> fetchCredits(
    String seasonId, {
    String? cursor,
  }) async {
    if (empty) return const SeasonCreditsPageData(names: []);
    if (!paginated) {
      return const SeasonCreditsPageData(names: ['MayaStyle']);
    }
    return cursor == null
        ? const SeasonCreditsPageData(
            names: ['Voix page 1'],
            nextCursor: 'page-2',
          )
        : const SeasonCreditsPageData(names: ['Voix page 2']);
  }
}
