import '../../duels/duels.dart';

enum OfficialVerdictStatus { sealed, revealed }

class VerdictEarnedBadge {
  const VerdictEarnedBadge({
    required this.code,
    required this.family,
    required this.name,
  });

  final String code;
  final String family;
  final String name;
}

class OfficialVerdict {
  const OfficialVerdict({
    required this.status,
    required this.sourceId,
    required this.revealAt,
    this.revealedAt,
    this.duel,
    this.sealedNonce,
    this.sealedCiphertext,
    this.sealedAuthTag,
    this.key,
    this.candidateAId,
    this.candidateBId,
    this.winnerId,
    this.votesA,
    this.votesB,
    this.myVoteCandidateId,
    this.isDecisiveVoter,
    this.predictionCorrect,
    this.flairEarned,
    this.badgesEarned = const [],
  });

  final OfficialVerdictStatus status;
  final String sourceId;
  final DateTime revealAt;
  final DateTime? revealedAt;
  final Duel? duel;
  final String? sealedNonce;
  final String? sealedCiphertext;
  final String? sealedAuthTag;
  final String? key;
  final String? candidateAId;
  final String? candidateBId;
  final String? winnerId;
  final int? votesA;
  final int? votesB;
  final String? myVoteCandidateId;
  final bool? isDecisiveVoter;
  final bool? predictionCorrect;
  final int? flairEarned;
  final List<VerdictEarnedBadge> badgesEarned;

  OfficialVerdict withDuel(Duel duel) => OfficialVerdict(
    status: status,
    sourceId: sourceId,
    revealAt: revealAt,
    revealedAt: revealedAt,
    duel: duel,
    sealedNonce: sealedNonce,
    sealedCiphertext: sealedCiphertext,
    sealedAuthTag: sealedAuthTag,
    key: key,
    candidateAId: candidateAId,
    candidateBId: candidateBId,
    winnerId: winnerId,
    votesA: votesA,
    votesB: votesB,
    myVoteCandidateId: myVoteCandidateId,
    isDecisiveVoter: isDecisiveVoter,
    predictionCorrect: predictionCorrect,
    flairEarned: flairEarned,
    badgesEarned: badgesEarned,
  );
}
