import 'dart:async';

import 'package:arene_api_client/arene_api_client.dart';
import 'package:arene_mobile/core/network/api_failure.dart';
import 'package:arene_mobile/core/network/notification_api_service.dart';
import 'package:arene_mobile/features/notifications/notifications_provider.dart';
import 'package:arene_mobile/features/notifications/presentation/notification_destination.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('charge les pages suivantes avec le curseur serveur', () async {
    final service = _FakeNotificationApiService(
      pages: {
        null: _page([_notification('first')], 'next-page'),
        'next-page': _page([_notification('second')], null),
      },
    );
    final container = _container(service);
    addTearDown(container.dispose);

    await container.read(notificationInboxProvider.future);
    await container.read(notificationInboxProvider.notifier).loadMore();

    final state = container.read(notificationInboxProvider).asData!.value;
    expect(service.requestedCursors, [null, 'next-page']);
    expect(state.items.map((item) => item.id), ['first', 'second']);
    expect(state.nextCursor, isNull);
  });

  test('permet de réessayer une page suivante après une panne', () async {
    final service = _FakeNotificationApiService(
      pages: {
        null: _page([_notification('first')], 'next-page'),
        'next-page': _page([_notification('second')], null),
      },
    );
    final container = _container(service);
    addTearDown(container.dispose);
    await container.read(notificationInboxProvider.future);
    service.inboxErrorCount = 1;

    await container.read(notificationInboxProvider.notifier).loadMore();
    expect(
      container.read(notificationInboxProvider).asData!.value.loadMoreError,
      'Réseau indisponible.',
    );

    await container.read(notificationInboxProvider.notifier).loadMore();
    expect(
      container
          .read(notificationInboxProvider)
          .asData!
          .value
          .items
          .map((item) => item.id),
      ['first', 'second'],
    );
  });

  test('affiche une boîte vide sans fabriquer de notification', () async {
    final container = _container(
      _FakeNotificationApiService(pages: {null: _page([], null)}),
    );
    addTearDown(container.dispose);

    final state = await container.read(notificationInboxProvider.future);

    expect(state.items, isEmpty);
    expect(state.nextCursor, isNull);
  });

  test('permet de réessayer après une erreur de chargement', () async {
    final service = _FakeNotificationApiService(
      pages: {
        null: _page([_notification('retry')], null),
      },
      inboxErrorCount: 1,
    );
    final container = _container(service);
    final loadFailure = Completer<void>();
    final subscription = container.listen(notificationInboxProvider, (
      previous,
      next,
    ) {
      if (next.hasError && !loadFailure.isCompleted) loadFailure.complete();
    });
    addTearDown(container.dispose);
    addTearDown(subscription.close);

    await loadFailure.future;
    expect(container.read(notificationInboxProvider).error, isA<ApiFailure>());
    await container.read(notificationInboxProvider.notifier).retry();

    expect(
      container.read(notificationInboxProvider).asData?.value.items.single.id,
      'retry',
    );
  });

  test('marque lu après confirmation sans modifier le contenu reçu', () async {
    final notification = _notification('read-me');
    final service = _FakeNotificationApiService(
      pages: {
        null: _page([notification], null),
      },
    );
    final container = _container(service);
    addTearDown(container.dispose);
    await container.read(notificationInboxProvider.future);

    final marked = await container
        .read(notificationInboxProvider.notifier)
        .markRead(notification.id);
    final state = container.read(notificationInboxProvider).asData!.value;

    expect(marked, isTrue);
    expect(service.markedIds, [notification.id]);
    expect(state.locallyReadIds, contains(notification.id));
    expect(state.items.single.title, notification.title);
    expect(state.items.single.body, notification.body);
    expect(state.items.single.readAt, isNull);
  });

  test(
    'signale un échec de lecture et garde la notification non lue',
    () async {
      final notification = _notification('read-failure');
      final container = _container(
        _FakeNotificationApiService(
          pages: {
            null: _page([notification], null),
          },
          markReadError: const ApiFailure('Lecture impossible.'),
        ),
      );
      addTearDown(container.dispose);
      await container.read(notificationInboxProvider.future);

      final marked = await container
          .read(notificationInboxProvider.notifier)
          .markRead(notification.id);
      final state = container.read(notificationInboxProvider).asData!.value;

      expect(marked, isFalse);
      expect(state.hasUnread, isTrue);
      expect(state.actionError, 'Lecture impossible.');
    },
  );

  test('marque la boîte chargée comme lue avec confirmation serveur', () async {
    final container = _container(
      _FakeNotificationApiService(
        pages: {
          null: _page([_notification('one'), _notification('two')], null),
        },
      ),
    );
    addTearDown(container.dispose);
    await container.read(notificationInboxProvider.future);

    final marked = await container
        .read(notificationInboxProvider.notifier)
        .markAllRead();
    final state = container.read(notificationInboxProvider).asData!.value;

    expect(marked, isTrue);
    expect(state.hasUnread, isFalse);
    expect(state.items.map((item) => item.title), ['Titre one', 'Titre two']);
  });

  test('conserve les catégories de préférence inconnues', () async {
    final service = _FakeNotificationApiService(
      pages: {},
      preferences: const [
        NotificationPushPreference(category: 'duel_verdict', pushEnabled: true),
        NotificationPushPreference(
          category: 'future_category',
          pushEnabled: false,
        ),
      ],
    );
    final container = _container(service);
    addTearDown(container.dispose);

    final state = await container.read(notificationPreferencesProvider.future);

    expect(state.items.map((item) => item.category), [
      'duel_verdict',
      'future_category',
    ]);
    expect(state.items.last.pushEnabled, isFalse);
  });

  test('ne confirme la préférence qu’après relecture du serveur', () async {
    final service = _FakeNotificationApiService(
      pages: {},
      preferences: const [
        NotificationPushPreference(category: 'badge', pushEnabled: false),
      ],
    );
    service.preferenceSaveGate = Completer<void>();
    final container = _container(service);
    addTearDown(container.dispose);
    await container.read(notificationPreferencesProvider.future);

    final save = container
        .read(notificationPreferencesProvider.notifier)
        .setPreference(category: 'badge', pushEnabled: true);
    await Future<void>.delayed(Duration.zero);
    expect(
      container
          .read(notificationPreferencesProvider)
          .asData!
          .value
          .items
          .single
          .pushEnabled,
      isFalse,
    );
    expect(
      container
          .read(notificationPreferencesProvider)
          .asData!
          .value
          .savingCategory,
      'badge',
    );

    service.preferenceSaveGate!.complete();
    expect(await save, isTrue);
    expect(
      container
          .read(notificationPreferencesProvider)
          .asData!
          .value
          .items
          .single
          .pushEnabled,
      isTrue,
    );
  });

  test('signale un échec de préférence sans valider le changement', () async {
    final service = _FakeNotificationApiService(
      pages: {},
      preferences: const [
        NotificationPushPreference(category: 'badge', pushEnabled: false),
      ],
      preferenceError: const ApiFailure('Sauvegarde refusée.'),
    );
    final container = _container(service);
    addTearDown(container.dispose);
    await container.read(notificationPreferencesProvider.future);

    final saved = await container
        .read(notificationPreferencesProvider.notifier)
        .setPreference(category: 'badge', pushEnabled: true);
    final state = container.read(notificationPreferencesProvider).asData!.value;

    expect(saved, isFalse);
    expect(state.items.single.pushEnabled, isFalse);
    expect(state.errorMessage, 'Sauvegarde refusée.');
  });

  test(
    'ne construit que les routes connues et exige les identifiants utiles',
    () {
      expect(
        notificationDestination(routeType: 'duel', routeId: 'duel-1'),
        '/duel/duel-1',
      );
      expect(
        notificationDestination(routeType: 'profile', routeId: 'creator-1'),
        '/createur/creator-1',
      );
      expect(
        notificationDestination(routeType: 'post', routeId: 'post-1'),
        '/publication/post-1',
      );
      expect(
        notificationDestination(routeType: 'challenge', routeId: 'challenge-1'),
        '/defis',
      );
      expect(
        notificationDestination(routeType: 'battle', routeId: 'battle-1'),
        '/direct/battle-1',
      );
      expect(
        notificationDestination(routeType: 'unknown', routeId: 'private-id'),
        isNull,
      );
      expect(
        notificationDestination(routeType: 'moderation', routeId: 'case-1'),
        isNull,
      );
      expect(notificationDestination(routeType: 'duel', routeId: ''), isNull);
    },
  );
}

