import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../../../core/network/arene_network_client_provider.dart';
import '../domain/season.dart';

abstract interface class SeasonRepository {
  Future<SeasonSnapshot?> fetchCurrent();

  Future<List<SeasonCreatorStanding>> fetchCreatorRanking(
    String seasonId,
    String period,
  );

  Future<List<SeasonTribe>> fetchTribeRanking(String seasonId, String period);

  Future<SeasonVoterRankingPage> fetchVoterRanking(
    String seasonId,
    String period,
  );

  Future<SeasonCreditsPageData> fetchCredits(String seasonId, {String? cursor});

  Future<PeopleJuryPanel> fetchPeopleJury(String battleId);
}

class SeasonVoterRankingPage {
  const SeasonVoterRankingPage({required this.items, this.myRank});

  final List<SeasonVoterStanding> items;
  final int? myRank;
}

class PeopleJuryMember {
  const PeopleJuryMember({
    required this.name,
    required this.avatarUrl,
    required this.choiceSide,
  });

  final String name;
  final String? avatarUrl;
  final String? choiceSide;
}

class PeopleJuryContestant {
  const PeopleJuryContestant({
    required this.side,
    required this.name,
    required this.campName,
    required this.campColorId,
    required this.avatarUrl,
  });

  final String side;
  final String name;
  final String? campName;
  final String? campColorId;
  final String? avatarUrl;
}

class PeopleJuryPanel {
  const PeopleJuryPanel({
    required this.status,
    required this.candidateHash,
    required this.seedCommitment,
    required this.members,
    required this.contestants,
    required this.verificationSeed,
  });

  final String status;
  final String candidateHash;
  final String seedCommitment;
  final List<PeopleJuryMember> members;
  final List<PeopleJuryContestant> contestants;
  final String? verificationSeed;
}

class SeasonCreditEntry {
  const SeasonCreditEntry({required this.name, required this.isCurrentUser});

  final String name;
  final bool isCurrentUser;
}

class SeasonCreditsPageData {
  const SeasonCreditsPageData({
    required this.roll,
    required this.entries,
    this.nextCursor,
    this.shareUrl,
  });

  final SeasonCreditsRoll roll;
  final List<SeasonCreditEntry> entries;
  final String? nextCursor;
  final String? shareUrl;

  List<String> get names => entries.map((entry) => entry.name).toList();
}

class SeasonCreditsRoll {
  const SeasonCreditsRoll({
    required this.seasonName,
    required this.voteCount,
    required this.championName,
    required this.creatorNames,
    required this.juryNames,
    required this.peopleJuryNames,
    required this.loudestTribe,
    required this.decisiveVoiceNames,
  });

  final String seasonName;
  final int voteCount;
  final String? championName;
  final List<String> creatorNames;
  final List<String> juryNames;
  final List<String> peopleJuryNames;
  final String? loudestTribe;
  final List<String> decisiveVoiceNames;
}

