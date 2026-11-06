import 'package:image_picker/image_picker.dart';

import '../domain/challenge.dart';
import 'challenge_repository.dart';

class FakeChallengeRepository implements ChallengeRepository {
  FakeChallengeRepository({
    DateTime Function()? clock,
    this.flashEndsAt,
    this.challengePhase = 'submission',
    this.flashMediaUrl,
    this.sundayMediaUrl,
  }) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final DateTime? flashEndsAt;
  final String challengePhase;
  final String? flashMediaUrl;
  final String? sundayMediaUrl;
  ChallengeCamp? _joinedCamp;

  @override
  Future<DailyChallenges> fetchDailyChallenges() async {
    final now = _clock();
    final endsAt = flashEndsAt ?? now.add(const Duration(minutes: 7));
    final active = ActiveChallenge(
      id: 'flash-demo',
      kind: 'flash',
      title: 'Ta meilleure danse sur Gbê',
      theme: 'Danse',
      startsAt: now,
      endsAt: endsAt,
      submissionEndsAt: endsAt,
      votingStartsAt: endsAt,
      phase: challengePhase,
      mediaUrl: flashMediaUrl,
    );
    final sunday = ActiveChallenge(
      id: 'sunday-demo',
      kind: 'sunday_photo',
      title: 'Rendez-vous photo du dimanche',
      theme: 'Ton plus beau coucher de soleil',
      startsAt: now,
      endsAt: now.add(const Duration(hours: 9)),
      submissionEndsAt: now.add(const Duration(hours: 9)),
      votingStartsAt: now.add(const Duration(hours: 9)),
      phase: challengePhase,
      mediaUrl: sundayMediaUrl,
    );
    return DailyChallenges(
      flash: FlashChallenge(
        id: active.id,
        title: 'Ta meilleure danse sur Gbê',
        category: 'Défi flash',
        endsAt: endsAt,
        submissionEndsAt: active.submissionEndsAt,
        votingStartsAt: active.votingStartsAt,
        phase: challengePhase,
        mediaUrl: active.mediaUrl,
      ),
      quests: const [
        DailyQuest(
          label: 'Voter',
          completed: 3,
          total: 3,
          icon: 'assets/images/icones/vote.webp',
        ),
        DailyQuest(
          label: 'Pronostiquer',
          completed: 1,
          total: 2,
          icon: 'assets/images/icones/flair.webp',
        ),
        DailyQuest(
          label: 'Partager',
          completed: 0,
          total: 1,
          icon: 'assets/images/icones/defi-flash.webp',
        ),
      ],
      streakDays: 12,
      streakHistory: const [true, true, true, true, true, false, true],
      freezeCount: 2,
      freezeAvailableAfterAllQuests: true,
      sundayTheme: 'Ton plus beau coucher de soleil',
      activeChallenges: [active, sunday],
      sundayChallenge: sunday,
    );
  }

  @override
  Future<ChallengeCamp?> fetchJoinedCamp() async => _joinedCamp;

  @override
  Future<ChallengeWeeklyCamp?> fetchCurrentCamp() async {
    final now = _clock();
    return ChallengeWeeklyCamp(
      weekStart: '2026-10-26',
      nameA: 'Team Afrobeats',
      nameB: 'Team Zinli',
      membersA: 152400,
      membersB: 143700,
      selectedSide: switch (_joinedCamp) {
        ChallengeCamp.afrobeats => 'A',
        ChallengeCamp.zinli => 'B',
        null => null,
      },
      startsAt: now.subtract(const Duration(days: 1)),
      endsAt: now.add(const Duration(days: 6)),
    );
  }

  @override
  Future<void> joinCamp(ChallengeCamp camp) async {
    _joinedCamp = camp;
  }

  @override
  Future<String> createShareLink() async => Uri(
    path: '/defis',
    queryParameters: {'partage': 'demo-token'},
  ).toString();

  @override
  Future<bool> openShareLink(String token) async => true;

  @override
  Future<String> uploadMedia(
    XFile file, {
    void Function(int sent, int total)? onProgress,
  }) async {
    onProgress?.call(1, 1);
    return 'media-demo';
  }

  @override
  Future<void> submitChallenge(
    ActiveChallenge challenge, {
    required List<String> mediaIds,
    String? body,
  }) async {}

  @override
  Future<ChallengeEntries> fetchEntries(String challengeId) async =>
      const ChallengeEntries(
        items: [
          ChallengeEntry(
            id: 'entry-one',
            ownerName: 'Aïcha',
            mediaUrl: '',
            mediaType: 'video',
            body: 'Mon pas préféré !',
          ),
          ChallengeEntry(
            id: 'entry-two',
            ownerName: 'Koffi',
            mediaUrl: '',
            mediaType: 'image',
            body: 'À toi de choisir.',
          ),
        ],
        votedSubmissionId: null,
      );

  @override
  Future<bool> voteForEntry(String challengeId, String submissionId) async =>
      true;

  @override
  Future<List<ChallengeWinner>> fetchWinners(String challengeId) async =>
      const [
        ChallengeWinner(
          submissionId: 'entry-one',
          postId: 'post-one',
          votes: 42,
          entry: ChallengeEntry(
            id: 'entry-one',
            ownerName: 'Aïcha',
            mediaUrl: '',
            mediaType: 'video',
            body: 'Mon pas préféré !',
          ),
        ),
      ];
}
