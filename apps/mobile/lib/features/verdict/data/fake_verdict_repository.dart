import '../domain/official_verdict.dart';
import '../domain/verdict.dart';
import 'verdict_repository.dart';

class FakeVerdictRepository implements VerdictRepository {
  @override
  Future<VerdictDay> fetchDayVerdicts() => Future<VerdictDay>.error(
    const VerdictRepositoryException(
      'La liste des verdicts du jour est indisponible.',
    ),
  );

  @override
  Future<OfficialVerdict> fetchDuelVerdict(String duelId) =>
      Future<OfficialVerdict>.error(
        const VerdictRepositoryException(
          'Les verdicts officiels ne sont pas disponibles avec cette source.',
        ),
      );

  @override
  Stream<OfficialVerdict> watchDuelReveal(String duelId) => const Stream.empty();

  @override
  Future<int> fetchCurrentFlair() => Future<int>.error(
    const VerdictRepositoryException(
      'Le flair officiel n’est pas disponible avec cette source.',
    ),
  );
}
