import 'dart:async';

import 'package:arene_api_client/arene_api_client.dart';
import 'package:arene_mobile/core/network/api_failure.dart';
import 'package:arene_mobile/core/network/notification_api_service.dart';
import 'package:arene_mobile/features/notifications/notifications_provider.dart';
import 'package:arene_mobile/features/notifications/presentation/notification_destination.dart';
import 'package:arene_mobile/features/notifications/push_notifications.dart';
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

  test('ne demande pas de jeton si la permission est refusée', () async {
    final service = _FakeNotificationApiService(pages: {});
    final gateway = _FakePushMessagingGateway(
      permissionGranted: false,
      requestPermissionGranted: false,
    );
    final container = _container(service, gateway: gateway);
    addTearDown(container.dispose);
    addTearDown(gateway.dispose);

    await container
        .read(pushRegistrationProvider.notifier)
        .enableForUser('user-1');

    final state = container.read(pushRegistrationProvider);
    expect(state.isEnabled, isFalse);
    expect(state.permissionDenied, isTrue);
    expect(state.errorMessage, contains('Autorisation refusée'));
    expect(service.registeredTokens, isEmpty);
    expect(gateway.tokenRequests, 0);
  });

  test('signale un jeton absent sans activer les notifications', () async {
    final service = _FakeNotificationApiService(pages: {});
    final gateway = _FakePushMessagingGateway(token: null);
    final container = _container(service, gateway: gateway);
    addTearDown(container.dispose);
    addTearDown(gateway.dispose);

    await container
        .read(pushRegistrationProvider.notifier)
        .enableForUser('user-1');

    final state = container.read(pushRegistrationProvider);
    expect(state.isEnabled, isFalse);
    expect(state.errorMessage, contains('pas fourni de jeton'));
    expect(service.registeredTokens, isEmpty);
  });

  test('enregistre le jeton puis son renouvellement', () async {
    final service = _FakeNotificationApiService(pages: {});
    final gateway = _FakePushMessagingGateway(token: 'token-initial');
    final container = _container(service, gateway: gateway);
    addTearDown(container.dispose);
    addTearDown(gateway.dispose);

    await container
        .read(pushRegistrationProvider.notifier)
        .enableForUser('user-1');
    gateway.tokenRefreshController.add('token-renouvele');
    await Future<void>.delayed(Duration.zero);

    expect(container.read(pushRegistrationProvider).isEnabled, isTrue);
    expect(service.registeredTokens, ['token-initial', 'token-renouvele']);
  });

  test('ne confirme pas l’activation après une erreur serveur', () async {
    final service = _FakeNotificationApiService(
      pages: {},
      tokenError: const ApiFailure('Enregistrement refusé.'),
    );
    final gateway = _FakePushMessagingGateway();
    final container = _container(service, gateway: gateway);
    addTearDown(container.dispose);
    addTearDown(gateway.dispose);

    await container
        .read(pushRegistrationProvider.notifier)
        .enableForUser('user-1');

    final state = container.read(pushRegistrationProvider);
    expect(state.isEnabled, isFalse);
    expect(state.errorMessage, 'Enregistrement refusé.');
  });

  test('révoque le jeton auprès du serveur', () async {
    final service = _FakeNotificationApiService(pages: {});
    final gateway = _FakePushMessagingGateway();
    final preferences = _FakePushOptInPreferenceStore();
    final container = _container(
      service,
      gateway: gateway,
      preferences: preferences,
    );
    addTearDown(container.dispose);
    addTearDown(gateway.dispose);
    final registration = container.read(pushRegistrationProvider.notifier);
    await registration.enableForUser('user-1');

    await registration.disableForUser('user-1');
    await registration.syncAuthenticatedUser('user-1');

    expect(service.unregisterTokenCalls, 1);
    expect(preferences.values['user-1'], isFalse);
    expect(gateway.tokenRequests, 1);
    expect(container.read(pushRegistrationProvider).isEnabled, isFalse);
  });

  test('respecte le refus précédent sans réenregistrer le jeton', () async {
    final service = _FakeNotificationApiService(pages: {});
    final gateway = _FakePushMessagingGateway();
    final preferences = _FakePushOptInPreferenceStore()
      ..values['user-1'] = false;
    final container = _container(
      service,
      gateway: gateway,
      preferences: preferences,
    );
    addTearDown(container.dispose);
    addTearDown(gateway.dispose);

    await container
        .read(pushRegistrationProvider.notifier)
        .syncAuthenticatedUser('user-1');

    expect(gateway.tokenRequests, 0);
    expect(service.registeredTokens, isEmpty);
    expect(container.read(pushRegistrationProvider).isEnabled, isFalse);
  });

  test('une notification push n’ouvre que les destinations connues', () async {
    final gateway = _FakePushMessagingGateway(
      initialMessage: const PushNotificationMessage({
        'routeType': 'duel',
        'routeId': 'duel-42',
      }),
    );
    final destinations = <String>[];
    var foregroundMessages = 0;
    final coordinator = PushNotificationCoordinator(
      messaging: gateway,
      onOpen: destinations.add,
      onForegroundMessage: () => foregroundMessages++,
    );
    addTearDown(gateway.dispose);

    await coordinator.start();

    expect(destinations, ['/duel/duel-42']);
    gateway.openedController.add(
      const PushNotificationMessage({
        'routeType': 'unknown',
        'routeId': 'bad-route',
      }),
    );
    gateway.foregroundController.add(const PushNotificationMessage({}));
    await Future<void>.delayed(Duration.zero);

    expect(destinations, ['/duel/duel-42']);
    expect(foregroundMessages, 1);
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
        notificationDestination(
          routeType: 'challenge',
          routeId: 'vote:123e4567-e89b-12d3-a456-426614174000',
        ),
        '/defis/vote/123e4567-e89b-12d3-a456-426614174000',
      );
      expect(
        notificationDestinationForPush(
          routeType: 'challenge',
          routeId: 'submission:123e4567-e89b-12d3-a456-426614174000',
        ),
        '/defis/relever/123e4567-e89b-12d3-a456-426614174000',
      );
      expect(
        notificationDestination(routeType: 'battle', routeId: 'battle-1'),
        '/direct/battle-1',
      );
      expect(
        notificationDestination(routeType: 'ceremony', routeId: 'duel-1'),
        '/ceremonie/duel-1',
      );
      expect(
        notificationDestination(
          routeType: 'jury_invitation',
          routeId: 'invitation-1',
        ),
        '/profil',
      );
      expect(
        notificationDestination(
          routeType: 'verdict_today',
          routeId: '2026-11-05',
        ),
        '/verdict',
      );
      expect(
        notificationDestinationForPush(
          routeType: 'ceremony',
          routeId: 'duel-1',
        ),
        '/ceremonie/duel-1',
      );
      expect(
        notificationDestinationForPush(
          routeType: 'verdict_today',
          routeId: '2026-11-05',
        ),
        '/verdict',
      );
      expect(
        notificationDestination(routeType: 'unknown', routeId: 'private-id'),
        isNull,
      );
      expect(
        notificationDestination(routeType: 'moderation', routeId: 'case-1'),
        isNull,
      );
      expect(
        notificationDestination(
          routeType: 'moderation',
          routeId: 'post:post-1',
        ),
        '/publication-refusee/post-1',
      );
      final rejection = ModerationRejectionNotice.fromNotification(
        routeId: 'post:post-1',
        body: "Ta publication n'a pas été acceptée : Texte non conforme.",
      );
      expect(rejection?.postId, 'post-1');
      expect(rejection?.reason, 'Texte non conforme.');
      expect(notificationDestination(routeType: 'duel', routeId: ''), isNull);
    },
  );
}

