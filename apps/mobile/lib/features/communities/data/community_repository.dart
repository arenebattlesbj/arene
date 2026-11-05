import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../../../core/network/arene_network_client_provider.dart';

class WeeklyCamp {
  const WeeklyCamp({
    required this.weekStart,
    required this.nameA,
    required this.nameB,
    required this.membersA,
    required this.membersB,
    required this.selectedSide,
    required this.startsAt,
    required this.endsAt,
  });

  final String weekStart;
  final String nameA;
  final String nameB;
  final int membersA;
  final int membersB;
  final String? selectedSide;
  final DateTime startsAt;
  final DateTime endsAt;
}

abstract interface class CommunityRepository {
  Future<WeeklyCamp?> fetchCurrentCamp();

  Future<WeeklyCamp> joinCamp(String side);
}

class CommunityRepositoryException implements Exception {
  const CommunityRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiCommunityRepository implements CommunityRepository {
  ApiCommunityRepository(this._clientFuture);

  final Future<AreneNetworkClient> _clientFuture;

  @override
  Future<WeeklyCamp?> fetchCurrentCamp() async {
    final weekStart = _currentWeekStart();
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Map<String, dynamic>>(
        '/challenges/camps/$weekStart',
      );
      return _camp(response.data, weekStart);
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) return null;
      throw CommunityRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw CommunityRepositoryException(error.message);
    } on FormatException catch (error) {
      throw CommunityRepositoryException(error.message);
    }
  }

  @override
  Future<WeeklyCamp> joinCamp(String side) async {
    if (side != 'A' && side != 'B') {
      throw const CommunityRepositoryException('Le camp choisi est invalide.');
    }
    final weekStart = _currentWeekStart();
    try {
      final client = await _clientFuture;
      final response = await client.dio.post<Map<String, dynamic>>(
        '/challenges/camps/$weekStart/join',
        data: {'side': side},
      );
      final camp = _camp(response.data, weekStart);
      if (camp.selectedSide != side) {
        throw const FormatException(
          'La confirmation du camp ne correspond pas au choix envoyé.',
        );
      }
      return camp;
    } on DioException catch (error) {
      throw CommunityRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw CommunityRepositoryException(error.message);
    } on FormatException catch (error) {
      throw CommunityRepositoryException(error.message);
    }
  }
}

WeeklyCamp _camp(Map<String, dynamic>? data, String weekStart) {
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
  return WeeklyCamp(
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

class FollowMember {
  const FollowMember({
    required this.id,
    required this.name,
    required this.verified,
    required this.isFollowing,
    this.followers,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final bool verified;
  final int? followers;
  final String? avatarUrl;
  final bool isFollowing;
}

abstract interface class FollowRepository {
  Future<FollowConnectionsPage> fetchConnections({
    required bool following,
    String? cursor,
  });

  Future<void> setFollowing(FollowMember member, bool isFollowing);
}

class FollowConnectionsPage {
  const FollowConnectionsPage({required this.items, this.nextCursor});

  final List<FollowMember> items;
  final String? nextCursor;
}

class ApiFollowRepository implements FollowRepository {
  ApiFollowRepository(this._clientFuture);

  final Future<AreneNetworkClient> _clientFuture;

  @override
  Future<FollowConnectionsPage> fetchConnections({
    required bool following,
    String? cursor,
  }) async {
    try {
      final client = await _clientFuture;
      final api = client.api.getProfilsApi();
      final me = await api.profilesControllerMe();
      final profileId = me.data?.id;
      if (profileId == null || profileId.isEmpty) {
        throw const FormatException('Le profil connecté est invalide.');
      }
      final page = await client.dio.get<Map<String, dynamic>>(
        '/profiles/$profileId/${following ? 'following' : 'followers'}',
        queryParameters: {
          'limit': 50,
          ...?(cursor == null ? null : {'cursor': cursor}),
        },
      );
      final items = page.data?['items'];
      if (items is! List<Object?>) {
        throw const FormatException('La liste des abonnements est invalide.');
      }
      final nextCursor = page.data?['nextCursor'];
      if (nextCursor != null && nextCursor is! String) {
        throw const FormatException('Le curseur des abonnements est invalide.');
      }
      return FollowConnectionsPage(
        items: List.unmodifiable(
          items.map((item) {
            if (item is! Map ||
                item['id'] is! String ||
                item['name'] is! String ||
                item['verified'] is! bool) {
              throw const FormatException(
                'Une entrée de la liste des abonnements est invalide.',
              );
            }
            return FollowMember(
              id: item['id'] as String,
              name: item['name'] as String,
              verified: item['verified'] as bool,
              followers: item['followers'] is int
                  ? item['followers'] as int
                  : throw const FormatException(
                      'Le nombre d’abonnés est invalide.',
                    ),
              avatarUrl: item['avatarUrl'] is String
                  ? item['avatarUrl'] as String
                  : null,
              isFollowing: item['isFollowing'] is bool
                  ? item['isFollowing'] as bool
                  : throw const FormatException(
                      'L’état de suivi est invalide.',
                    ),
            );
          }),
        ),
        nextCursor: nextCursor as String?,
      );
    } on DioException catch (error) {
      throw CommunityRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw CommunityRepositoryException(error.message);
    } on FormatException catch (error) {
      throw CommunityRepositoryException(error.message);
    }
  }

  @override
  Future<void> setFollowing(FollowMember member, bool isFollowing) async {
    try {
      final client = await _clientFuture;
      final response = isFollowing
          ? await client.api.getProfilsApi().profilesControllerFollow(
              id: member.id,
            )
          : await client.api.getProfilsApi().profilesControllerUnfollow(
              id: member.id,
            );
      if (response.data?.isFollowing != isFollowing) {
        throw const FormatException(
          'La confirmation de l’abonnement est invalide.',
        );
      }
    } on DioException catch (error) {
      throw CommunityRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw CommunityRepositoryException(error.message);
    } on FormatException catch (error) {
      throw CommunityRepositoryException(error.message);
    }
  }
}

final communityRepositoryProvider = Provider<CommunityRepository>(
  (ref) => ApiCommunityRepository(ref.watch(areneNetworkClientProvider.future)),
);

final followRepositoryProvider = Provider<FollowRepository>(
  (ref) => ApiFollowRepository(ref.watch(areneNetworkClientProvider.future)),
);

final weeklyCampProvider = FutureProvider<WeeklyCamp?>(
  (ref) => ref.watch(communityRepositoryProvider).fetchCurrentCamp(),
);

final connectionsProvider =
    FutureProvider.family<FollowConnectionsPage, (bool, String?)>(
      (ref, page) => ref
          .watch(followRepositoryProvider)
          .fetchConnections(following: page.$1, cursor: page.$2),
    );
