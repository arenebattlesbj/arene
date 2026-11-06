import 'dart:math';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../../../core/network/arene_network_client_provider.dart';

class CreatorApplicationState {
  const CreatorApplicationState({
    required this.status,
    this.creatorName,
    this.category,
    this.reason,
  });

  final String status;
  final String? creatorName;
  final String? category;
  final String? reason;
}

class CreatorChallengeItem {
  const CreatorChallengeItem({
    required this.id,
    required this.challengerId,
    required this.challengerName,
    required this.challengedId,
    required this.challengedName,
    required this.question,
    required this.status,
    required this.expiresAt,
    this.mediaUrl,
    this.responseMediaUrl,
  });

  final String id;
  final String challengerId;
  final String challengerName;
  final String challengedId;
  final String challengedName;
  final String question;
  final String status;
  final DateTime expiresAt;
  final String? mediaUrl;
  final String? responseMediaUrl;
}

class CreatorCommunity {
  const CreatorCommunity({
    required this.creatorId,
    required this.creatorName,
    required this.name,
    required this.memberCount,
    required this.isMember,
    this.avatarUrl,
    this.campName,
    this.campColorId,
  });

  final String creatorId;
  final String creatorName;
  final String name;
  final int memberCount;
  final bool isMember;
  final String? avatarUrl;
  final String? campName;
  final String? campColorId;
}

class CreatorTribePage {
  const CreatorTribePage({
    required this.creatorId,
    required this.creatorName,
    required this.memberCount,
    required this.isMember,
    required this.upcomingDuels,
    required this.recentPosts,
  });

  final String creatorId;
  final String creatorName;
  final int memberCount;
  final bool isMember;
  final List<String> upcomingDuels;
  final List<String> recentPosts;
}

class CreatorFeaturesRepository {
  CreatorFeaturesRepository(this._clientFuture);

  final Future<AreneNetworkClient> _clientFuture;

  Future<CreatorApplicationState> fetchApplication() async {
    final data = await _getMap('/profiles/me/creator-application');
    final application = data['application'];
    if (application == null) return CreatorApplicationState(status: _string(data, 'status'));
    final value = _map(application, 'La demande de créateur');
    return CreatorApplicationState(
      status: _string(value, 'status'),
      creatorName: _optionalString(value, 'creatorName'),
      category: _optionalString(value, 'category'),
      reason: _optionalString(value, 'reason'),
    );
  }

  Future<CreatorApplicationState> submitApplication({
    required String creatorName,
    required String category,
    required String mediaId,
  }) async {
    final client = await _clientFuture;
    final response = await _request(
      () => client.dio.post<Map<String, dynamic>>(
        '/profiles/me/creator-application',
        data: {
          'creatorName': creatorName,
          'category': category,
          'mediaId': mediaId,
          'rulesAccepted': true,
        },
        options: Options(headers: {'idempotency-key': _key()}),
      ),
    );
    return CreatorApplicationState(
      status: _string(response, 'status'),
      creatorName: _optionalString(response, 'creatorName'),
      category: _optionalString(response, 'category'),
      reason: _optionalString(response, 'reason'),
    );
  }

  Future<List<CreatorChallengeItem>> fetchCreatorChallenges() async {
    final data = await _getMap('/creator-challenges');
    return _items(data, 'items', 'Les défis de créateurs')
        .map(_creatorChallenge)
        .toList(growable: false);
  }

  Future<CreatorChallengeItem> createCreatorChallenge({
    required String creatorId,
    required String question,
    required String mediaId,
  }) async {
    final client = await _clientFuture;
    final data = await _request(
      () => client.dio.post<Map<String, dynamic>>(
        '/creator-challenges/$creatorId',
        data: {'question': question, 'mediaId': mediaId},
        options: Options(headers: {'idempotency-key': _key()}),
      ),
    );
    return _creatorChallenge(data);
  }

  Future<CreatorChallengeItem> respondToCreatorChallenge({
    required String challengeId,
    required bool accept,
    String? mediaId,
  }) async {
    final client = await _clientFuture;
    final data = await _request(
      () => client.dio.post<Map<String, dynamic>>(
        '/creator-challenges/$challengeId/response',
        data: {
          'decision': accept ? 'accept' : 'reject',
          'mediaId': mediaId,
        },
      ),
    );
    return _creatorChallenge(data);
  }

  Future<({List<CreatorCommunity> joined, List<CreatorCommunity> discover})>
  fetchCommunities() async {
    final data = await _getMap('/profiles/communities');
    return (
      joined: _items(data, 'joined', 'Mes tribus')
          .map(_community)
          .toList(growable: false),
      discover: _items(data, 'discover', 'Les tribus à découvrir')
          .map(_community)
          .toList(growable: false),
    );
  }

  Future<void> setTribeMembership(
    String creatorId, {
    required bool join,
  }) async {
    final client = await _clientFuture;
    final data = await _request(
      () => join
          ? client.dio.post<Map<String, dynamic>>(
              '/profiles/$creatorId/tribe-membership',
            )
          : client.dio.delete<Map<String, dynamic>>(
              '/profiles/$creatorId/tribe-membership',
            ),
    );
    if (_string(data, 'creatorId') != creatorId ||
        _boolean(data, 'isMember') != join ||
        _integer(data, 'memberCount') < 0) {
      throw const CreatorFeaturesException(
        'La confirmation de la tribu ne correspond pas à la demande.',
      );
    }
  }