ProviderContainer _container(
  _FakeNotificationApiService service, {
  _FakePushMessagingGateway? gateway,
  _FakePushOptInPreferenceStore? preferences,
}) => ProviderContainer(
  overrides: [
    notificationApiServiceProvider.overrideWith((ref) async => service),
    notificationPushTokenServiceProvider.overrideWith((ref) async => service),
    pushOptInPreferenceStoreProvider.overrideWithValue(
      preferences ?? _FakePushOptInPreferenceStore(),
    ),
    if (gateway != null)
      pushMessagingGatewayProvider.overrideWithValue(gateway),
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
  sourceUserName: null,
  sourceAvatarUrl: null,
);

class _FakeNotificationApiService
    implements NotificationApiService, NotificationPushTokenService {
  _FakeNotificationApiService({
    required this.pages,
    List<NotificationPushPreference> preferences = const [],
    this.inboxErrorCount = 0,
    this.markReadError,
    this.preferenceError,
    this.tokenError,
  }) : _preferences = [...preferences];

  final Map<String?, NotificationPageResponse> pages;
  final List<String?> requestedCursors = [];
  final List<String> markedIds = [];
  final List<NotificationPushPreference> _preferences;
  int inboxErrorCount;
  final ApiFailure? markReadError;
  final ApiFailure? preferenceError;
  final ApiFailure? tokenError;
  Completer<void>? preferenceSaveGate;
  final List<String> registeredTokens = [];
  var unregisterTokenCalls = 0;

  @override
  Future<NotificationPageResponse> loadInbox({
    String? cursor,
    int limit = 20,
    String filter = 'all',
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
  Future<int> loadUnreadCount() async => 1;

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

  @override
  Future<void> registerPushToken(String token) async {
    if (tokenError case final error?) throw error;
    registeredTokens.add(token);
  }

  @override
  Future<void> unregisterPushToken() async {
    if (tokenError case final error?) throw error;
    unregisterTokenCalls++;
  }
}

class _FakePushMessagingGateway implements PushMessagingGateway {
  _FakePushMessagingGateway({
    this.permissionGranted = true,
    this.requestPermissionGranted = true,
    this.token = 'token-initial',
    PushNotificationMessage? initialMessage,
  }) {
    _initialMessage = initialMessage;
  }

  final bool permissionGranted;
  final bool requestPermissionGranted;
  final String? token;
  late final PushNotificationMessage? _initialMessage;
  final tokenRefreshController = StreamController<String>.broadcast();
  final openedController =
      StreamController<PushNotificationMessage>.broadcast();
  final foregroundController =
      StreamController<PushNotificationMessage>.broadcast();
  var tokenRequests = 0;
  var permissionChecks = 0;

  @override
  Future<bool> hasPermission() async {
    permissionChecks++;
    return permissionGranted;
  }

  @override
  Future<bool> requestPermission() async => requestPermissionGranted;

  @override
  Future<String?> register() async {
    tokenRequests++;
    return token;
  }

  @override
  Stream<String> get onRegistered => tokenRefreshController.stream;

  @override
  Stream<PushNotificationMessage> get onMessageOpened =>
      openedController.stream;

  @override
  Stream<PushNotificationMessage> get onForegroundMessage =>
      foregroundController.stream;

  @override
  Future<PushNotificationMessage?> get initialMessage async => _initialMessage;

  Future<void> dispose() async {
    await tokenRefreshController.close();
    await openedController.close();
    await foregroundController.close();
  }
}

class _FakePushOptInPreferenceStore implements PushOptInPreferenceStore {
  final Map<String, bool> values = {};

  @override
  Future<bool?> readEnabled(String userId) async => values[userId];

  @override
  Future<void> writeEnabled(String userId, bool enabled) async {
    values[userId] = enabled;
  }
}
