import '../domain/verdict.dart';
import '../domain/official_verdict.dart';

abstract interface class VerdictRepository {
  Future<List<Verdict>> fetchDayVerdicts();

  Future<OfficialVerdict> fetchDuelVerdict(String duelId);

  Future<int> fetchCurrentFlair();
}

class VerdictRepositoryException implements Exception {
  const VerdictRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
