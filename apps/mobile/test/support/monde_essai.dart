// Monde d'essai : chaque source serveur de l'application est remplacée par des
// données fixes, pour qu'un test d'écran ne dépende ni du réseau, ni de Firebase,
// ni du stockage du téléphone. Un test remplace seulement ce qu'il éprouve :
// mondeEssai(duels: monDepot).

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:arene_api_client/arene_api_client.dart';
import 'package:arene_mobile/core/network/arene_network_client.dart';
import 'package:arene_mobile/core/network/arene_network_client_provider.dart';
import 'package:arene_mobile/core/network/notification_api_service.dart';
import 'package:arene_mobile/core/network/token_store.dart';
import 'package:arene_mobile/core/settings/gift_sounds_preference.dart';
import 'package:arene_mobile/core/settings/theme_preference.dart';
import 'package:arene_mobile/features/auth/auth_session_provider.dart';
import 'package:arene_mobile/features/challenges/data/challenge_repository.dart';
import 'package:arene_mobile/features/challenges/data/fake_challenge_repository.dart';
import 'package:arene_mobile/features/challenges/presentation/challenge_providers.dart';
import 'package:arene_mobile/features/communities/data/community_repository.dart';
import 'package:arene_mobile/features/duels/domain/duel.dart';
import 'package:arene_mobile/features/duels/data/duel_repository.dart';
import 'package:arene_mobile/features/duels/data/fake_duel_repository.dart';
import 'package:arene_mobile/features/duels/data/feed_repository.dart';
import 'package:arene_mobile/features/duels/presentation/duel_providers.dart';
import 'package:arene_mobile/features/duels/presentation/feed_controller.dart';
import 'package:arene_mobile/features/live/data/fake_live_repository.dart';
import 'package:arene_mobile/features/live/data/live_repository.dart';
import 'package:arene_mobile/features/live/data/live_announcements_repository.dart';
import 'package:arene_mobile/features/live/presentation/live_providers.dart';

import 'fake_live_video_session.dart';

import 'package:arene_mobile/features/notifications/push_notifications.dart';
import 'package:arene_mobile/features/posts/data/fake_post_repository.dart';
import 'package:arene_mobile/features/posts/data/post_repository.dart';
import 'package:arene_mobile/features/posts/presentation/post_providers.dart';
import 'package:arene_mobile/features/profile/data/fake_profile_repository.dart';
import 'package:arene_mobile/features/profile/data/profile_repository.dart';
import 'package:arene_mobile/features/profile/presentation/profile_providers.dart';
import 'package:arene_mobile/features/seasons/data/season_repository.dart';
import 'package:arene_mobile/features/seasons/domain/season.dart';
import 'package:arene_mobile/features/shop/data/fake_wallet_repository.dart';
import 'package:arene_mobile/features/shop/domain/wallet.dart';
import 'package:arene_mobile/features/shop/presentation/shop_providers.dart';
import 'package:arene_mobile/features/verdict/data/fake_verdict_repository.dart';
import 'package:arene_mobile/features/verdict/data/verdict_repository.dart';
import 'package:arene_mobile/features/verdict/domain/official_verdict.dart';
import 'package:arene_mobile/features/verdict/domain/verdict.dart';
import 'package:arene_mobile/features/verdict/presentation/verdict_providers.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:dio/dio.dart';

