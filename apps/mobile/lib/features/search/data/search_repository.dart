import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../../../core/network/arene_network_client_provider.dart';

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => ApiSearchRepository(ref.watch(areneNetworkClientProvider.future)),
);

final recentSearchesStoreProvider = Provider<RecentSearchesStore>(
  (ref) => SharedPreferencesRecentSearchesStore(SharedPreferencesAsync()),
);

abstract interface class RecentSearchesStore {
  Future<List<String>> read();
  Future<void> write(List<String> searches);
  Future<void> clear();
}

class SharedPreferencesRecentSearchesStore implements RecentSearchesStore {
  const SharedPreferencesRecentSearchesStore(this._preferences);

  static const _key = 'search_recent_queries';
  final SharedPreferencesAsync _preferences;

  @override
  Future<List<String>> read() async =>
      await _preferences.getStringList(_key) ?? const [];

  @override
  Future<void> write(List<String> searches) =>
      _preferences.setStringList(_key, searches);

  @override
  Future<void> clear() => _preferences.remove(_key);
}

class SearchResult {
  const SearchResult({
    required this.id,
    required this.type,
    required this.title,
    required this.ownerId,
    required this.createdAt,
    this.body,
    this.avatarUrl,
    this.mediaUrl,
    required this.verified,
    required this.category,
    required this.followerCount,
    required this.memberCount,
    required this.isFollowing,
    required this.isMember,
  });

  final String id;
  final String type;
  final String title;
  final String ownerId;
  final DateTime createdAt;
  final String? body;
  final String? avatarUrl;
  final String? mediaUrl;
  final bool verified;
  final String? category;
  final int followerCount;
  final int memberCount;
  final bool isFollowing;
  final bool isMember;
}

class SearchPageResult {
  const SearchPageResult({required this.items, required this.nextCursor});

  final List<SearchResult> items;
  final String? nextCursor;
}

abstract interface class SearchRepository {
  Future<SearchPageResult> search({
    required String query,
    required String type,
    String? cursor,
  });

  Future<void> setFollowing(String userId, {required bool following});

  Future<void> setTribeMembership(String creatorId, {required bool joined});
}

class SearchRepositoryException implements Exception {
  const SearchRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiSearchRepository implements SearchRepository {
  ApiSearchRepository(this._clientFuture);

  final Future<AreneNetworkClient> _clientFuture;

  @override
  Future<SearchPageResult> search({
    required String query,
    required String type,
    String? cursor,
  }) async {
    try {
      final client = await _clientFuture;
      final response = await client.dio.get<Object?>(
        '/search',
        queryParameters: {
          'q': query,
          'type': type,
          'limit': 20,
          'cursor': ?cursor,
        },
      );
      final data = _map(response.data);
      final rawItems = data['items'];
      final nextCursor = data['nextCursor'];
      if (rawItems is! List || (nextCursor != null && nextCursor is! String)) {
        throw const FormatException(
          'Les résultats de recherche sont invalides.',
        );
      }
      return SearchPageResult(
        items: rawItems
            .map((item) {
              final result = _map(item);
              final id = result['id'];
              final resultType = result['type'];
              final title = result['title'];
              final ownerId = result['ownerId'];
              final createdAtValue = result['createdAt'];
              final createdAt = createdAtValue is String
                  ? DateTime.tryParse(createdAtValue)
                  : null;
              final body = result['body'];
              final avatarUrl = result['avatarUrl'];
              final mediaUrl = result['mediaUrl'];
              final verified = result['verified'];
              final category = result['category'];
              final followerCount = result['followerCount'];
              final memberCount = result['memberCount'];
              final isFollowing = result['isFollowing'];
              final isMember = result['isMember'];
              if (id is! String ||
                  resultType is! String ||
                  title is! String ||
                  ownerId is! String ||
                  createdAt == null ||
                  (body != null && body is! String) ||
                  (avatarUrl != null && avatarUrl is! String) ||
                  (mediaUrl != null && mediaUrl is! String) ||
                  verified is! bool ||
                  (category != null && category is! String) ||
                  followerCount is! int ||
                  memberCount is! int ||
                  isFollowing is! bool ||
                  isMember is! bool) {
                throw const FormatException(
                  'Un résultat de recherche est invalide.',
                );
              }
              return SearchResult(
                id: id,
                type: resultType,
                title: title,
                ownerId: ownerId,
                createdAt: createdAt,
                body: body as String?,
                avatarUrl: avatarUrl as String?,
                mediaUrl: mediaUrl as String?,
                verified: verified,
                category: category as String?,
                followerCount: followerCount,
                memberCount: memberCount,
                isFollowing: isFollowing,
                isMember: isMember,
              );
            })
            .toList(growable: false),
        nextCursor: nextCursor as String?,
      );
    } on DioException catch (error) {
      throw SearchRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw SearchRepositoryException(error.message);
    } on FormatException catch (error) {
      throw SearchRepositoryException(error.message);
    }
  }

  @override
  Future<void> setFollowing(String userId, {required bool following}) async {
    try {
      final client = await _clientFuture;
      if (following) {
        await client.dio.post<void>(
          '/profiles/${Uri.encodeComponent(userId)}/follow',
          options: Options(headers: {'idempotency-key': _idempotencyKey()}),
        );
      } else {
        await client.dio.delete<void>(
          '/profiles/${Uri.encodeComponent(userId)}/follow',
        );
      }
    } on DioException catch (error) {
      throw SearchRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw SearchRepositoryException(error.message);
    }
  }

  @override
  Future<void> setTribeMembership(
    String creatorId, {
    required bool joined,
  }) async {
    try {
      final client = await _clientFuture;
      final path =
          '/profiles/${Uri.encodeComponent(creatorId)}/tribe-membership';
      if (joined) {
        await client.dio.post<void>(
          path,
          options: Options(headers: {'idempotency-key': _idempotencyKey()}),
        );
      } else {
        await client.dio.delete<void>(path);
      }
    } on DioException catch (error) {
      throw SearchRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw SearchRepositoryException(error.message);
    }
  }

  static Map<String, dynamic> _map(Object? value) {
    if (value is! Map) {
      throw const FormatException('La réponse de recherche est invalide.');
    }
    return value.map((key, value) => MapEntry(key.toString(), value));
  }

  static String _idempotencyKey() {
    final random = Random.secure();
    return List.generate(
      24,
      (_) => random.nextInt(16).toRadixString(16),
    ).join();
  }
}
