import '../../duels/duels.dart';
import 'official_verdict.dart';

enum VerdictDayStatus { pending, sealed, revealed }

class VerdictDaySummary {
  const VerdictDaySummary({
    required this.correctPredictions,
    required this.totalPredictions,
    required this.flairEarned,
    required this.text,
  });

  final int correctPredictions;
  final int totalPredictions;
  final int flairEarned;
  final String text;
}

class VerdictDayDuel {
  const VerdictDayDuel({
    required this.duel,
    required this.votingClosesAt,
    required this.verdictAt,
    required this.status,
    this.winnerId,
    this.myVoteCandidateId,
  });

  final Duel duel;
  final DateTime votingClosesAt;
  final DateTime verdictAt;
  final VerdictDayStatus status;
  final String? winnerId;
  final String? myVoteCandidateId;

  DuelCandidate? get winner => duel.candidate(winnerId ?? '');
}

class VerdictDay {
  const VerdictDay({required this.items, required this.summary});

  final List<VerdictDayDuel> items;
  final VerdictDaySummary summary;
}

class Verdict {
  const Verdict({
    required this.duel,
    required this.winner,
    required this.loser,
    required this.voteMargin,
  }) : assert(voteMargin >= 0),
       assert(winner != loser);

  final Duel duel;
  final DuelCandidate winner;
  final DuelCandidate loser;
  final int voteMargin;

  DuelCamp get winnerCamp => winner.camp;
  DuelCamp get loserCamp => loser.camp;
}

Verdict? displayVerdictFromOfficial(OfficialVerdict official) {
  final candidateAId = official.candidateAId;
  final candidateBId = official.candidateBId;
  final winnerId = official.winnerId;
  final votesA = official.votesA;
  final votesB = official.votesB;
  if (official.status != OfficialVerdictStatus.revealed ||
      candidateAId == null ||
      candidateBId == null ||
      winnerId == null ||
      votesA == null ||
      votesB == null) {
    return null;
  }
  final campA = DuelCandidate(
    id: candidateAId,
    name: 'Camp A',
    camp: DuelCamp.a,
    initial: 'A',
  );
  final campB = DuelCandidate(
    id: candidateBId,
    name: 'Camp B',
    camp: DuelCamp.b,
    initial: 'B',
  );
  final winner = winnerId == candidateAId
      ? campA
      : winnerId == candidateBId
      ? campB
      : null;
  if (winner == null) return null;
  final loser = winner == campA ? campB : campA;
  return Verdict(
    duel: Duel(
      id: official.sourceId,
      question: 'Verdict officiel',
      category: 'Duel',
      campA: campA,
      campB: campB,
      voterCount: votesA + votesB,
    ),
    winner: winner,
    loser: loser,
    voteMargin: (votesA - votesB).abs(),
  );
}
