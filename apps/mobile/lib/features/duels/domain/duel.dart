enum DuelCamp { a, b }

enum DuelEmblem { creator, champion }

enum DuelMediaType { image, video }

class DuelTrend {
  const DuelTrend({
    required this.campAPercentage,
    required this.campBPercentage,
  });

  final int campAPercentage;
  final int campBPercentage;
}

class DuelCandidate {
  const DuelCandidate({
    required this.id,
    required this.name,
    required this.camp,
    this.campName,
    this.campColorId,
    this.emblem = DuelEmblem.creator,
    required this.initial,
    this.mediaType,
    this.imageUrl,
    this.posterUrl,
    this.videoUrl,
    this.profilePictureUrl,
  });

  final String id;
  final String name;
  final DuelCamp camp;
  final String? campName;
  final String? campColorId;
  final DuelEmblem emblem;
  final String initial;
  final DuelMediaType? mediaType;
  final String? imageUrl;
  final String? posterUrl;
  final String? videoUrl;
  final String? profilePictureUrl;
}

class DuelLaunchedBy {
  const DuelLaunchedBy({required this.name, required this.isArene});

  final String name;
  final bool isArene;
}

class Duel {
  const Duel({
    required this.id,
    required this.question,
    required this.category,
    required this.campA,
    required this.campB,
    required this.voterCount,
    this.verdictTime = '21 h',
    this.votingClosesAt,
    this.launchedBy,
    this.selectedCandidateId,
    this.pronosticCandidateId,
    this.predictionAvailable = true,
    this.trend,
  });

  final String id;
  final String question;
  final String category;
  final DuelCandidate campA;
  final DuelCandidate campB;
  final int voterCount;
  final String verdictTime;
  final DateTime? votingClosesAt;
  final DuelLaunchedBy? launchedBy;
  final String? selectedCandidateId;
  final String? pronosticCandidateId;
  final bool predictionAvailable;
  final DuelTrend? trend;

  List<DuelCandidate> get candidates => [campA, campB];

  DuelCandidate? candidate(String id) =>
      candidates.where((candidate) => candidate.id == id).firstOrNull;
}
