import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_failure.dart';
import '../network/arene_network_client.dart';
import '../network/arene_network_client_provider.dart';

class BlockedAccount {
  const BlockedAccount({required this.userId, required this.name});

  final String userId;
  final String name;
}

class ModerationRepository {
  ModerationRepository(this._clientFuture);

  final Future<AreneNetworkClient> _clientFuture;

  Future<void> report({
    required String targetType,
    required String targetId,
    required String category,
  }) async {
    final client = await _clientFuture;
    await _voidRequest(() => client.dio.post<void>(
      '/moderation/reports',
      data: {
        'targetType': targetType,
        'targetId': targetId,
        'category': category,
      },
    ));
  }

  Future<void> block(String userId) async {
    final client = await _clientFuture;
    await _voidRequest(
      () => client.dio.post<void>('/moderation/blocks/$userId'),
    );
  }

  Future<void> unblock(String userId) async {
    final client = await _clientFuture;
    await _voidRequest(
      () => client.dio.post<void>('/moderation/blocks/$userId/unblock'),
    );
  }

  Future<List<BlockedAccount>> fetchBlockedAccounts() async {
    final client = await _clientFuture;
    try {
      final response = await client.dio.get<Object?>('/moderation/blocks');
      final data = response.data;
      if (data is! List<Object?>) {
        throw const FormatException('La liste des comptes bloqués est invalide.');
      }
      return data.map((item) {
        final value = _map(item, 'Un compte bloqué');
        return BlockedAccount(
          userId: _string(value, 'userId'),
          name: _string(value, 'name'),
        );
      }).toList(growable: false);
    } on DioException catch (error) {
      throw ModerationRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ModerationRepositoryException(error.message);
    } on FormatException catch (error) {
      throw ModerationRepositoryException(error.message);
    }
  }

  Future<void> _voidRequest(Future<Response<void>> Function() request) async {
    try {
      await request();
    } on DioException catch (error) {
      throw ModerationRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw ModerationRepositoryException(error.message);
    }
  }
}

class ModerationRepositoryException implements Exception {
  const ModerationRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

final moderationRepositoryProvider = Provider<ModerationRepository>(
  (ref) => ModerationRepository(ref.watch(areneNetworkClientProvider.future)),
);

final blockedAccountsProvider = FutureProvider<List<BlockedAccount>>(
  (ref) => ref.watch(moderationRepositoryProvider).fetchBlockedAccounts(),
);

Map<String, dynamic> _map(Object? value, String label) {
  if (value is! Map) throw FormatException('$label : réponse invalide.');
  return value.map((key, value) => MapEntry(key.toString(), value));
}

String _string(Map<String, dynamic> data, String key) {
  final value = data[key];
  if (value is! String || value.isEmpty) throw FormatException('Le champ $key est invalide.');
  return value;
}
