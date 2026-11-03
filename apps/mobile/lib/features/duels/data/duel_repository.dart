import '../domain/duel.dart';
import '../domain/vote_state.dart';

abstract interface class DuelRepository {
  Future<List<Duel>> fetchDuels();

  Future<VoteReceipt> submitVote(String duelId, String candidateId);
}

abstract interface class DuelPredictionRepository {
  Future<void> submitPrediction(String duelId, String candidateId);
}

abstract interface class PaginatedDuelRepository implements DuelRepository {
  Future<DuelPage> fetchDuelsPage(String? cursor);
}

class DuelPage {
  const DuelPage({required this.items, required this.nextCursor});

  final List<Duel> items;
  final String? nextCursor;
}

class DuelRepositoryException implements Exception {
  const DuelRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
