import '../domain/official_verdict.dart';
import '../domain/verdict.dart';

abstract interface class VerdictRepository {
  Future<VerdictDay> fetchDayVerdicts();

  Future<OfficialVerdict> fetchDuelVerdict(String duelId);

  Stream<OfficialVerdict> watchDuelReveal(String duelId);

  Future<int> fetchCurrentFlair();
}

class VerdictRepositoryException implements Exception {
  const VerdictRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