class SeasonRepositoryException implements Exception {
  const SeasonRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiSeasonRepository implements SeasonRepository {
  ApiSeasonRepository(this._clientFuture);

  final Future<AreneNetworkClient> _clientFuture;

  @override
  Future<SeasonSnapshot?> fetchCurrent() async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Map<String, dynamic>?>(
        '/seasons/current',
      );
      final season = response.data;
      if (season == null) return null;
      final id = _string(season['id'], 'identifiant de saison');
      final matchesResponse = await client.dio.get<Map<String, dynamic>>(
        '/seasons/$id/matches',
        queryParameters: const {'limit': 50},
      );
      final tribesResponse = await client.dio.get<Map<String, dynamic>>(
        '/seasons/$id/tribes',
      );
      return SeasonSnapshot(
        id: id,
        name: _string(season['name'], 'nom de saison'),
        status: _string(season['status'], 'état de saison'),
        currentWeek: _integer(season['currentWeek'], 'semaine courante'),
        totalWeeks: _integer(season['totalWeeks'], 'nombre de semaines'),
        startsAt: _date(season['startsAt'], 'début de saison'),
        endsAt: _date(season['endsAt'], 'fin de saison'),
        matches: _matches(matchesResponse.data?['items']),
        tribes: _tribes(tribesResponse.data?['items']),
      );
    } on DioException catch (error) {
      throw SeasonRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw SeasonRepositoryException(error.message);
    } on FormatException catch (error) {
      throw SeasonRepositoryException(error.message);
    }
  }

  @override
  Future<List<SeasonCreatorStanding>> fetchCreatorRanking(
    String seasonId,
    String period,
  ) async {
    final data = await _getMap(
      '/seasons/$seasonId/creators',
      query: {'period': period},
    );
    final items = data['items'];
    if (items is! List<Object?>) {
      throw const SeasonRepositoryException(
        'Le classement des créateurs est invalide.',
      );
    }
    return List.unmodifiable(
      items.map((item) {
        final value = _map(item, 'classement des créateurs');
        return SeasonCreatorStanding(
          rank: _integer(value['rank'], 'rang'),
          creator: SeasonCreator(
            id: _string(value['creatorId'], 'identifiant du créateur'),
            name: _string(value['name'], 'nom du créateur'),
            avatarUrl: _nullableString(value['avatarUrl'], 'photo du créateur'),
            points: _integer(value['votesReceived'], 'voix reçues'),
            talent: _seasonTalent(value['category']),
          ),
          wins: _integer(value['wins'], 'victoires'),
          votesReceived: _integer(value['votesReceived'], 'voix reçues'),
          winStreak: _integer(value['winStreak'], 'série de victoires'),
        );
      }),
    );
  }

  @override
  Future<List<SeasonTribe>> fetchTribeRanking(
    String seasonId,
    String period,
  ) async {
    final data = await _getMap(
      '/seasons/$seasonId/tribes',
      query: {'period': period},
    );
    return _tribes(data['items']);
  }

  @override
  Future<SeasonVoterRankingPage> fetchVoterRanking(
    String seasonId,
    String period,
  ) async {
    final data = await _getMap(
      '/seasons/$seasonId/voters',
      query: {'period': period},
    );
    final items = data['items'];
    if (items is! List<Object?>) {
      throw const SeasonRepositoryException(
        'Le classement des votants est invalide.',
      );
    }
    final myRank = data['myRank'];
    if (myRank != null && myRank is! int) {
      throw const SeasonRepositoryException(
        'La position personnelle est invalide.',
      );
    }
    return SeasonVoterRankingPage(
      myRank: myRank,
      items: List.unmodifiable(
        items.map((item) {
          final value = _map(item, 'classement des votants');
          return SeasonVoterStanding(
            rank: _integer(value['rank'], 'rang'),
            name: _string(value['name'], 'nom du votant'),
            flair: _integer(value['flair'], 'flair'),
            isCurrentUser: value['isCurrentUser'] == true,
            avatarUrl: _nullableString(value['avatarUrl'], 'photo de profil'),
          );
        }),
      ),
    );
  }

  @override
  Future<SeasonCreditsPageData> fetchCredits(
    String seasonId, {
    String? cursor,
  }) async {
    final data = await _getMap(
      '/seasons/$seasonId/credits',
      query: {
        'limit': 50,
        ...?(cursor == null ? null : {'cursor': cursor}),
      },
    );
    final items = data['items'];
    if (items is! List<Object?>) {
      throw const SeasonRepositoryException(
        'La liste du générique est invalide.',
      );
    }
    final entries = items
        .map((item) {
          final value = _map(item, 'entrée du générique');
          _date(value['creditedAt'], 'date du générique');
          return SeasonCreditEntry(
            name: _string(value['displayName'], 'nom du générique'),
            isCurrentUser: value['isCurrentUser'] == true,
          );
        })
        .toList(growable: false);
    final rawNextCursor = data['nextCursor'];
    final nextCursor = switch (rawNextCursor) {
      null => null,
      final String cursor => cursor,
      _ => throw const SeasonRepositoryException(
        'Le curseur du générique est invalide.',
      ),
    };
    final shareUrl = _nullableString(data['shareUrl'], 'lien de partage');
    final rawRoll = _map(data['roll'], 'générique de la saison');
    return SeasonCreditsPageData(
      roll: SeasonCreditsRoll(
        seasonName: _string(rawRoll['seasonName'], 'nom de la saison'),
        voteCount: _integer(rawRoll['voteCount'], 'nombre de voix'),
        championName: _nullableString(rawRoll['championName'], 'champion'),
        creatorNames: _stringList(rawRoll['creatorNames'], 'créateurs'),
        juryNames: _stringList(rawRoll['juryNames'], 'jury'),
        peopleJuryNames: _stringList(
          rawRoll['peopleJuryNames'],
          'Jury du Peuple',
        ),
        loudestTribe: _nullableString(
          rawRoll['loudestTribe'],
          'plus grand cri',
        ),
        decisiveVoiceNames: _stringList(
          rawRoll['decisiveVoiceNames'],
          'voix décisive',
        ),
      ),
      entries: List.unmodifiable(entries),
      nextCursor: nextCursor,
      shareUrl: shareUrl,
    );
  }

  @override
  Future<PeopleJuryPanel> fetchPeopleJury(String battleId) async {
    final data = await _getMap('/glory/jury/battles/$battleId');
    final rawMembers = data['members'];
    if (rawMembers is! List<Object?>) {
      throw const SeasonRepositoryException(
        'Les membres du Jury du Peuple sont invalides.',
      );
    }
    final rawContestants = data['contestants'];
    if (rawContestants is! List<Object?> || rawContestants.length != 2) {
      throw const SeasonRepositoryException(
        'Les candidats du Jury du Peuple sont invalides.',
      );
    }
    return PeopleJuryPanel(
      status: _string(data['status'], 'état du Jury du Peuple'),
      candidateHash: _string(data['candidateHash'], 'empreinte du tirage'),
      seedCommitment: _string(
        data['seedCommitment'],
        'empreinte de scellement',
      ),
      verificationSeed: _nullableString(
        data['verificationSeed'],
        'clé de vérification',
      ),
      contestants: List.unmodifiable(
        rawContestants.map((contestant) {
          final value = _map(contestant, 'candidat du Jury du Peuple');
          return PeopleJuryContestant(
            side: _string(value['side'], 'camp du candidat'),
            name: _string(value['name'], 'nom du candidat'),
            campName: _nullableString(value['campName'], 'nom du camp'),
            campColorId: _nullableString(
              value['campColorId'],
              'couleur du camp',
            ),
            avatarUrl: _nullableString(value['avatarUrl'], 'photo du candidat'),
          );
        }),
      ),
      members: List.unmodifiable(
        rawMembers.map((member) {
          final value = _map(member, 'membre du Jury du Peuple');
          return PeopleJuryMember(
            name: _string(value['name'], 'nom du juré'),
            avatarUrl: _nullableString(value['avatarUrl'], 'photo du juré'),
            choiceSide: _nullableString(value['choiceSide'], 'choix du juré'),
          );
        }),
      ),
    );
  }

  Future<Map<String, dynamic>> _getMap(
    String path, {
    Map<String, Object?>? query,
  }) async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Map<String, dynamic>>(
        path,
        queryParameters: query,
      );
      return response.data ?? const {};
    } on DioException catch (error) {
      throw SeasonRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw SeasonRepositoryException(error.message);
    }
  }
}