ProviderContainer _container(NotificationApiService service) =>
    ProviderContainer(
      overrides: [
        notificationApiServiceProvider.overrideWith((ref) async => service),
      ],
    );

NotificationPageResponse _page(
  List<NotificationResponse> items,
  String? nextCursor,
) => NotificationPageResponse(items: items, nextCursor: nextCursor);

NotificationResponse _notification(
  String id, {
  String routeType = 'duel',
  NotificationResponseCategoryEnum category =
      NotificationResponseCategoryEnum.duelVerdict,
}) => NotificationResponse(
  id: id,
  category: category,
  title: 'Titre $id',
  body: 'Contenu $id',
  routeType: routeType,
  routeId: 'destination-$id',
  createdAt: DateTime.utc(2026, 11, 1),
  readAt: null,
);

class _FakeNotificationApiService implements NotificationApiService {
  _FakeNotificationApiService({
    required this.pages,
    List<NotificationPushPreference> preferences = const [],
    this.inboxErrorCount = 0,
    this.markReadError,
    this.preferenceError,
  }) : _preferences = [...preferences];

  final Map<String?, NotificationPageResponse> pages;
  final List<String?> requestedCursors = [];
  final List<String> markedIds = [];
  final List<NotificationPushPreference> _preferences;
  int inboxErrorCount;
  final ApiFailure? markReadError;
  final ApiFailure? preferenceError;
  Completer<void>? preferenceSaveGate;

  @override
  Future<NotificationPageResponse> loadInbox({
    String? cursor,
    int limit = 20,
  }) async {
    requestedCursors.add(cursor);
    if (inboxErrorCount > 0) {
      inboxErrorCount--;
      throw const ApiFailure('Réseau indisponible.');
    }
    final page = pages[cursor];
    if (page == null) {
      throw const ApiFailure('Page de notifications absente.');
    }
    return page;
  }

  @override
  Future<void> markRead(String id) async {
    if (markReadError case final error?) throw error;
    markedIds.add(id);
  }

  @override
  Future<void> markAllRead() async {}

  @override
  Future<List<NotificationPushPreference>> loadPreferences() async =>
      List.unmodifiable(_preferences);

  @override
  Future<void> setPreference({
    required String category,
    required bool pushEnabled,
  }) async {
    if (preferenceError case final error?) throw error;
    await preferenceSaveGate?.future;
    final index = _preferences.indexWhere((item) => item.category == category);
    if (index >= 0) {
      _preferences[index] = NotificationPushPreference(
        category: category,
        pushEnabled: pushEnabled,
      );
    }
  }
}
