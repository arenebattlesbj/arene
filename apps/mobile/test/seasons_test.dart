import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/features/seasons/data/season_repository.dart';
import 'package:arene_mobile/features/seasons/domain/season.dart';
import 'package:arene_mobile/features/seasons/presentation/seasons_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('la saison affiche son tableau et le classement des tribus', (
    tester,
  ) async {
    await _pump(tester, const SeasonPage(), _StubSeasonRepository());

    expect(find.text('Saison 1 · Les Voix de Cotonou'), findsOneWidget);
    expect(find.text('Prochain match'), findsOneWidget);
    expect(find.text('Les Amazones'), findsOneWidget);
    expect(find.text('Vainqueur : Zenith'), findsOneWidget);
  });

  testWidgets('les trois classements lisent les données du serveur', (
    tester,
  ) async {
    await _pump(tester, const RankingPage(), _StubSeasonRepository());
    expect(find.text('Zenith'), findsOneWidget);
    expect(find.text('3 victoires · 300 voix · 2 de suite'), findsOneWidget);

    await tester.tap(find.text('Tribus'));
    await tester.pumpAndSettle();
    expect(find.text('Les Amazones'), findsOneWidget);

    await tester.tap(find.text('Votants'));
    await tester.pumpAndSettle();
    expect(find.text('MayaStyle'), findsOneWidget);
    expect(find.text('Tu es 128e'), findsOneWidget);
  });

  testWidgets('le générique affiche les noms reçus du serveur', (tester) async {
    await _pumpCredits(tester, _StubSeasonRepository());

    expect(find.text('MayaStyle'), findsOneWidget);
    expect(find.text('Les personnes ayant voté'), findsOneWidget);
    expect(
      find.text('Partager : mon nom est dans le générique'),
      findsOneWidget,
    );
  });

  testWidgets('le générique parcourt les pages du serveur', (tester) async {
    await _pumpCredits(tester, _StubSeasonRepository(paginated: true));

    expect(find.text('Voix page 1'), findsOneWidget);
    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();
    expect(find.text('Voix page 2'), findsOneWidget);
    await tester.tap(find.text('Précédent'));
    await tester.pumpAndSettle();
    expect(find.text('Voix page 1'), findsOneWidget);
  });

  testWidgets('le Jury affiche les sept choix révélés', (tester) async {
    await _pump(
      tester,
      const PeopleJuryPage(battleId: 'battle'),
      _StubSeasonRepository(),
    );

    expect(find.text('Le Jury du Peuple a choisi'), findsOneWidget);
    expect(find.text('Aïcha'), findsOneWidget);
    expect(find.text('Zenith'), findsNWidgets(4));
    expect(find.text('Nova'), findsNWidgets(3));
    expect(find.text('Tirage vérifiable'), findsOneWidget);
  });
}

const _seasonId = 'c056af4d-a7a2-4c0c-8e17-c69a59af8d34';