List<SeasonMatch> _matches(Object? raw) {
  if (raw is! List<Object?>) {
    throw const FormatException('Le tableau de saison est invalide.');
  }
  return List.unmodifiable(
    raw.map((item) {
      final value = _map(item, 'match du tableau');
      SeasonCreator creator(Object? rawCreator, String label) {
        if (rawCreator == null) {
          return const SeasonCreator(
            name: 'À venir',
            points: 0,
            talent: SeasonTalent.dance,
          );
        }
        final record = _map(rawCreator, label);
        return SeasonCreator(
          id: _string(record['id'], 'identifiant du créateur'),
          name: _string(record['name'], 'nom du créateur'),
          avatarUrl: _nullableString(record['avatarUrl'], 'photo du créateur'),
          points: 0,
          talent: SeasonTalent.dance,
        );
      }

      final winnerRaw = value['winner'];
      return SeasonMatch(
        id: _string(value['id'], 'identifiant du match'),
        round: _integer(value['round'], 'tour'),
        position: _integer(value['position'], 'position'),
        creatorA: creator(value['creatorA'], 'créateur A'),
        creatorB: creator(value['creatorB'], 'créateur B'),
        winner: winnerRaw == null ? null : creator(winnerRaw, 'vainqueur'),
        status: _string(value['status'], 'état du match'),
        duelId: _nullableString(value['duelId'], 'identifiant du duel'),
        battleId: _nullableString(
          value['battleId'],
          'identifiant de la bataille',
        ),
        isLive: value['status'] == 'live',
        scheduledAt: _nullableString(value['scheduledAt'], 'date du match'),
      );
    }),
  );
}

