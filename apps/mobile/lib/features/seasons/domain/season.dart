enum SeasonTalent { dance, music, comedy, fashion, cooking }

extension SeasonTalentLabel on SeasonTalent {
  String get label => switch (this) {
    SeasonTalent.dance => 'Danse',
    SeasonTalent.music => 'Musique',
    SeasonTalent.comedy => 'Humour',
    SeasonTalent.fashion => 'Mode',
    SeasonTalent.cooking => 'Cuisine',
  };
}

class SeasonCreator {
  const SeasonCreator({
    this.id = '',
    required this.name,
    required this.points,
    this.talent,
    this.avatarUrl,
    this.isChampion = false,
  });

  final String id;
  final String name;
  final int points;
  final SeasonTalent? talent;
  final String? avatarUrl;
  final bool isChampion;
}

class SeasonMatch {
  const SeasonMatch({
    this.id = '',
    this.round = 1,
    this.position = 0,
    required this.creatorA,
    required this.creatorB,
    this.winner,
    this.status = 'scheduled',
    this.duelId,
    this.battleId,
    this.isLive = false,
    this.scheduledAt,
  });

  final String id;
  final int round;
  final int position;
  final SeasonCreator creatorA;
  final SeasonCreator creatorB;
  final SeasonCreator? winner;
  final String status;
  final String? duelId;
  final String? battleId;
  final bool isLive;
  final String? scheduledAt;
}

class SeasonSnapshot {
  const SeasonSnapshot({
    required this.id,
    required this.name,
    required this.status,
    required this.currentWeek,
    required this.totalWeeks,
    required this.startsAt,
    required this.endsAt,
    required this.matches,
    required this.tribes,
  });

  final String id;
  final String name;
  final String status;
  final int currentWeek;
  final int totalWeeks;
  final DateTime startsAt;
  final DateTime endsAt;
  final List<SeasonMatch> matches;
  final List<SeasonTribe> tribes;
}

class SeasonRankingEntry {
  const SeasonRankingEntry({
    required this.rank,
    required this.name,
    required this.points,
    required this.talent,
    this.isChampion = false,
  });

  final int rank;
  final String name;
  final int points;
  final SeasonTalent talent;
  final bool isChampion;
}

class SeasonCreatorStanding {
  const SeasonCreatorStanding({
    required this.rank,
    required this.creator,
    required this.wins,
    required this.votesReceived,
    required this.winStreak,
  });

  final int rank;
  final SeasonCreator creator;
  final int wins;
  final int votesReceived;
  final int winStreak;
}

class SeasonVoterStanding {
  const SeasonVoterStanding({
    required this.rank,
    required this.name,
    required this.flair,
    required this.isCurrentUser,
    this.avatarUrl,
  });

  final int rank;
  final String name;
  final int flair;
  final bool isCurrentUser;
  final String? avatarUrl;
}

class SeasonTribe {
  const SeasonTribe({
    required this.tribeName,
    required this.creatorName,
    required this.activeSupporters,
    required this.energy,
    this.avatarUrl,
  });

  final String tribeName;
  final String creatorName;
  final int activeSupporters;
  final int energy;
  final String? avatarUrl;
}

List<SeasonMatch> advanceSeasonRound(List<SeasonMatch> matches) {
  if (matches.isEmpty || matches.any((match) => match.winner == null)) {
    return const [];
  }
  final winners = matches.map((match) => match.winner!).toList();
  return [
    for (var index = 0; index + 1 < winners.length; index += 2)
      SeasonMatch(creatorA: winners[index], creatorB: winners[index + 1]),
  ];
}

List<SeasonTribe> sortSeasonTribes(List<SeasonTribe> tribes) =>
    List<SeasonTribe>.unmodifiable(
      [...tribes]..sort((a, b) {
        final byParticipation = b.activeSupporters.compareTo(
          a.activeSupporters,
        );
        return byParticipation != 0
            ? byParticipation
            : b.energy.compareTo(a.energy);
      }),
    );