List<Override> mondeEssai({
  DuelRepository? duels,
  DuelPredictionRepository? predictions,
  FeedRepository? feed,
  LiveRepository? live,
  PostRepository? posts,
  ProfileRepository? profile,
  SeasonRepository? seasons,
  VerdictRepository? verdicts,
  ChallengeRepository? challenges,
  WalletRepository? wallet,
  CommunityRepository? community,
  FollowRepository? follows,
  NotificationApiService? notifications,
  TokenStore? tokens,
  PushMessagingGateway? push,
  ThemePreferenceStore? themePreference,
  DateTime Function()? clock,
  DateTime Function()? verdictClock,
}) => [
  duelClockProvider.overrideWithValue(clock ?? DateTime.now),
  duelRepositoryProvider.overrideWithValue(
    duels ?? FakeDuelRepository(delay: Duration.zero),
  ),
  duelPredictionRepositoryProvider.overrideWithValue(
    predictions ?? MemoryPredictionRepository(),
  ),
  feedRepositoryProvider.overrideWithValue(
    feed ?? FakeFeedRepository(delay: Duration.zero),
  ),
  liveRepositoryProvider.overrideWithValue(live ?? FakeLiveRepository()),
  liveVideoSessionFactoryProvider.overrideWithValue(FakeLiveVideoSession.new),
  liveAnnouncementsProvider.overrideWith(
    (ref) async => const LiveAnnouncements(live: [], upcoming: []),
  ),
  postRepositoryProvider.overrideWith((ref) => posts ?? FakePostRepository()),
  profileRepositoryProvider.overrideWithValue(
    profile ?? FakeProfileRepository(),
  ),
  seasonRepositoryProvider.overrideWithValue(
    seasons ?? _FakeSeasonRepository(),
  ),
  verdictRepositoryProvider.overrideWithValue(
    verdicts ?? FakeVerdictRepository(),
  ),
  verdictClockProvider.overrideWithValue(
    verdictClock ?? clock ?? () => DateTime.utc(2026, 11, 5, 20),
  ),
  challengeRepositoryProvider.overrideWithValue(
    challenges ?? FakeChallengeRepository(),
  ),
  walletRepositoryProvider.overrideWith(
    (ref) async => wallet ?? FakeWalletRepository(),
  ),
  communityRepositoryProvider.overrideWithValue(
    community ?? MemoryCommunityRepository(),
  ),
  followRepositoryProvider.overrideWithValue(
    follows ?? MemoryFollowRepository(),
  ),
  notificationApiServiceProvider.overrideWith(
    (ref) async => notifications ?? EmptyNotificationApiService(),
  ),
  tokenStoreProvider.overrideWithValue(tokens ?? MemoryTokenStore()),
  networkClientEssai(),
  pushMessagingGatewayProvider.overrideWithValue(push ?? SilentPushGateway()),
  pushOptInPreferenceStoreProvider.overrideWithValue(
    MemoryPushPreferenceStore(),
  ),
  giftSoundsPreferenceStoreProvider.overrideWithValue(
    MemoryGiftSoundsPreferenceStore(),
  ),
  themePreferenceStoreProvider.overrideWithValue(
    themePreference ?? MemoryThemePreferenceStore(),
  ),
];

Override networkClientEssai() =>
    areneNetworkClientProvider.overrideWith((ref) async => _testNetworkClient());

AreneNetworkClient _testNetworkClient() {
  final adapter = _SettingsTestAdapter();
  Dio dio() =>
      Dio(BaseOptions(baseUrl: 'https://api.arene.test'))
        ..httpClientAdapter = adapter;
  return AreneNetworkClient(
    baseUrl: 'https://api.arene.test',
    tokenStore: MemoryTokenStore(),
    deviceKey: 'settings-test-device',
    dio: dio(),
    refreshDio: dio(),
  );
}

class _SettingsTestAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final Object body = switch ('${options.method} ${options.path}') {
      'GET /moi/securite' => {
        'email': 'maya@example.com',
        'emailVerified': true,
        'phone': null,
        'hasPassword': false,
        'linkedProviders': ['google'],
        'twoFactorEnabled': false,
        'twoFactorRequired': false,
        'devices': [
          {
            'id': '00000000-0000-4000-8000-000000000001',
            'name': 'Tecno Spark',
            'platform': 'Android',
            'lastSeenAt': '2026-11-06T09:00:00Z',
            'current': true,
          },
        ],
        'alerts': [],
      },
      'GET /profiles/me/preferences' => {
        'privateAccount': false,
        'allowDuels': true,
        'allowComments': true,
        'showSeasonCredits': true,
        'dataSaver': false,
      },
      'GET /support/messages' => <Object?>[],
      'GET /wallet' => {'credits': 120},
      _ => <String, Object?>{},
    };
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class MemoryThemePreferenceStore implements ThemePreferenceStore {
  MemoryThemePreferenceStore({this.preference = AreneThemePreference.nuit});

  AreneThemePreference? preference;

  @override
  Future<AreneThemePreference?> readPreference() async => preference;

  @override
  Future<void> writePreference(AreneThemePreference preference) async {
    this.preference = preference;
  }
}

class MemoryPredictionRepository implements DuelPredictionRepository {
  final submissions = <String>[];

  @override
  Future<void> submitPrediction(String duelId, String candidateId) async {
    submissions.add('$duelId:$candidateId');
  }
}

