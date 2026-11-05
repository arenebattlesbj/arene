import 'package:arene_api_client/arene_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_failure.dart';
import 'arene_network_client.dart';
import 'arene_network_client_provider.dart';

final notificationApiServiceProvider = FutureProvider<NotificationApiService>((
  ref,
) async {
  final client = await ref.watch(areneNetworkClientProvider.future);
  return ApiNotificationApiService(client);
}, retry: (_, _) => null);

final notificationPushTokenServiceProvider =
    FutureProvider<NotificationPushTokenService>((ref) async {
      final client = await ref.watch(areneNetworkClientProvider.future);
      return ApiNotificationApiService(client);
    }, retry: (_, _) => null);

abstract interface class NotificationApiService {
  Future<NotificationPageResponse> loadInbox({
    String? cursor,
    int limit = 20,
    String filter = 'all',
  });
  Future<int> loadUnreadCount();
  Future<void> markRead(String id);
  Future<void> markAllRead();
  Future<List<NotificationPushPreference>> loadPreferences();
  Future<void> setPreference({
    required String category,
    required bool pushEnabled,
  });
}

abstract interface class NotificationPushTokenService {
  Future<void> registerPushToken(String token);
  Future<void> unregisterPushToken();
}

class NotificationPushPreference {
  const NotificationPushPreference({
    required this.category,
    required this.pushEnabled,
  });

  final String category;
  final bool pushEnabled;
}

class ApiNotificationApiService
    implements NotificationApiService, NotificationPushTokenService {
  const ApiNotificationApiService(this.client);

  final AreneNetworkClient client;

  NotificationsApi get _api => client.api.getNotificationsApi();

  @override
  Future<void> registerPushToken(String token) async {
    try {
      await _api.notificationsControllerRegisterToken(
        registerPushTokenDto: RegisterPushTokenDto(token: token),
      );
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  @override
  Future<void> unregisterPushToken() async {
    try {
      await _api.notificationsControllerUnregisterToken();
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  @override
  Future<NotificationPageResponse> loadInbox({
    String? cursor,
    int limit = 20,
    String filter = 'all',
  }) async {
    try {
      final response = await client.dio.get<Object?>(
        '/notifications',
        queryParameters: {'limit': limit, 'filter': filter, 'cursor': ?cursor},
      );
      final data = _asJsonMap(response.data);
      return _parseInboxPage(data);
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  @override
  Future<int> loadUnreadCount() async {
    try {
      final response = await client.dio.get<Object?>(
        '/notifications/unread-count',
      );
      final data = _asJsonMap(response.data);
      final count = data['count'];
      if (count is! int || count < 0) {
        throw const ApiFailure(
          'Le serveur a renvoyé un compteur de notifications invalide.',
        );
      }
      return count;
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  @override
  Future<void> markRead(String id) async {
    try {
      await _api.notificationsControllerMarkRead(id: id);
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  @override
  Future<void> markAllRead() async {
    try {
      await _api.notificationsControllerMarkAllRead();
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  @override
  Future<List<NotificationPushPreference>> loadPreferences() async {
    try {
      final response = await client.dio.get<Object?>(
        '/notifications/preferences',
      );
      final data = _asJsonMap(response.data);
      final items = data['items'];
      if (items is! List) {
        throw const ApiFailure(
          'Le serveur a renvoyé des préférences de notifications invalides.',
        );
      }
      return items
          .map((item) {
            if (item is! Map) {
              throw const ApiFailure(
                'Le serveur a renvoyé une préférence de notification invalide.',
              );
            }
            final preference = _asJsonMap(item);
            final category = preference['category'];
            final pushEnabled = preference['pushEnabled'];
            if (category is! String || pushEnabled is! bool) {
              throw const ApiFailure(
                'Le serveur a renvoyé une préférence de notification invalide.',
              );
            }
            return NotificationPushPreference(
              category: category,
              pushEnabled: pushEnabled,
            );
          })
          .toList(growable: false);
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  @override
  Future<void> setPreference({
    required String category,
    required bool pushEnabled,
  }) async {
    try {
      await client.dio.patch<void>(
        '/notifications/preferences',
        data: {'category': category, 'pushEnabled': pushEnabled},
      );
    } on DioException catch (error) {
      throw ApiFailure.fromDio(error);
    }
  }

  static Map<String, dynamic> _asJsonMap(Object? value) {
    if (value is! Map) {
      throw const ApiFailure(
        'Le serveur a renvoyé une réponse de notifications invalide.',
      );
    }
    return value.map((key, value) => MapEntry(key.toString(), value));
  }

  static NotificationPageResponse _parseInboxPage(Map<String, dynamic> data) {
    final rawItems = data['items'];
    final rawCursor = data['nextCursor'];
    if (rawItems is! List || (rawCursor != null && rawCursor is! String)) {
      throw const ApiFailure(
        'Le serveur a renvoyé une page de notifications invalide.',
      );
    }

    return NotificationPageResponse(
      items: rawItems
          .map((item) => _parseNotification(_asJsonMap(item)))
          .toList(growable: false),
      nextCursor: rawCursor as String?,
    );
  }

  static NotificationResponse _parseNotification(Map<String, dynamic> data) {
    final id = data['id'];
    final categoryValue = data['category'];
    final title = data['title'];
    final body = data['body'];
    final routeType = data['routeType'];
    final routeId = data['routeId'];
    final createdAtValue = data['createdAt'];
    final readAtValue = data['readAt'];
    final sourceUserName = data['sourceUserName'];
    final sourceAvatarUrl = data['sourceAvatarUrl'];
    final category = categoryValue is String
        ? _categoryFromValue(categoryValue)
        : null;
    final createdAt = createdAtValue is String
        ? DateTime.tryParse(createdAtValue)
        : null;
    final readAt = readAtValue == null
        ? null
        : readAtValue is String
        ? DateTime.tryParse(readAtValue)
        : null;
    if (id is! String ||
        category == null ||
        title is! String ||
        body is! String ||
        routeType is! String ||
        routeId is! String ||
        createdAt == null ||
        (sourceUserName != null && sourceUserName is! String) ||
        (sourceAvatarUrl != null && sourceAvatarUrl is! String) ||
        (readAtValue != null && readAt == null)) {
      throw const ApiFailure('Le serveur a renvoyé une notification invalide.');
    }

    return NotificationResponse(
      id: id,
      category: category,
      title: title,
      body: body,
      routeType: routeType,
      routeId: routeId,
      createdAt: createdAt,
      readAt: readAt,
      sourceUserName: sourceUserName as String?,
      sourceAvatarUrl: sourceAvatarUrl as String?,
    );
  }

  static NotificationResponseCategoryEnum? _categoryFromValue(String value) {
    for (final category in NotificationResponseCategoryEnum.values) {
      if (category.value == value) return category;
    }
    return null;
  }
}
