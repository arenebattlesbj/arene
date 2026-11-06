import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../../../core/network/arene_network_client_provider.dart';
import '../domain/season.dart';

abstract interface class SeasonRepository {
  Future<SeasonCreditsPageData> fetchCredits(String seasonId, {String? cursor});
}

class SeasonCreditsPageData {
  const SeasonCreditsPageData({required this.names, this.nextCursor});

  final List<String> names;
  final String? nextCursor;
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
  Future<SeasonCreditsPageData> fetchCredits(
    String seasonId, {
    String? cursor,
  }) async {
    if (!_isUuid(seasonId)) {
      throw const SeasonRepositoryException(
        'Le générique de cette saison est indisponible.',
      );
    }
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Map<String, dynamic>>(
        '/seasons/$seasonId/credits',
        queryParameters: {
          'limit': 50,
          ...?(cursor == null ? null : {'cursor': cursor}),
        },
      );
      final items = response.data?['items'];
      if (items is! List<Object?>) {
        throw const FormatException('La liste du générique est invalide.');
      }
      final names = items
          .map((item) {
            if (item is! Map ||
                item['displayName'] is! String ||
                item['creditedAt'] is! String ||
                DateTime.tryParse(item['creditedAt'] as String) == null) {
              throw const FormatException(
                'Une entrée du générique est invalide.',
              );
            }
            return item['displayName'] as String;
          })
          .toList(growable: false);
      final nextCursor = response.data?['nextCursor'];
      if (nextCursor != null && nextCursor is! String) {
        throw const FormatException('Le curseur du générique est invalide.');
      }
      return SeasonCreditsPageData(
        names: List.unmodifiable(names),
        nextCursor: nextCursor as String?,
      );
    } on DioException catch (error) {
      throw SeasonRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw SeasonRepositoryException(error.message);
    } on FormatException catch (error) {
      throw SeasonRepositoryException(error.message);
    }
  }
}

final seasonRepositoryProvider = Provider<SeasonRepository>(
  (ref) => ApiSeasonRepository(ref.watch(areneNetworkClientProvider.future)),
);

final seasonCreditsProvider =
    FutureProvider.family<SeasonCreditsPageData, (String, String?)>(
      (ref, page) => ref
          .watch(seasonRepositoryProvider)
          .fetchCredits(page.$1, cursor: page.$2),
    );

class FakeSeasonRepository implements SeasonRepository {
  static const quarterFinals = [
    SeasonMatch(
      creatorA: SeasonCreator(
        name: 'Zenith',
        points: 12418,
        talent: SeasonTalent.dance,
      ),
      creatorB: SeasonCreator(
        name: 'Afi',
        points: 11820,
        talent: SeasonTalent.music,
      ),
      winner: SeasonCreator(
        name: 'Zenith',
        points: 12418,
        talent: SeasonTalent.dance,
      ),
    ),
    SeasonMatch(
      creatorA: SeasonCreator(
        name: 'Nova',
        points: 11940,
        talent: SeasonTalent.music,
      ),
      creatorB: SeasonCreator(
        name: 'Kenza',
        points: 11520,
        talent: SeasonTalent.fashion,
      ),
      isLive: true,
    ),
    SeasonMatch(
      creatorA: SeasonCreator(
        name: 'DakoStyle',
        points: 9900,
        talent: SeasonTalent.fashion,
      ),
      creatorB: SeasonCreator(
        name: 'Lina',
        points: 8760,
        talent: SeasonTalent.comedy,
      ),
      scheduledAt: 'Samedi 20 h',
    ),
    SeasonMatch(
      creatorA: SeasonCreator(
        name: 'Sora',
        points: 7420,
        talent: SeasonTalent.cooking,
      ),
      creatorB: SeasonCreator(
        name: 'Momo',
        points: 6900,
        talent: SeasonTalent.dance,
      ),
      scheduledAt: 'Samedi 20 h',
    ),
  ];

  static const semifinals = [
    SeasonMatch(
      creatorA: SeasonCreator(
        name: 'Zenith',
        points: 12418,
        talent: SeasonTalent.dance,
      ),
      creatorB: SeasonCreator(
        name: 'Nova',
        points: 11940,
        talent: SeasonTalent.music,
      ),
    ),
    SeasonMatch(
      creatorA: SeasonCreator(
        name: 'DakoStyle',
        points: 9900,
        talent: SeasonTalent.fashion,
      ),
      creatorB: SeasonCreator(
        name: 'Sora',
        points: 7420,
        talent: SeasonTalent.cooking,
      ),
    ),
  ];

