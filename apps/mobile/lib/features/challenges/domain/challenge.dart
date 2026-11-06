enum ChallengeCamp { afrobeats, zinli }

class ChallengeWeeklyCamp {
  const ChallengeWeeklyCamp({
    required this.weekStart,
    required this.nameA,
    required this.nameB,
    required this.membersA,
    required this.membersB,
    this.votesA = 0,
    this.votesB = 0,
    required this.selectedSide,
    this.winnerSide,
    required this.startsAt,
    required this.endsAt,
  });

  final String weekStart;
  final String nameA;
  final String nameB;
  final int membersA;
  final int membersB;
  final int votesA;
  final int votesB;
  final String? selectedSide;
  final String? winnerSide;
  final DateTime startsAt;
  final DateTime endsAt;
}

class ActiveChallenge {
  const ActiveChallenge({
    required this.id,
    required this.kind,
    required this.title,
    required this.theme,
    required this.startsAt,
    required this.endsAt,
    required this.submissionEndsAt,
    required this.votingStartsAt,
    required this.phase,
    this.mediaUrl,
  });

  final String id;
  final String kind;
  final String title;
  final String theme;
  final DateTime startsAt;
  final DateTime endsAt;
  final DateTime submissionEndsAt;
  final DateTime votingStartsAt;
  final String phase;
  final String? mediaUrl;
}

class FlashChallenge {
  const FlashChallenge({
    this.id,
    required this.title,
    required this.category,
    required this.endsAt,
    this.voteEndsAt,
    this.submissionEndsAt,
    this.votingStartsAt,
    this.phase = 'submission',
    this.mediaUrl,
  });

  final String? id;
  final String title;
  final String category;
  final DateTime endsAt;
  final DateTime? voteEndsAt;
  final DateTime? submissionEndsAt;
  final DateTime? votingStartsAt;
  final String phase;
  final String? mediaUrl;

  Duration remainingAt(DateTime now) {
    final remaining = endsAt.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  String remainingLabel(DateTime now) {
    if (phase == 'results') return 'Défi terminé';
    final remaining = remainingAt(now);
    if (remaining == Duration.zero) {
      return phase == 'voting' ? 'Vote ouvert' : 'Défi terminé · vote en cours';
    }
    final minutes = remaining.inSeconds == 0
        ? 1
        : (remaining.inSeconds + 59) ~/ 60;
    return '${phase == 'voting' ? 'Vote ouvert' : category} · $minutes min';
  }
}

class DailyQuest {
  const DailyQuest({
    required this.label,
    required this.completed,
    required this.total,
    required this.icon,
  }) : assert(completed >= 0),
       assert(total > 0),
       assert(completed <= total);

  final String label;
  final int completed;
  final int total;
  final String icon;

  bool get isComplete => completed == total;

  double get progress => completed / total;
}

class DailyChallenges {
  const DailyChallenges({
    this.flash,
    required this.quests,
    this.activityDay,
    this.completedQuestCount = 0,
    this.freezeAvailableAfterAllQuests = false,
    this.streakDays,
    this.streakHistory,
    this.freezeCount,
    this.sundayTheme,
    this.activeChallenges = const [],
    this.sundayChallenge,
    this.isServerData = false,
  });

  final FlashChallenge? flash;
  final List<DailyQuest> quests;
  final String? activityDay;
  final int completedQuestCount;
  final bool freezeAvailableAfterAllQuests;
  final int? streakDays;
  final List<bool>? streakHistory;
  final int? freezeCount;
  final String? sundayTheme;
  final List<ActiveChallenge> activeChallenges;
  final ActiveChallenge? sundayChallenge;
  final bool isServerData;
}

class ChallengeEntry {
  const ChallengeEntry({
    required this.id,
    required this.ownerName,
    required this.mediaUrl,
    required this.mediaType,
    required this.body,
    this.canVote = true,
  });

  final String id;
  final String ownerName;
  final String mediaUrl;
  final String mediaType;
  final String body;
  final bool canVote;
}

class ChallengeEntries {
  const ChallengeEntries({
    required this.items,
    required this.votedSubmissionId,
  });

  final List<ChallengeEntry> items;
  final String? votedSubmissionId;
}

class ChallengeWinner {
  const ChallengeWinner({
    required this.submissionId,
    required this.postId,
    required this.votes,
    this.entry,
  });

  final String submissionId;
  final String postId;
  final int votes;
  final ChallengeEntry? entry;
}
