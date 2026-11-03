import 'package:dio/dio.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../domain/official_verdict.dart';
import '../domain/verdict.dart';
import 'verdict_repository.dart';

class ApiVerdictRepository implements VerdictRepository {
  ApiVerdictRepository(this._clientFuture);

  static const _dayVerdictsUnavailable =
      'Le serveur ne fournit pas encore la liste des verdicts du jour.';

  final Future<AreneNetworkClient> _clientFuture;

  @override
  Future<List<Verdict>> fetchDayVerdicts() async {
    throw const VerdictRepositoryException(_dayVerdictsUnavailable);
  }

  @override
  Future<OfficialVerdict> fetchDuelVerdict(String duelId) async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Map<String, dynamic>>(
        '/verdicts/source/duel/${Uri.encodeComponent(duelId)}',
      );
      return _parseVerdict(
        _requiredMap(response.data, 'La réponse du verdict'),
        duelId,
      );
    } on DioException catch (error) {
      throw VerdictRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw VerdictRepositoryException(error.message);
    } on FormatException catch (error) {
      throw VerdictRepositoryException(error.message);
    }
  }

  @override
  Future<int> fetchCurrentFlair() async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Map<String, dynamic>>(
        '/glory/profile',
      );
      final data = _requiredMap(response.data, 'Le profil de flair');
      return _integer(data['flair'], 'Le score de flair');
    } on DioException catch (error) {
      throw VerdictRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw VerdictRepositoryException(error.message);
    } on FormatException catch (error) {
      throw VerdictRepositoryException(error.message);
    }
  }

  static OfficialVerdict _parseVerdict(
    Map<String, Object?> data,
    String duelId,
  ) {
    if (data['sourceType'] != 'duel' || data['sourceId'] != duelId) {
      throw const FormatException(
        'Le verdict reçu ne correspond pas au duel demandé.',
      );
    }
    final revealAt = _dateTime(data['revealAt'], 'L’heure du verdict');
    switch (data['status']) {
      case 'sealed':
        final sealed = _requiredMap(data['sealed'], 'Le paquet scellé');
        _requiredString(sealed['nonce'], 'Le nonce scellé');
        _requiredString(sealed['ciphertext'], 'Le contenu scellé');
        _requiredString(sealed['authTag'], 'La signature scellée');
        return OfficialVerdict(
          status: OfficialVerdictStatus.sealed,
          sourceId: duelId,
          revealAt: revealAt,
        );
      case 'revealed':
        final result = _requiredMap(data['result'], 'Le résultat révélé');
        if (result['sourceType'] != 'duel' || result['sourceId'] != duelId) {
          throw const FormatException(
            'Le résultat reçu ne correspond pas au duel demandé.',
          );
        }
        final candidateAId = _requiredString(
          result['candidateAId'],
          'L’identifiant du camp A',
        );
        final candidateBId = _requiredString(
          result['candidateBId'],
          'L’identifiant du camp B',
        );
        if (candidateAId == candidateBId) {
          throw const FormatException(
            'Les identifiants des candidats du verdict sont identiques.',
          );
        }
        final winnerId = result['winnerId'];
        if (winnerId != null &&
            winnerId != candidateAId &&
            winnerId != candidateBId) {
          throw const FormatException(
            'Le vainqueur reçu ne correspond à aucun candidat.',
          );
        }
        return OfficialVerdict(
          status: OfficialVerdictStatus.revealed,
          sourceId: duelId,
          revealAt: revealAt,
          revealedAt: _dateTime(data['revealedAt'], 'La date de révélation'),
          candidateAId: candidateAId,
          candidateBId: candidateBId,
          winnerId: winnerId as String?,
          votesA: _integer(result['votesA'], 'Les voix du camp A'),
          votesB: _integer(result['votesB'], 'Les voix du camp B'),
        );
      default:
        throw const FormatException('Le statut du verdict est invalide.');
    }
  }

  static Map<String, Object?> _requiredMap(Object? value, String label) {
    if (value is! Map) throw FormatException('$label est invalide.');
    return value.map<String, Object?>((key, value) {
      if (key is! String) throw FormatException('$label est invalide.');
      return MapEntry(key, value);
    });
  }

  static String _requiredString(Object? value, String label) {
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('$label est invalide.');
    }
    return value;
  }

  static int _integer(Object? value, String label) {
    if (value is int && value >= 0) return value;
    throw FormatException('$label est invalide.');
  }

  static DateTime _dateTime(Object? value, String label) {
    final date = value is String ? DateTime.tryParse(value) : null;
    if (date == null) throw FormatException('$label est invalide.');
    return date.toLocal();
  }
}
