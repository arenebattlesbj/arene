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

    expect(find.text('Semaine 2 sur 2'), findsOneWidget);
    expect(find.text('Finale · Champion de saison'), findsOneWidget);
    expect(find.text('Me le rappeler'), findsOneWidget);
    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(find.text('Les Amazones'), findsOneWidget);
  });

  testWidgets('les trois classements lisent les données du serveur', (
    tester,
  ) async {
    await _pump(tester, const RankingPage(), _StubSeasonRepository());
    expect(find.text('Zenith'), findsOneWidget);
    expect(find.text('3 victoires · 300 voix · 2 de suite'), findsOneWidget);
    expect(find.text('Général'), findsOneWidget);
    expect(find.text('Créateurs'), findsOneWidget);
    expect(find.text('Communautés'), findsOneWidget);
    expect(find.text('Toutes'), findsOneWidget);

    await tester.tap(find.text('Communautés'));
    await tester.pumpAndSettle();
    expect(find.text('Les Amazones'), findsOneWidget);
    expect(find.widgetWithText(CircleAvatar, 'Z'), findsOneWidget);

    await tester.tap(find.text('Votants'));
    await tester.pumpAndSettle();
    expect(find.text('MayaStyle'), findsOneWidget);
    expect(find.text('Tu es 128e'), findsOneWidget);
    expect(find.widgetWithText(CircleAvatar, 'M'), findsOneWidget);
  });

  testWidgets('le générique affiche les noms reçus du serveur', (tester) async {
    await _pumpCredits(tester, _StubSeasonRepository());

    expect(
      find.text('LES VOIX DE COTONOU · UNE SAISON ÉCRITE PAR 48 VOIX'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Coupe de champion de saison'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Le plus grand cri : Les Amazones'),
      300,
    );
    expect(find.text('Le Jury'), findsOneWidget);
    expect(find.text('Le Jury du Peuple'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('ILS ONT VOTÉ'), 300);
    expect(find.text('ILS ONT VOTÉ'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('MayaStyle · toi'), 300);
    expect(find.text('MayaStyle · toi'), findsOneWidget);
    expect(
      find.text('Partager : mon nom est dans le générique'),
      findsOneWidget,
    );
    expect(find.text('Suivant'), findsNothing);
    expect(find.text('Précédent'), findsNothing);
  });

  testWidgets('le générique charge les pages suivantes en défilant', (
    tester,
  ) async {
    await _pumpCredits(tester, _StubSeasonRepository(paginated: true));

    await tester.scrollUntilVisible(find.text('Voix page 1'), 300);
    expect(find.text('Voix page 1'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -4000));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Voix page 2'), 300);
    expect(find.text('Voix page 2'), findsOneWidget);
  });

  testWidgets('le Jury affiche les sept choix révélés', (tester) async {
    await _pump(
      tester,
      const PeopleJuryPage(battleId: 'battle'),
      _StubSeasonRepository(),
    );

    expect(find.text('Le Jury du Peuple a choisi'), findsOneWidget);
    expect(find.text('Aïcha'), findsOneWidget);
    expect(find.text('Zenith'), findsWidgets);
    expect(find.text('Nova'), findsWidgets);
    expect(find.text('Vérifier le tirage'), findsOneWidget);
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
    _pump(
      tester,
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: const SeasonCreditsPage(seasonId: _seasonId),
      ),
      repository,
    );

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
        tribeName: 'Les Amazones',
        creatorName: 'Zenith',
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
  ) async => (await fetchCurrent())!.tribes;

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
          roll: _creditsRoll,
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
          roll: _creditsRoll,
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
            campColorId: 'lagoon',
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

const _creditsRoll = SeasonCreditsRoll(
  seasonName: 'Les Voix de Cotonou',
  voteCount: 48,
  championName: 'Nova',
  creatorNames: ['Zenith', 'Nova', 'Afi'],
  juryNames: ['Mina', 'Sena'],
  peopleJuryNames: ['Aïcha', 'Tunde'],
  loudestTribe: 'Les Amazones',
  decisiveVoiceNames: ['MayaStyle'],
);
