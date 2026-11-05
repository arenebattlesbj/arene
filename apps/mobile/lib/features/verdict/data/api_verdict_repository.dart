import 'package:dio/dio.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../../duels/duels.dart';
import '../domain/official_verdict.dart';
import '../domain/verdict.dart';
import 'verdict_repository.dart';

class ApiVerdictRepository implements VerdictRepository {
  ApiVerdictRepository(this._clientFuture);

  final Future<AreneNetworkClient> _clientFuture;

  @override
  Future<VerdictDay> fetchDayVerdicts() async {
    try {
      final client = await _clientFuture;
      final items = <VerdictDayDuel>[];
      String? cursor;
      VerdictDaySummary? summary;
      final seenCursors = <String>{};
      do {
        final queryParameters = <String, Object>{'limit': 50};
        if (cursor != null) queryParameters['cursor'] = cursor;
        final response = await client.dio.get<Map<String, dynamic>>(
          '/verdicts/today',
          queryParameters: queryParameters,
        );
        final data = _requiredMap(
          response.data,
          'La liste des verdicts du jour',
        );
        final rawItems = data['items'];
        if (rawItems is! List) {
          throw const FormatException(
            'La liste des verdicts du jour est invalide.',
          );
        }
        items.addAll(
          rawItems.map(
            (item) => _parseDayDuel(_requiredMap(item, 'Un duel du jour')),
          ),
        );
        summary ??= _parseSummary(
          _requiredMap(data['summary'], 'Le résumé des pronostics'),
        );
        final nextCursor = data['nextCursor'];
        if (nextCursor != null && nextCursor is! String) {
          throw const FormatException(
            'Le curseur des verdicts du jour est invalide.',
          );
        }
        cursor = nextCursor as String?;
        if (cursor != null && !seenCursors.add(cursor)) {
          throw const FormatException(
            'La pagination des verdicts du jour est bloquée.',
          );
        }
      } while (cursor != null);

      return VerdictDay(items: items, summary: summary);
    } on DioException catch (error) {
      throw VerdictRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw VerdictRepositoryException(error.message);
    } on FormatException catch (error) {
      throw VerdictRepositoryException(error.message);
    }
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

  static VerdictDayDuel _parseDayDuel(Map<String, Object?> data) {
    final sourceId = _requiredString(data['sourceId'], 'L’identifiant du duel');
    if (data['sourceType'] != 'duel') {
      throw const FormatException('Le type du verdict du jour est invalide.');
    }
    final duelData = _requiredMap(data['duel'], 'Le duel du jour');
    if (duelData['id'] != sourceId) {
      throw const FormatException(
        'Le verdict reçu ne correspond pas au duel du jour.',
      );
    }
    final candidates = duelData['candidates'];
    if (candidates is! List || candidates.length != 2) {
      throw const FormatException(
        'Les candidats du duel du jour sont invalides.',
      );
    }
    final candidateA = _parseCandidate(
      _requiredMap(candidates[0], 'Le premier candidat'),
      DuelCamp.a,
    );
    final candidateB = _parseCandidate(
      _requiredMap(candidates[1], 'Le second candidat'),
      DuelCamp.b,
    );
    final status = switch (data['status']) {
      'pending' => VerdictDayStatus.pending,
      'sealed' => VerdictDayStatus.sealed,
      'revealed' => VerdictDayStatus.revealed,
      _ => throw const FormatException(
        'Le statut du verdict du jour est invalide.',
      ),
    };
    final result = data['result'] == null
        ? null
        : _requiredMap(data['result'], 'Le résultat du duel');
    final winnerId = result?['winnerId'];
    if (winnerId != null &&
        winnerId != candidateA.id &&
        winnerId != candidateB.id) {
      throw const FormatException(
        'Le vainqueur ne correspond pas au duel du jour.',
      );
    }
    final myVoteCandidateId = data['myVoteCandidateId'];
    if (myVoteCandidateId != null &&
        myVoteCandidateId != candidateA.id &&
        myVoteCandidateId != candidateB.id) {
      throw const FormatException(
        'Le vote personnel ne correspond pas au duel du jour.',
      );
    }
    return VerdictDayDuel(
      duel: Duel(
        id: sourceId,
        question: _requiredString(duelData['question'], 'La question du duel'),
        category: _requiredString(duelData['category'], 'La catégorie du duel'),
        campA: candidateA,
        campB: candidateB,
        voterCount: 0,
      ),
      votingClosesAt: _dateTime(
        duelData['votingClosesAt'],
        'La fermeture du vote',
      ),
      verdictAt: _dateTime(duelData['verdictAt'], 'L’heure du verdict'),
      status: status,
      winnerId: winnerId as String?,
      myVoteCandidateId: myVoteCandidateId as String?,
    );
  }

  static DuelCandidate _parseCandidate(
    Map<String, Object?> data,
    DuelCamp camp,
  ) {
    if (data['camp'] != (camp == DuelCamp.a ? 'A' : 'B')) {
      throw const FormatException('Le camp du candidat est invalide.');
    }
    final name = _requiredString(data['name'], 'Le nom du candidat');
    final campName = _requiredString(data['campName'], 'Le nom du camp');
    final campColorId = _requiredString(
      data['campColorId'],
      'La couleur du camp',
    );
    final profilePictureUrl = data['profilePictureUrl'];
    if (profilePictureUrl != null &&
        (profilePictureUrl is! String || profilePictureUrl.trim().isEmpty)) {
      throw const FormatException('La photo du candidat est invalide.');
    }
    return DuelCandidate(
      id: _requiredString(data['id'], 'L’identifiant du candidat'),
      name: name,
      camp: camp,
      campName: campName,
      campColorId: campColorId,
      initial: String.fromCharCode(name.runes.first).toUpperCase(),
      profilePictureUrl: profilePictureUrl as String?,
    );
  }

  static VerdictDaySummary _parseSummary(Map<String, Object?> data) =>
      VerdictDaySummary(
        correctPredictions: _integer(
          data['correctPredictions'],
          'Les pronostics justes',
        ),
        totalPredictions: _integer(
          data['totalPredictions'],
          'Le nombre de pronostics',
        ),
        flairEarned: _integer(data['flairEarned'], 'Le flair gagné'),
        text: _requiredString(data['text'], 'Le résumé des pronostics'),
      );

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