class MemoryCommunityRepository implements CommunityRepository {
  String? selectedSide;

  @override
  Future<WeeklyCamp?> fetchCurrentCamp() async => _camp();

  @override
  Future<WeeklyCamp> joinCamp(String side) async {
    selectedSide = side;
    return _camp();
  }

  WeeklyCamp _camp() => WeeklyCamp(
    weekStart: '2026-10-26',
    nameA: 'Team Orange',
    nameB: 'Team Bleu',
    membersA: 120,
    membersB: 98,
    selectedSide: selectedSide,
    startsAt: DateTime.utc(2026, 10, 26),
    endsAt: DateTime.utc(2026, 11, 2),
  );
}

class MemoryFollowRepository implements FollowRepository {
  final following = <String>{};

  @override
  Future<FollowConnectionsPage> fetchConnections({
    required bool following,
    String? cursor,
  }) async => const FollowConnectionsPage(items: []);

  @override
  Future<void> setFollowing(FollowMember member, bool isFollowing) async {
    isFollowing ? following.add(member.id) : following.remove(member.id);
  }
}

class EmptyNotificationApiService implements NotificationApiService {
  @override
  Future<NotificationPageResponse> loadInbox({
    String? cursor,
    int limit = 20,
    String filter = 'all',
  }) async => NotificationPageResponse(items: const [], nextCursor: null);

  @override
  Future<int> loadUnreadCount() async => 0;

  @override
  Future<void> markRead(String id) async {}

  @override
  Future<void> markAllRead() async {}

  @override
  Future<List<NotificationPushPreference>> loadPreferences() async => const [];

  @override
  Future<void> setPreference({
    required String category,
    required bool pushEnabled,
  }) async {}
}

class MemoryTokenStore implements TokenStore {
  String? accessToken;
  String? refreshToken;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
  }
}

class _FakeSeasonRepository implements SeasonRepository {
  static const seasonId = 'c056af4d-a7a2-4c0c-8e17-c69a59af8d34';

  static const creatorA = SeasonCreator(
    id: 'zenith',
    name: 'Zenith_Officiel',
    points: 12418,
    talent: SeasonTalent.dance,
    avatarUrl: 'https://images.example.test/zenith',
  );
  static const creatorB = SeasonCreator(
    id: 'dako',
    name: 'DakoStyle',
    points: 9900,
    talent: SeasonTalent.fashion,
    avatarUrl: 'https://images.example.test/dako',
  );
  static const creatorC = SeasonCreator(
    id: 'lina',
    name: 'Lina_Style',
    points: 8760,
    talent: SeasonTalent.comedy,
    avatarUrl: 'https://images.example.test/lina',
  );
  static const creatorD = SeasonCreator(
    id: 'sora',
    name: 'Sora',
    points: 7420,
    talent: SeasonTalent.cooking,
    avatarUrl: 'https://images.example.test/sora',
  );
  static const creators = [creatorA, creatorB, creatorC, creatorD];

  static const matches = [
    SeasonMatch(
      id: 'quarter-1',
      round: 1,
      position: 0,
      creatorA: creatorA,
      creatorB: creatorB,
      winner: creatorA,
      status: 'completed',
    ),
    SeasonMatch(
      id: 'quarter-2',
      round: 1,
      position: 1,
      creatorA: creatorC,
      creatorB: creatorD,
      status: 'ready',
      duelId: '00000000-0000-4000-8000-000000000001',
    ),
    SeasonMatch(
      id: 'semi-1',
      round: 2,
      position: 0,
      creatorA: creatorA,
      creatorB: creatorC,
      status: 'scheduled',
    ),
    SeasonMatch(
      id: 'final',
      round: 3,
      position: 0,
      creatorA: creatorA,
      creatorB: creatorB,
      status: 'scheduled',
    ),
  ];

  @override
  Future<SeasonSnapshot?> fetchCurrent() async => SeasonSnapshot(
    id: seasonId,
    name: 'Saison 1 · Les Voix de Cotonou',
    status: 'active',
    currentWeek: 2,
    totalWeeks: 3,
    startsAt: DateTime.utc(2026, 11, 1),
    endsAt: DateTime.utc(2026, 12, 1),
    matches: matches,
    tribes: const [
      SeasonTribe(
        tribeName: 'Les Amazones',
        creatorName: 'Zenith',
        activeSupporters: 12,
        energy: 82,
      ),
      SeasonTribe(
        tribeName: 'Les Guerriers',
        creatorName: 'DakoStyle',
        activeSupporters: 9,
        energy: 61,
      ),
      SeasonTribe(
        tribeName: 'Les Étoiles',
        creatorName: 'Lina',
        activeSupporters: 7,
        energy: 43,
      ),
    ],
  );