  static const tribes = [
    SeasonTribe(
      tribeName: 'Tribu Zenith',
      creatorName: 'Zenith',
      activeSupporters: 12418,
      energy: 82,
    ),
    SeasonTribe(
      tribeName: 'Tribu Nova',
      creatorName: 'Nova',
      activeSupporters: 10842,
      energy: 76,
    ),
    SeasonTribe(
      tribeName: 'Tribu DakoStyle',
      creatorName: 'DakoStyle',
      activeSupporters: 9410,
      energy: 61,
    ),
    SeasonTribe(
      tribeName: 'Tribu Afi',
      creatorName: 'Afi',
      activeSupporters: 8820,
      energy: 58,
    ),
    SeasonTribe(
      tribeName: 'Tribu Kenza',
      creatorName: 'Kenza',
      activeSupporters: 8210,
      energy: 53,
    ),
    SeasonTribe(
      tribeName: 'Tribu Lina',
      creatorName: 'Lina',
      activeSupporters: 7640,
      energy: 49,
    ),
    SeasonTribe(
      tribeName: 'Tribu Sora',
      creatorName: 'Sora',
      activeSupporters: 7120,
      energy: 44,
    ),
    SeasonTribe(
      tribeName: 'Tribu Momo',
      creatorName: 'Momo',
      activeSupporters: 6580,
      energy: 39,
    ),
    SeasonTribe(
      tribeName: 'Tribu Joël',
      creatorName: 'Joël',
      activeSupporters: 5900,
      energy: 35,
    ),
    SeasonTribe(
      tribeName: 'Tribu Mina',
      creatorName: 'Mina',
      activeSupporters: 5420,
      energy: 31,
    ),
  ];

  static const ranking = [
    SeasonRankingEntry(
      rank: 1,
      name: 'Zenith',
      points: 12418,
      talent: SeasonTalent.dance,
      isChampion: true,
    ),
    SeasonRankingEntry(
      rank: 2,
      name: 'Nova',
      points: 11940,
      talent: SeasonTalent.music,
    ),
    SeasonRankingEntry(
      rank: 3,
      name: 'Afi',
      points: 11820,
      talent: SeasonTalent.music,
    ),
    SeasonRankingEntry(
      rank: 4,
      name: 'Kenza',
      points: 11520,
      talent: SeasonTalent.fashion,
    ),
    SeasonRankingEntry(
      rank: 5,
      name: 'DakoStyle',
      points: 9900,
      talent: SeasonTalent.fashion,
    ),
    SeasonRankingEntry(
      rank: 6,
      name: 'Lina',
      points: 8760,
      talent: SeasonTalent.comedy,
    ),
    SeasonRankingEntry(
      rank: 7,
      name: 'Sora',
      points: 7420,
      talent: SeasonTalent.cooking,
    ),
    SeasonRankingEntry(
      rank: 8,
      name: 'Momo',
      points: 6900,
      talent: SeasonTalent.dance,
    ),
    SeasonRankingEntry(
      rank: 9,
      name: 'Joël',
      points: 6120,
      talent: SeasonTalent.comedy,
    ),
    SeasonRankingEntry(
      rank: 10,
      name: 'Mina',
      points: 5800,
      talent: SeasonTalent.cooking,
    ),
  ];

  static const jury = [
    'Sènami',
    'Yao',
    'Mireille',
    'Boris',
    'Aïcha',
    'Koffi',
    'Dossi',
  ];

  static const voters = [
    'MayaStyle',
    'Tunde',
    'AfiFan',
    'Lola',
    'Nana',
    'Kévin',
    'Sèna',
    'Mariam',
    'Jojo',
    'Didi',
    'Fafa',
    'Anani',
  ];

  @override
  Future<SeasonCreditsPageData> fetchCredits(
    String seasonId, {
    String? cursor,
  }) async => SeasonCreditsPageData(names: voters);
}

bool _isUuid(String value) => RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[1-8][0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
).hasMatch(value);
