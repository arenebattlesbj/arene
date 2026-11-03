enum ChallengeCamp { afrobeats, zinli }

class ChallengeWeeklyCamp {
  const ChallengeWeeklyCamp({
    required this.weekStart,
    required this.nameA,
    required this.nameB,
    required this.membersA,
    required this.membersB,
    required this.selectedSide,
    required this.startsAt,
    required this.endsAt,
  });

  final String weekStart;
  final String nameA;
  final String nameB;
  final int membersA;
  final int membersB;
  final String? selectedSide;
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
  });

  final String id;
  final String kind;
  final String title;
  final String theme;
  final DateTime startsAt;
  final DateTime endsAt;
}

class FlashChallenge {
  const FlashChallenge({
    required this.title,
    required this.category,
    required this.endsAt,
  });

  final String title;
  final String category;
  final DateTime endsAt;

  Duration remainingAt(DateTime now) {
    final remaining = endsAt.difference(now);
    return remaining.isNegative ? Duration.zero : remaining;
  }

  String remainingLabel(DateTime now) {
    final remaining = remainingAt(now);
    if (remaining == Duration.zero) return 'Défi terminé · vote en cours';
    final minutes = remaining.inSeconds == 0
        ? 1
        : (remaining.inSeconds + 59) ~/ 60;
    return '$category · $minutes min';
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
    this.streakDays,
    this.streakHistory,
    this.freezeCount,
    this.sundayTheme,
    this.activeChallenges = const [],
    this.isServerData = false,
  });

  final FlashChallenge? flash;
  final List<DailyQuest> quests;
  final int? streakDays;
  final List<bool>? streakHistory;
  final int? freezeCount;
  final String? sundayTheme;
  final List<ActiveChallenge> activeChallenges;
  final bool isServerData;
}