Future<void> _pump(
  WidgetTester tester,
  Widget page,
  SeasonRepository repository,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [seasonRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: areneTheme(),
        home: page,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpCredits(WidgetTester tester, SeasonRepository repository) =>
    _pump(tester, const SeasonCreditsPage(seasonId: _seasonId), repository);

class _StubSeasonRepository implements SeasonRepository {
  _StubSeasonRepository({this.paginated = false});

  final bool paginated;

  @override
  Future<SeasonSnapshot?> fetchCurrent() async => SeasonSnapshot(
    id: _seasonId,
    name: 'Saison test',
    status: 'active',
    currentWeek: 2,
    totalWeeks: 3,
    startsAt: DateTime.utc(2026, 11),
    endsAt: DateTime.utc(2026, 12),
    matches: const [
      SeasonMatch(
        id: 'one',
        round: 1,
        position: 0,
        creatorA: SeasonCreator(
          id: 'zenith',
          name: 'Zenith',
          points: 300,
          talent: SeasonTalent.dance,
        ),
        creatorB: SeasonCreator(
          id: 'nova',
          name: 'Nova',
          points: 250,
          talent: SeasonTalent.music,
        ),
        winner: SeasonCreator(
          id: 'zenith',
          name: 'Zenith',
          points: 300,
          talent: SeasonTalent.dance,
        ),
        status: 'completed',
      ),
      SeasonMatch(
        id: 'two',
        round: 1,
        position: 1,
        creatorA: SeasonCreator(
          id: 'afi',
          name: 'Afi',
          points: 220,
          talent: SeasonTalent.music,
        ),
        creatorB: SeasonCreator(
          id: 'kenza',
          name: 'Kenza',
          points: 210,
          talent: SeasonTalent.fashion,
        ),
        status: 'ready',
        duelId: '00000000-0000-4000-8000-000000000001',
      ),
    ],
    tribes: const [
      SeasonTribe(
        creatorName: 'Les Amazones',
        activeSupporters: 12,
        energy: 82,
      ),
    ],
  );

  @override
  Future<List<SeasonCreatorStanding>> fetchCreatorRanking(
    String seasonId,
    String period,
  ) async => const [
    SeasonCreatorStanding(
      rank: 1,
      creator: SeasonCreator(
        id: 'zenith',
        name: 'Zenith',
        points: 300,
        talent: SeasonTalent.dance,
      ),
      wins: 3,
      votesReceived: 300,
      winStreak: 2,
    ),
  ];

  @override
  Future<List<SeasonTribe>> fetchTribeRanking(
    String seasonId,
    String period,
  ) async =>
      (await fetchCurrent())!.tribes;

  @override
  Future<SeasonVoterRankingPage> fetchVoterRanking(
    String seasonId,
    String period,
  ) async => const SeasonVoterRankingPage(
    myRank: 128,
    items: [
      SeasonVoterStanding(
        rank: 1,
        name: 'MayaStyle',
        flair: 220,
        isCurrentUser: false,
      ),
    ],
  );

  @override
  Future<SeasonCreditsPageData> fetchCredits(
    String seasonId, {
    String? cursor,
  }) async => paginated
      ? SeasonCreditsPageData(
          entries: [
            SeasonCreditEntry(
              name: cursor == null ? 'Voix page 1' : 'Voix page 2',
              isCurrentUser: false,
            ),
          ],
          nextCursor: cursor == null ? 'page-2' : null,
          shareUrl: 'https://arene.example.bj/generique/$seasonId',
        )
      : const SeasonCreditsPageData(
          entries: [SeasonCreditEntry(name: 'MayaStyle', isCurrentUser: true)],
          shareUrl: 'https://arene.example.bj/generique/season',
        );

  @override
  Future<PeopleJuryPanel> fetchPeopleJury(String battleId) async =>
      const PeopleJuryPanel(
        status: 'revealed',
        candidateHash: 'hash',
        seedCommitment: 'commitment',
        verificationSeed: 'seed',
        contestants: [
          PeopleJuryContestant(
            side: 'A',
            name: 'Zenith',
            campName: 'Les Lions',
            campColorId: 'lagon',
            avatarUrl: null,
          ),
          PeopleJuryContestant(
            side: 'B',
            name: 'Nova',
            campName: 'Les Étoiles',
            campColorId: 'rose',
            avatarUrl: null,
          ),
        ],
        members: [
          PeopleJuryMember(name: 'Aïcha', avatarUrl: null, choiceSide: 'A'),
          PeopleJuryMember(name: 'Yao', avatarUrl: null, choiceSide: 'B'),
          PeopleJuryMember(name: 'Mireille', avatarUrl: null, choiceSide: 'A'),
          PeopleJuryMember(name: 'Boris', avatarUrl: null, choiceSide: 'A'),
          PeopleJuryMember(name: 'Sènami', avatarUrl: null, choiceSide: 'B'),
          PeopleJuryMember(name: 'Koffi', avatarUrl: null, choiceSide: 'A'),
          PeopleJuryMember(name: 'Dossi', avatarUrl: null, choiceSide: 'B'),
        ],
      );
}
