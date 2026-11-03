import 'package:dio/dio.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../domain/challenge.dart';

abstract interface class ChallengeRepository {
  Future<DailyChallenges> fetchDailyChallenges();

  Future<ChallengeWeeklyCamp?> fetchCurrentCamp();

  Future<ChallengeCamp?> fetchJoinedCamp();

  Future<void> joinCamp(ChallengeCamp camp);
}

class ApiChallengeRepository implements ChallengeRepository {
  ApiChallengeRepository(this._clientFuture);

  final Future<AreneNetworkClient> _clientFuture;

  @override
  Future<DailyChallenges> fetchDailyChallenges() async {
    try {
      final client = await _clientFuture;
      final results = await Future.wait([
        client.dio.get<Map<String, dynamic>>('/challenges/daily'),
        client.dio.get<Object?>('/challenges/active'),
      ]);
      final data = _requiredMap(results[0].data, 'Les quêtes du jour');
      final questsValue = data['quests'];
      if (questsValue is! List<Object?>) {
        throw const FormatException('La liste des quêtes est invalide.');
      }
      final quests = questsValue
          .map((item) => _quest(_requiredMap(item, 'Une quête')))
          .toList(growable: false);
      final active = _activeChallenges(results[1].data);
      final flash = active.where((item) => item.kind == 'flash').firstOrNull;
      final sunday = active
          .where((item) => item.kind == 'sunday_photo')
          .firstOrNull;
      return DailyChallenges(
        flash: flash == null
            ? null
            : FlashChallenge(
                title: flash.title,
                category: 'Défi flash',
                endsAt: flash.endsAt,
              ),
        quests: List.unmodifiable(quests),
        sundayTheme: sunday?.theme,
        activeChallenges: List.unmodifiable(active),
        isServerData: true,
      );
    } on DioException catch (error) {
      throw ChallengeRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }

  @override
  Future<ChallengeWeeklyCamp?> fetchCurrentCamp() async {
    final weekStart = _currentWeekStart();
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Map<String, dynamic>>(
        '/challenges/camps/$weekStart',
      );
      return _weeklyCamp(response.data, weekStart);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      throw ChallengeRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }

  @override
  Future<ChallengeCamp?> fetchJoinedCamp() async {
    final camp = await fetchCurrentCamp();
    return switch (camp?.selectedSide) {
      'A' => ChallengeCamp.afrobeats,
      'B' => ChallengeCamp.zinli,
      _ => null,
    };
  }

  @override
  Future<void> joinCamp(ChallengeCamp camp) async {
    final weekStart = _currentWeekStart();
    final side = camp == ChallengeCamp.afrobeats ? 'A' : 'B';
    try {
      final client = await _clientFuture;
      final response = await client.dio.post<Map<String, dynamic>>(
        '/challenges/camps/$weekStart/join',
        data: {'side': side},
      );
      final data = _requiredMap(response.data, 'La confirmation du camp');
      if (data['selectedSide'] != side) {
        throw const FormatException(
          'La confirmation ne correspond pas au camp choisi.',
        );
      }
    } on DioException catch (error) {
      throw ChallengeRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ChallengeRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ChallengeRepositoryException(error.message);
    }
  }
}

class ChallengeRepositoryException implements Exception {
  const ChallengeRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

DailyQuest _quest(Map<String, Object?> data) {
  const labels = {
    'vote': ('Voter', 'assets/images/icones/vote.webp'),
    'prediction': ('Pronostiquer', 'assets/images/icones/flair.webp'),
    'share_open': ('Partager', 'assets/images/icones/defi-flash.webp'),
  };
  final kind = data['kind'];
  final progress = data['progress'];
  final goal = data['goal'];
  if (kind is! String ||
      !labels.containsKey(kind) ||
      progress is! int ||
      goal is! int ||
      progress < 0 ||
      goal < 1 ||
      progress > goal ||
      data['completed'] is! bool ||
      data['completed'] != (progress >= goal)) {
    throw const FormatException('Les données d’une quête sont invalides.');
  }
  final (label, icon) = labels[kind]!;
  return DailyQuest(label: label, completed: progress, total: goal, icon: icon);
}

ChallengeWeeklyCamp _weeklyCamp(Map<String, dynamic>? data, String weekStart) {
  if (data == null ||
      data['weekStart'] != weekStart ||
      data['nameA'] is! String ||
      data['nameB'] is! String ||
      data['membersA'] is! int ||
      data['membersB'] is! int ||
      (data['selectedSide'] != null &&
          data['selectedSide'] != 'A' &&
          data['selectedSide'] != 'B') ||
      data['startsAt'] is! String ||
      data['endsAt'] is! String) {
    throw const FormatException(
      'Les données du camp hebdomadaire sont invalides.',
    );
  }
  final startsAt = DateTime.tryParse(data['startsAt'] as String);
  final endsAt = DateTime.tryParse(data['endsAt'] as String);
  if (startsAt == null || endsAt == null || startsAt.compareTo(endsAt) >= 0) {
    throw const FormatException(
      'Les dates du camp hebdomadaire sont invalides.',
    );
  }
  return ChallengeWeeklyCamp(
    weekStart: weekStart,
    nameA: data['nameA'] as String,
    nameB: data['nameB'] as String,
    membersA: data['membersA'] as int,
    membersB: data['membersB'] as int,
    selectedSide: data['selectedSide'] as String?,
    startsAt: startsAt,
    endsAt: endsAt,
  );
}

List<ActiveChallenge> _activeChallenges(Object? value) {
  if (value is! List<Object?>) {
    throw const FormatException('La liste des défis est invalide.');
  }
  return value
      .map((item) {
        final data = _requiredMap(item, 'Un défi');
        final id = data['id'];
        final kind = data['kind'];
        final title = data['title'];
        final theme = data['theme'];
        final startsAt = data['startsAt'];
        final endsAt = data['endsAt'];
        if (id is! String ||
            kind is! String ||
            !const {'flash', 'sunday_photo'}.contains(kind) ||
            title is! String ||
            theme is! String ||
            startsAt is! String ||
            endsAt is! String) {
          throw const FormatException('Les données d’un défi sont invalides.');
        }
        final parsedStart = DateTime.tryParse(startsAt);
        final parsedEnd = DateTime.tryParse(endsAt);
        if (parsedStart == null ||
            parsedEnd == null ||
            parsedStart.compareTo(parsedEnd) >= 0) {
          throw const FormatException('La période d’un défi est invalide.');
        }
        return ActiveChallenge(
          id: id,
          kind: kind,
          title: title,
          theme: theme,
          startsAt: parsedStart,
          endsAt: parsedEnd,
        );
      })
      .toList(growable: false);
}

Map<String, Object?> _requiredMap(Object? value, String label) {
  if (value is! Map) throw FormatException('$label est invalide.');
  return value.map<String, Object?>((key, item) {
    if (key is! String) throw FormatException('$label est invalide.');
    return MapEntry(key, item);
  });
}

String _currentWeekStart() {
  final beninNow = DateTime.now().toUtc().add(const Duration(hours: 1));
  final monday = DateTime.utc(
    beninNow.year,
    beninNow.month,
    beninNow.day - beninNow.weekday + 1,
  );
  return '${monday.year.toString().padLeft(4, '0')}-'
      '${monday.month.toString().padLeft(2, '0')}-'
      '${monday.day.toString().padLeft(2, '0')}';
}
