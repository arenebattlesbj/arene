import 'dart:async';
import 'dart:io';

import 'package:arene_mobile/core/design/arene_images.dart';
import 'package:arene_mobile/core/design/arene_palette.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/features/profile/data/fake_profile_repository.dart';
import 'package:arene_mobile/features/profile/data/profile_repository.dart';
import 'package:arene_mobile/features/profile/domain/profile.dart';
import 'package:arene_mobile/features/profile/presentation/profile_page.dart';
import 'package:arene_mobile/features/profile/presentation/profile_providers.dart';
import 'package:arene_mobile/features/seasons/data/season_repository.dart';
import 'package:arene_mobile/features/seasons/domain/season.dart';
import 'package:arene_mobile/features/seasons/presentation/seasons_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/polices.dart';

void main() {
  testWidgets('goldens du lot 9 à 390 × 844', (tester) async {
    await chargerPolicesArene();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final previousHttpClientProvider = debugNetworkImageHttpClientProvider;
    debugNetworkImageHttpClientProvider = _imageHttpClient;
    try {
      for (final (themeName, palette) in [
        ('nuit', ArenePalette.nuit),
        ('clair', ArenePalette.clair),
      ]) {
        await _pump(tester, const SeasonPage(), palette: palette);
        await _precacheAssets(tester);
        expect(find.text('Semaine 2 sur 8'), findsOneWidget);
        expect(find.byTooltip('Dossi'), findsOneWidget);
        expect(find.text('Finale · Champion de saison'), findsOneWidget);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/saison-tableau-$themeName.png'),
        );

        for (final category in [
          'Général',
          'Créateurs',
          'Communautés',
          'Votants',
        ]) {
          await _pump(tester, const RankingPage(), palette: palette);
          await _precacheAssets(tester);
          await tester.ensureVisible(find.text(category));
          await tester.tap(find.text(category));
          await tester.pumpAndSettle();
          if (category == 'Créateurs') {
            expect(find.text('Zenith_Officiel'), findsOneWidget);
          }
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/classement-${_categoryName(category)}-$themeName.png',
            ),
          );
        }

        await _pump(
          tester,
          const ProfilePage(initialTab: ProfileTab.showcase),
          palette: palette,
          profileRepository: _GoldenProfileRepository(),
        );
        await _precacheAssets(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/vitrine-coupes-$themeName.png'),
        );

        await _pump(
          tester,
          const ProfilePage(initialTab: ProfileTab.badges),
          palette: palette,
          profileRepository: _GoldenProfileRepository(),
        );
        await _precacheAssets(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/vitrine-badges-$themeName.png'),
        );
      }

      await _pump(
        tester,
        const PeopleJuryPage(battleId: 'battle'),
        palette: ArenePalette.nuit,
      );
      await _precacheAssets(tester);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is CircleAvatar && widget.radius == 28,
        ),
        findsNWidgets(2),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/jury-du-peuple.png'),
      );

      await _pump(
        tester,
        const SeasonCreditsPage(seasonId: _GoldenSeasonRepository.seasonId),
        palette: ArenePalette.nuit,
      );
      await _precacheAssets(tester);
      expect(
        find.bySemanticsLabel('Coupe de champion de saison'),
        findsOneWidget,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/generique.png'),
      );
    } finally {
      debugNetworkImageHttpClientProvider = previousHttpClientProvider;
    }
  });
}

const _zenithUrl = 'https://images.example.test/zenith';
const _dakoUrl = 'https://images.example.test/dako';
const _linaUrl = 'https://images.example.test/lina';
const _soraUrl = 'https://images.example.test/sora';
const _mayaUrl = 'https://images.example.test/maya';
const _imageUrls = [_zenithUrl, _dakoUrl, _linaUrl, _soraUrl, _mayaUrl];

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  required ArenePalette palette,
  ProfileRepository? profileRepository,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        seasonRepositoryProvider.overrideWithValue(_GoldenSeasonRepository()),
        if (profileRepository != null)
          profileRepositoryProvider.overrideWithValue(profileRepository),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: areneTheme(palette),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: page,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _precacheAssets(WidgetTester tester) async {
  final context = tester.element(find.byType(MaterialApp));
  await tester.runAsync(() async {
    for (final asset in AreneImages.all) {
      await precacheImage(AssetImage(asset), context);
    }
    for (final image in [
      AreneImages.coupes.vainqueurBataille,
      AreneImages.coupes.coupeSupporters,
      AreneImages.coupes.championSaison,
    ]) {
      await precacheImage(
        ResizeImage(AssetImage(image), width: 132, height: 132),
        context,
      );
    }
    for (final image in [
      AreneImages.badges.createurPremiereVictoire,
      AreneImages.badges.createurRemontee,
      AreneImages.badges.createurInvaincu,
      AreneImages.badges.votantVoixDecisive,
      AreneImages.badges.votantSerie,
      AreneImages.badges.votantOracle,
      AreneImages.badges.tribuPlusGrandCri,
      AreneImages.badges.tribuChampionne,
      AreneImages.badges.tribuFidele,
    ]) {
      await precacheImage(
        ResizeImage(AssetImage(image), width: 70, height: 70),
        context,
      );
    }
    for (final url in _imageUrls) {
      await precacheImage(NetworkImage(url), context);
    }
  });
  await tester.pump();
}