List<SeasonTribe> _tribes(Object? raw) {
  if (raw is! List<Object?>) {
    throw const FormatException('Le classement des tribus est invalide.');
  }
  return List.unmodifiable(
    raw.map((item) {
      final value = _map(item, 'tribu');
      return SeasonTribe(
        tribeName: _string(value['tribeName'], 'nom de tribu'),
        creatorName: _string(value['creatorName'], 'nom du créateur'),
        activeSupporters: _integer(
          value['activeSupporters'],
          'supporters actifs',
        ),
        energy: _integer(value['energy'], 'énergie'),
        avatarUrl: _nullableString(value['avatarUrl'], 'photo de profil'),
      );
    }),
  );
}

Map<String, dynamic> _map(Object? value, String label) {
  if (value is Map<String, dynamic>) return value;
  throw FormatException('Les données « $label » sont invalides.');
}

String _string(Object? value, String label) {
  if (value is String && value.isNotEmpty) return value;
  throw FormatException('Le champ « $label » est invalide.');
}

String? _nullableString(Object? value, String label) {
  if (value == null) return null;
  if (value is String) return value;
  throw FormatException('Le champ « $label » est invalide.');
}

SeasonTalent? _seasonTalent(Object? value) => switch (value) {
  'Danse' => SeasonTalent.dance,
  'Musique' => SeasonTalent.music,
  'Humour' => SeasonTalent.comedy,
  'Mode' => SeasonTalent.fashion,
  'Cuisine' => SeasonTalent.cooking,
  _ => null,
};

List<String> _stringList(Object? value, String label) {
  if (value is! List<Object?> ||
      value.any((item) => item is! String || item.isEmpty)) {
    throw FormatException('La liste « $label » est invalide.');
  }
  return List.unmodifiable(value.cast<String>());
}

int _integer(Object? value, String label) {
  if (value is int && value >= 0) return value;
  throw FormatException('Le champ « $label » est invalide.');
}

DateTime _date(Object? value, String label) {
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return parsed;
  }
  throw FormatException('La date « $label » est invalide.');
}

final seasonRepositoryProvider = Provider<SeasonRepository>(
  (ref) => ApiSeasonRepository(ref.watch(areneNetworkClientProvider.future)),
);

final currentSeasonProvider = FutureProvider<SeasonSnapshot?>(
  (ref) => ref.watch(seasonRepositoryProvider).fetchCurrent(),
);

final creatorRankingProvider =
    FutureProvider.family<List<SeasonCreatorStanding>, (String, String)>(
      (ref, query) => ref
          .watch(seasonRepositoryProvider)
          .fetchCreatorRanking(query.$1, query.$2),
    );

final tribeRankingProvider =
    FutureProvider.family<List<SeasonTribe>, (String, String)>(
      (ref, query) => ref
          .watch(seasonRepositoryProvider)
          .fetchTribeRanking(query.$1, query.$2),
    );

final voterRankingProvider =
    FutureProvider.family<SeasonVoterRankingPage, (String, String)>(
      (ref, query) => ref
          .watch(seasonRepositoryProvider)
          .fetchVoterRanking(query.$1, query.$2),
    );

final seasonCreditsProvider =
    FutureProvider.family<SeasonCreditsPageData, (String, String?)>(
      (ref, page) => ref
          .watch(seasonRepositoryProvider)
          .fetchCredits(page.$1, cursor: page.$2),
    );

final peopleJuryProvider = FutureProvider.family<PeopleJuryPanel, String>(
  (ref, battleId) =>
      ref.watch(seasonRepositoryProvider).fetchPeopleJury(battleId),
);