  Future<CreatorTribePage> fetchTribe(String creatorId) async {
    final data = await _getMap('/profiles/$creatorId/tribe');
    final creator = _map(data['creator'], 'Le profil de la tribu');
    return CreatorTribePage(
      creatorId: _string(creator, 'id'),
      creatorName: _string(creator, 'name'),
      memberCount: _integer(data, 'memberCount'),
      isMember: _boolean(data, 'isMember'),
      upcomingDuels: _items(data, 'upcomingDuels', 'Les prochains duels')
          .map((item) => _string(item, 'question'))
          .toList(growable: false),
      recentPosts: _items(data, 'recentPosts', 'Les publications récentes')
          .map((item) => _optionalString(item, 'body') ?? 'Publication photo')
          .toList(growable: false),
    );
  }

  Future<Map<String, dynamic>> _getMap(String path) async {
    final client = await _clientFuture;
    return _request(() => client.dio.get<Map<String, dynamic>>(path));
  }

  Future<T> _request<T>(Future<Response<T>> Function() request) async {
    try {
      final response = await request();
      final data = response.data;
      if (data == null) {
        throw const FormatException('Le serveur n’a pas confirmé cette action.');
      }
      return data;
    } on DioException catch (error) {
      throw CreatorFeaturesException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw CreatorFeaturesException(error.message);
    } on FormatException catch (error) {
      throw CreatorFeaturesException(error.message);
    }

  }
}

class CreatorFeaturesException implements Exception {
  const CreatorFeaturesException(this.message);

  final String message;

  @override
  String toString() => message;
}

final creatorFeaturesRepositoryProvider = Provider<CreatorFeaturesRepository>(
  (ref) => CreatorFeaturesRepository(ref.watch(areneNetworkClientProvider.future)),
);

final creatorApplicationProvider = FutureProvider<CreatorApplicationState>(
  (ref) => ref.watch(creatorFeaturesRepositoryProvider).fetchApplication(),
);

final creatorChallengesProvider = FutureProvider<List<CreatorChallengeItem>>(
  (ref) => ref.watch(creatorFeaturesRepositoryProvider).fetchCreatorChallenges(),
);

final creatorCommunitiesProvider = FutureProvider<
  ({List<CreatorCommunity> joined, List<CreatorCommunity> discover})
>(
  (ref) => ref.watch(creatorFeaturesRepositoryProvider).fetchCommunities(),
);

final creatorTribeProvider = FutureProvider.family<CreatorTribePage, String>(
  (ref, creatorId) =>
      ref.watch(creatorFeaturesRepositoryProvider).fetchTribe(creatorId),
);

Map<String, dynamic> _map(Object? value, String label) {
  if (value is! Map) throw FormatException('$label : réponse invalide.');
  return value.map((key, value) => MapEntry(key.toString(), value));
}

List<Map<String, dynamic>> _items(
  Map<String, dynamic> data,
  String key,
  String label,
) {
  final items = data[key];
  if (items is! List<Object?>) throw FormatException('$label : liste invalide.');
  return items.map((item) => _map(item, label)).toList(growable: false);
}

String _string(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value is! String || value.isEmpty) throw FormatException('Le champ $key est invalide.');
  return value;
}

String? _optionalString(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value != null && value is! String) throw FormatException('Le champ $key est invalide.');
  return value as String?;
}

int _integer(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value is! int || value < 0) throw FormatException('Le champ $key est invalide.');
  return value;
}

bool _boolean(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value is! bool) throw FormatException('Le champ $key est invalide.');
  return value;
}

CreatorChallengeItem _creatorChallenge(Map<String, dynamic> data) {
  final expiresAt = DateTime.tryParse(_string(data, 'expiresAt'));
  if (expiresAt == null) throw const FormatException('La date d’expiration du défi est invalide.');
  return CreatorChallengeItem(
    id: _string(data, 'id'),
    challengerId: _string(data, 'challengerId'),
    challengerName: _string(data, 'challengerName'),
    challengedId: _string(data, 'challengedId'),
    challengedName: _string(data, 'challengedName'),
    question: _string(data, 'question'),
    status: _string(data, 'status'),
    expiresAt: expiresAt,
    mediaUrl: _optionalString(data, 'mediaUrl'),
    responseMediaUrl: _optionalString(data, 'responseMediaUrl'),
  );
}

CreatorCommunity _community(Map<String, dynamic> data) => CreatorCommunity(
  creatorId: _string(data, 'creatorId'),
  creatorName: _string(data, 'creatorName'),
  name: _string(data, 'name'),
  memberCount: _integer(data, 'memberCount'),
  isMember: _boolean(data, 'isMember'),
  avatarUrl: _optionalString(data, 'avatarUrl'),
  campName: _optionalString(data, 'campName'),
  campColorId: _optionalString(data, 'campColorId'),
);

String _key() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}