String _categoryName(String category) => switch (category) {
  'Général' => 'general',
  'Créateurs' => 'createurs',
  'Communautés' => 'tribus',
  _ => 'votants',
};

HttpClient _imageHttpClient() => _GoldenImageHttpClient({
  '/zenith': File('test/fixtures/commentaires-avatar-koffi.png')
      .readAsBytesSync(),
  '/dako': File('test/fixtures/commentaires-avatar-aicha.png')
      .readAsBytesSync(),
  '/lina': File('test/fixtures/commentaires-avatar-lina.png').readAsBytesSync(),
  '/sora': File('test/fixtures/commentaires-avatar-maya.png').readAsBytesSync(),
  '/maya': File('test/fixtures/commentaires-avatar-moi.png').readAsBytesSync(),
});

class _GoldenImageHttpClient implements HttpClient {
  _GoldenImageHttpClient(this.images);

  final Map<String, List<int>> images;

  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    final bytes = images[url.path];
    if (bytes == null) {
      throw HttpException('Image de golden inconnue : ${url.path}', uri: url);
    }
    return _GoldenImageHttpRequest(bytes);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GoldenImageHttpRequest implements HttpClientRequest {
  _GoldenImageHttpRequest(this.bytes);

  final List<int> bytes;

  @override
  HttpHeaders get headers => _GoldenImageHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _GoldenImageHttpResponse(bytes);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GoldenImageHttpResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _GoldenImageHttpResponse(this.bytes);

  final List<int> bytes;

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => bytes.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  HttpHeaders get headers => _GoldenImageHttpHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(bytes).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GoldenImageHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _GoldenSeasonRepository implements SeasonRepository {
  static const seasonId = 'c056af4d-a7a2-4c0c-8e17-c69a59af8d34';

  static const zenith = SeasonCreator(
    id: 'zenith',
    name: 'Zenith_Officiel',
    points: 12418,
    talent: SeasonTalent.dance,
    avatarUrl: _zenithUrl,
  );
  static const dako = SeasonCreator(
    id: 'dako',
    name: 'DakoStyle',
    points: 9900,
    talent: SeasonTalent.fashion,
    avatarUrl: _dakoUrl,
  );
  static const lina = SeasonCreator(
    id: 'lina',
    name: 'Lina_Style',
    points: 8760,
    talent: SeasonTalent.comedy,
    avatarUrl: _linaUrl,
  );
  static const sora = SeasonCreator(
    id: 'sora',
    name: 'Sora',
    points: 7420,
    talent: SeasonTalent.cooking,
    avatarUrl: _soraUrl,
  );
  static const nova = SeasonCreator(
    id: 'nova',
    name: 'Nova',
    points: 7400,
    talent: SeasonTalent.dance,
    avatarUrl: _mayaUrl,
  );
  static const koffi = SeasonCreator(
    id: 'koffi',
    name: 'Koffi',
    points: 7200,
    talent: SeasonTalent.music,
    avatarUrl: _zenithUrl,
  );
  static const aicha = SeasonCreator(
    id: 'aicha',
    name: 'Aïcha',
    points: 7000,
    talent: SeasonTalent.comedy,
    avatarUrl: _dakoUrl,
  );
  static const kenza = SeasonCreator(
    id: 'kenza',
    name: 'Kenza',
    points: 6800,
    talent: SeasonTalent.fashion,
    avatarUrl: _linaUrl,
  );
  static const afi = SeasonCreator(
    id: 'afi',
    name: 'Afi',
    points: 6600,
    talent: SeasonTalent.cooking,
    avatarUrl: _soraUrl,
  );
  static const momo = SeasonCreator(
    id: 'momo',
    name: 'Momo',
    points: 6400,
    talent: SeasonTalent.dance,
    avatarUrl: _mayaUrl,
  );
  static const jojo = SeasonCreator(
    id: 'jojo',
    name: 'Jojo',
    points: 6200,
    talent: SeasonTalent.music,
    avatarUrl: _zenithUrl,
  );
  static const yao = SeasonCreator(
    id: 'yao',
    name: 'Yao',
    points: 6000,
    talent: SeasonTalent.comedy,
    avatarUrl: _dakoUrl,
  );
  static const senami = SeasonCreator(
    id: 'senami',
    name: 'Sènami',
    points: 5800,
    talent: SeasonTalent.fashion,
    avatarUrl: _linaUrl,
  );
  static const mireille = SeasonCreator(
    id: 'mireille',
    name: 'Mireille',
    points: 5600,
    talent: SeasonTalent.cooking,
    avatarUrl: _soraUrl,
  );
  static const boris = SeasonCreator(
    id: 'boris',
    name: 'Boris',
    points: 5400,
    talent: SeasonTalent.dance,
    avatarUrl: _mayaUrl,
  );
  static const dossi = SeasonCreator(
    id: 'dossi',
    name: 'Dossi',
    points: 5200,
    talent: SeasonTalent.music,
    avatarUrl: _zenithUrl,
  );
  static const entrants = [
    zenith,
    dako,
    lina,
    sora,
    nova,
    koffi,
    aicha,
    kenza,
    afi,
    momo,
    jojo,
    yao,
    senami,
    mireille,
    boris,
    dossi,
  ];

  @override
  Future<SeasonSnapshot?> fetchCurrent() async => SeasonSnapshot(
    id: seasonId,
    name: 'Saison 1 · Les Voix de Cotonou',
    status: 'active',
    currentWeek: 2,
    totalWeeks: 8,
    startsAt: DateTime.utc(2026, 11, 1),
    endsAt: DateTime.utc(2027, 6, 30),
    matches: _matches(),
    tribes: const [
      SeasonTribe(
        tribeName: 'Les Amazones',
        creatorName: 'Zenith_Officiel',
        activeSupporters: 12,
        energy: 82,
        avatarUrl: _zenithUrl,
      ),
      SeasonTribe(
        tribeName: 'Les Guerriers',
        creatorName: 'DakoStyle',
        activeSupporters: 9,
        energy: 61,
        avatarUrl: _dakoUrl,
      ),
      SeasonTribe(
        tribeName: 'Les Étoiles',
        creatorName: 'Lina_Style',
        activeSupporters: 7,
        energy: 43,
        avatarUrl: _linaUrl,
      ),
    ],
  );

  static List<SeasonMatch> _matches() {
    final matches = <SeasonMatch>[];
    var advancing = <SeasonCreator?>[];
    for (var position = 0; position < 8; position++) {
      final creatorA = entrants[position * 2];
      final creatorB = entrants[position * 2 + 1];
      final isCompleted = position == 0;
      matches.add(
        SeasonMatch(
          id: 'round-1-$position',
          round: 1,
          position: position,
          creatorA: creatorA,
          creatorB: creatorB,
          winner: isCompleted ? creatorA : null,
          status: isCompleted
              ? 'completed'
              : position == 2
              ? 'ready'
              : 'scheduled',
          duelId: position == 2 ? '00000000-0000-4000-8000-000000000001' : null,
          scheduledAt: position == 2 ? 'Samedi 20 h' : null,
        ),
      );
      advancing.add(isCompleted ? creatorA : null);
    }

    for (var round = 2; round <= 4; round++) {
      final roundAdvancing = <SeasonCreator?>[];
      final matchCount = entrants.length ~/ (1 << round);
      for (var position = 0; position < matchCount; position++) {
        SeasonCreator creatorOrPlaceholder(SeasonCreator? creator) =>
            creator ??
            const SeasonCreator(
              id: '',
              name: 'À venir',
              points: 0,
              talent: null,
            );
        matches.add(
          SeasonMatch(
            id: 'round-$round-$position',
            round: round,
            position: position,
            creatorA: creatorOrPlaceholder(advancing[position * 2]),
            creatorB: creatorOrPlaceholder(advancing[position * 2 + 1]),
            status: 'scheduled',
          ),
        );
        roundAdvancing.add(null);
      }
      advancing = roundAdvancing;
    }
    return matches;
  }

  @override
  Future<List<SeasonCreatorStanding>> fetchCreatorRanking(
    String seasonId,
    String period,
  ) async => const [
    SeasonCreatorStanding(
      rank: 1,
      creator: zenith,
      wins: 3,
      votesReceived: 1200000,
      winStreak: 3,
    ),
    SeasonCreatorStanding(
      rank: 2,
      creator: dako,
      wins: 2,
      votesReceived: 990000,
      winStreak: 1,
    ),
    SeasonCreatorStanding(
      rank: 3,
      creator: lina,
      wins: 1,
      votesReceived: 876000,
      winStreak: 1,
    ),
    SeasonCreatorStanding(
      rank: 4,
      creator: sora,
      wins: 1,
      votesReceived: 742000,
      winStreak: 0,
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
        avatarUrl: _mayaUrl,
      ),
      SeasonVoterStanding(
        rank: 2,
        name: 'Tunde',
        flair: 201,
        isCurrentUser: false,
        avatarUrl: _soraUrl,
      ),
      SeasonVoterStanding(
        rank: 3,
        name: 'AfiFan',
        flair: 189,
        isCurrentUser: false,
        avatarUrl: _dakoUrl,
      ),
    ],
  );

  @override
  Future<SeasonCreditsPageData> fetchCredits(
    String seasonId, {
    String? cursor,
  }) async => const SeasonCreditsPageData(
    roll: SeasonCreditsRoll(
      seasonName: 'Les Voix de Cotonou',
      voteCount: 48213,
      championName: 'Nova',
      creatorNames: ['Zenith', 'Nova', 'Afi', 'Kenza', 'DakoStyle', 'Lina'],
      juryNames: [],
      peopleJuryNames: [
        'Sènami',
        'Yao',
        'Mireille',
        'Boris',
        'Aïcha',
        'Koffi',
        'Dossi',
      ],
      loudestTribe: 'Tribu Nova',
      decisiveVoiceNames: [],
    ),
    entries: [
      SeasonCreditEntry(name: 'MayaStyle', isCurrentUser: true),
      SeasonCreditEntry(name: 'Tunde', isCurrentUser: false),
      SeasonCreditEntry(name: 'AfiFan', isCurrentUser: false),
      SeasonCreditEntry(name: 'Lola', isCurrentUser: false),
      SeasonCreditEntry(name: 'Nana', isCurrentUser: false),
      SeasonCreditEntry(name: 'Kévin', isCurrentUser: false),
      SeasonCreditEntry(name: 'Sèna', isCurrentUser: false),
      SeasonCreditEntry(name: 'Mariam', isCurrentUser: false),
      SeasonCreditEntry(name: 'Jojo', isCurrentUser: false),
      SeasonCreditEntry(name: 'Didi', isCurrentUser: false),
      SeasonCreditEntry(name: 'Fafa', isCurrentUser: false),
      SeasonCreditEntry(name: 'Anani', isCurrentUser: false),
    ],
    shareUrl: 'https://arene.example.bj/generique/saison',
  );

  @override
  Future<PeopleJuryPanel> fetchPeopleJury(
    String battleId,
  ) async => const PeopleJuryPanel(
    status: 'revealed',
    candidateHash: 'candidats',
    seedCommitment: 'scellement',
    verificationSeed: 'graine',
    contestants: [
      PeopleJuryContestant(
        side: 'A',
        name: 'Zenith',
        campName: 'Les Lions',
        campColorId: 'lagoon',
        avatarUrl: _zenithUrl,
      ),
      PeopleJuryContestant(
        side: 'B',
        name: 'Nova',
        campName: 'Les Étoiles',
        campColorId: 'rose',
        avatarUrl: _mayaUrl,
      ),
    ],
    members: [
      PeopleJuryMember(name: 'Aïcha', avatarUrl: _mayaUrl, choiceSide: 'A'),
      PeopleJuryMember(name: 'Yao', avatarUrl: _zenithUrl, choiceSide: 'B'),
      PeopleJuryMember(name: 'Mireille', avatarUrl: _dakoUrl, choiceSide: 'A'),
      PeopleJuryMember(name: 'Boris', avatarUrl: _linaUrl, choiceSide: 'A'),
      PeopleJuryMember(name: 'Sènami', avatarUrl: _soraUrl, choiceSide: 'B'),
      PeopleJuryMember(name: 'Koffi', avatarUrl: _mayaUrl, choiceSide: 'A'),
      PeopleJuryMember(name: 'Dossi', avatarUrl: _zenithUrl, choiceSide: 'B'),
    ],
  );
}

class _GoldenProfileRepository extends FakeProfileRepository {
  @override
  Future<UserProfile> fetchMyProfile() async {
    final original = await super.fetchMyProfile();
    return UserProfile(
      id: original.id,
      name: original.name,
      initial: original.initial,
      title: original.title,
      earnedTitles: original.earnedTitles,
      followers: original.followers,
      following: original.following,
      flair: original.flair,
      decidingVotes: original.decidingVotes,
      streakDays: original.streakDays,
      trophies: original.trophies,
      badges: original.badges,
      votes: original.votes,
      verified: original.verified,
      tribeName: original.tribeName,
      tribeSupporters: original.tribeSupporters,
      tribeMemberCount: original.tribeMemberCount,
      isTribeMember: original.isTribeMember,
      campName: original.campName,
      campColorId: original.campColorId,
      avatarUrl: _mayaUrl,
      coverUrl: original.coverUrl,
      isServerData: original.isServerData,
      juryInvitations: original.juryInvitations,
    );
  }
}
