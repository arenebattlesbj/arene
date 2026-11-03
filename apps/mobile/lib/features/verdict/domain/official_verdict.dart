enum OfficialVerdictStatus { sealed, revealed }

class OfficialVerdict {
  const OfficialVerdict({
    required this.status,
    required this.sourceId,
    required this.revealAt,
    this.revealedAt,
    this.candidateAId,
    this.candidateBId,
    this.winnerId,
    this.votesA,
    this.votesB,
  });

  final OfficialVerdictStatus status;
  final String sourceId;
  final DateTime revealAt;
  final DateTime? revealedAt;
  final String? candidateAId;
  final String? candidateBId;
  final String? winnerId;
  final int? votesA;
  final int? votesB;
}