  @override
  Future<List<SeasonCreatorStanding>> fetchCreatorRanking(
    String seasonId,
    String period,
  ) async => [
    for (var index = 0; index < creators.length; index++)
      SeasonCreatorStanding(
        rank: index + 1,
        creator: creators[index],
        wins: creators.length - index,
        votesReceived: creators[index].points,
        winStreak: index == 0 ? 3 : 1,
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
      SeasonVoterStanding(
        rank: 2,
        name: 'Tunde',
        flair: 201,
        isCurrentUser: false,
      ),
    ],
  );

  @override
  Future<SeasonCreditsPageData> fetchCredits(
    String seasonId, {
    String? cursor,
  }) async => SeasonCreditsPageData(
    roll: const SeasonCreditsRoll(
      seasonName: 'Les Voix de Cotonou',
      voteCount: 48213,
      championName: 'Nova',
      creatorNames: ['Orion', 'Nova', 'Afi', 'Kenza'],
      juryNames: ['Mina', 'Sena'],
      peopleJuryNames: ['MayaStyle', 'Tunde'],
      loudestTribe: 'Tribu Nova',
      decisiveVoiceNames: ['Aïcha'],
    ),
    entries: [
      for (final name in const ['MayaStyle', 'Tunde', 'AfiFan'])
        SeasonCreditEntry(name: name, isCurrentUser: name == 'MayaStyle'),
    ],
    shareUrl: 'https://arene.example.bj/generique/$seasonId',
  );

  @override
  Future<PeopleJuryPanel> fetchPeopleJury(String battleId) async =>
      const PeopleJuryPanel(
        status: 'revealed',
        candidateHash: 'candidates',
        seedCommitment: 'commitment',
        verificationSeed: 'seed',
        contestants: [
          PeopleJuryContestant(
            side: 'A',
            name: 'Orion',
            campName: 'Les Aigles',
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

/// Notifications refusées : aucun test d'écran ne touche Firebase.
class SilentPushGateway implements PushMessagingGateway {
  @override
  Future<bool> hasPermission() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<String?> register() async => null;

  @override
  Stream<String> get onRegistered => const Stream.empty();

  @override
  Stream<PushNotificationMessage> get onMessageOpened => const Stream.empty();

  @override
  Stream<PushNotificationMessage> get onForegroundMessage =>
      const Stream.empty();

  @override
  Future<PushNotificationMessage?> get initialMessage async => null;
}

class MemoryPushPreferenceStore implements PushOptInPreferenceStore {
  final _values = <String, bool>{};

  @override
  Future<bool?> readEnabled(String userId) async => _values[userId];

  @override
  Future<void> writeEnabled(String userId, bool enabled) async =>
      _values[userId] = enabled;
}

class MemoryGiftSoundsPreferenceStore implements GiftSoundsPreferenceStore {
  bool? enabled = true;

  @override
  Future<bool?> readEnabled() async => enabled;

  @override
  Future<void> writeEnabled(bool value) async => enabled = value;
}

/// Verdict officiel révélé du duel « dance » : Nova (camp B) gagne de 214 voix.
class VerdictsEssai implements VerdictRepository {
  VerdictsEssai({
    this.flair = 120,
    this.dayRevealed = true,
    this.isDecisiveVoter = true,
    this.predictionCorrect,
    this.flairEarned = 0,
    this.badgesEarned = const [],
    this.serverRevealed = true,
    this.realtimeIsDecisiveVoter,
  });

  final int flair;
  final bool dayRevealed;
  final bool isDecisiveVoter;
  final bool? predictionCorrect;
  final int flairEarned;
  final List<VerdictEarnedBadge> badgesEarned;
  final bool? realtimeIsDecisiveVoter;
  bool serverRevealed;
  final revealEvents = StreamController<OfficialVerdict>.broadcast();

  @override
  Future<VerdictDay> fetchDayVerdicts() async {
    final duels = FakeDuelRepository.sampleDuels.take(4).toList();
    return VerdictDay(
      items: [
        for (final (index, duel) in duels.indexed)
          VerdictDayDuel(
            duel: duel,
            votingClosesAt: DateTime.utc(2026, 11, 5, 19, 55),
            verdictAt: DateTime.utc(2026, 11, 5, 20),
            status: dayRevealed
                ? VerdictDayStatus.revealed
                : VerdictDayStatus.pending,
            winnerId: dayRevealed
                ? (index == 0 ? duel.campB.id : duel.campA.id)
                : null,
            myVoteCandidateId: index == 0 ? duel.campB.id : null,
          ),
      ],
      summary: const VerdictDaySummary(
        correctPredictions: 2,
        totalPredictions: 3,
        flairEarned: 40,
        text: 'Tu avais vu juste 2 fois sur 3 · +40 flair',
      ),
    );
  }

  @override
  Future<OfficialVerdict> fetchDuelVerdict(String duelId) async {
    final duel = _ceremonyDuel(duelId);
    if (!serverRevealed) {
      return OfficialVerdict(
        status: OfficialVerdictStatus.sealed,
        sourceId: duelId,
        revealAt: DateTime.utc(2026, 11, 5, 21),
        duel: duel,
        sealedNonce: 'nonce',
        sealedCiphertext: 'ciphertext',
        sealedAuthTag: 'tag',
      );
    }
    return OfficialVerdict(
      status: OfficialVerdictStatus.revealed,
      sourceId: duelId,
      revealAt: DateTime.utc(2026, 11, 5, 21),
      revealedAt: DateTime.utc(2026, 11, 5, 21),
      duel: duel,
      candidateAId: duel.campA.id,
      candidateBId: duel.campB.id,
      winnerId: duel.campB.id,
      votesA: 6102,
      votesB: 6316,
      myVoteCandidateId: duel.campB.id,
      isDecisiveVoter: isDecisiveVoter,
      predictionCorrect: predictionCorrect,
      flairEarned: flairEarned,
      badgesEarned: badgesEarned,
    );
  }

  @override
  Stream<OfficialVerdict> watchDuelReveal(String duelId) =>
      revealEvents.stream.where((verdict) => verdict.sourceId == duelId);

  void revealForCeremony(String duelId) {
    serverRevealed = true;
    revealEvents.add(_revealedCeremonyVerdict(duelId));
  }

  @override
  Future<int> fetchCurrentFlair() async => flair;

  OfficialVerdict _revealedCeremonyVerdict(String duelId) {
    final duel = _ceremonyDuel(duelId);
    return OfficialVerdict(
      status: OfficialVerdictStatus.revealed,
      sourceId: duelId,
      revealAt: DateTime.utc(2026, 11, 5, 21),
      revealedAt: DateTime.utc(2026, 11, 5, 21),
      candidateAId: duel.campA.id,
      candidateBId: duel.campB.id,
      winnerId: duel.campB.id,
      votesA: 6102,
      votesB: 6316,
      myVoteCandidateId: duel.campB.id,
      isDecisiveVoter: realtimeIsDecisiveVoter,
      predictionCorrect: predictionCorrect,
      flairEarned: flairEarned,
      badgesEarned: badgesEarned,
    );
  }

  Duel _ceremonyDuel(String duelId) => Duel(
    id: duelId,
    question: 'Quel talent fera vibrer l’arène ?',
    category: 'Danse',
    campA: const DuelCandidate(
      id: 'zenith',
      name: 'Zenith',
      camp: DuelCamp.a,
      campName: 'Les Lions',
      campColorId: 'electric_blue',
      initial: 'Z',
      mediaType: DuelMediaType.image,
      imageUrl: 'https://images.example.test/publier-photo',
      profilePictureUrl:
          'https://images.example.test/commentaires-avatar-koffi',
    ),
    campB: const DuelCandidate(
      id: 'nova',
      name: 'Nova',
      camp: DuelCamp.b,
      campName: 'Les Étoiles',
      campColorId: 'lagoon',
      initial: 'N',
      mediaType: DuelMediaType.image,
      imageUrl: 'https://images.example.test/commentaires-media',
      profilePictureUrl:
          'https://images.example.test/commentaires-avatar-aicha',
    ),
    voterCount: 12418,
  );
}
