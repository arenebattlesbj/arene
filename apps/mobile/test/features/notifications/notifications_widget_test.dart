import 'package:arene_api_client/arene_api_client.dart';
import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/network/api_failure.dart';
import 'package:arene_mobile/core/network/notification_api_service.dart';
import 'package:arene_mobile/features/notifications/presentation/notifications_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('affiche l’erreur et permet de recharger la boîte', (
    tester,
  ) async {
    final service = _FakeNotificationApiService(failFirstInboxRequest: true);
    await _pumpNotifications(tester, service);
    await tester.pumpAndSettle();

    expect(find.text('Connexion interrompue.'), findsOneWidget);
    expect(find.text('Tu n’as pas encore de notification.'), findsNothing);

    await tester.tap(find.text('Réessayer').first);
    await tester.pumpAndSettle();
    expect(find.text('Notification de test'), findsOneWidget);
  });

  testWidgets('explique quand l’URL API est absente', (tester) async {
    final router = createAreneRouter(initialLocation: '/notifications');
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(child: AreneApp(router: router)));
    await tester.pumpAndSettle();

    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
    expect(find.textContaining('ARENE_API_BASE_URL'), findsNothing);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  testWidgets('enregistre une préférence et relit sa valeur serveur', (
    tester,
  ) async {
    final service = _FakeNotificationApiService();
    await _pumpNotifications(tester, service);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Préférences de notifications'));
    await tester.pumpAndSettle();
    final switchFinder = find.ancestor(
      of: find.text('future_category'),
      matching: find.byType(SwitchListTile),
    );
    expect(tester.widget<SwitchListTile>(switchFinder).value, isFalse);

    await tester.tap(switchFinder);
    await tester.pumpAndSettle();

    expect(service.preferenceUpdates, 1);
    expect(tester.widget<SwitchListTile>(switchFinder).value, isTrue);
  });

  testWidgets('marque toute la boîte lue après confirmation', (tester) async {
    final service = _FakeNotificationApiService();
    await _pumpNotifications(tester, service);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Tout marquer comme lu'));
    await tester.pumpAndSettle();

    expect(service.markAllReadCalls, 1);
    expect(find.byTooltip('Tout marquer comme lu'), findsNothing);
  });

  testWidgets('garde une boîte vide distincte d’une erreur réseau', (
    tester,
  ) async {
    final service = _FakeNotificationApiService(items: const []);
    await _pumpNotifications(tester, service);
    await tester.pumpAndSettle();

    expect(find.text('Rien de neuf pour l’instant.'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets('ne navigue pas vers une destination inconnue', (tester) async {
    final service = _FakeNotificationApiService(routeType: 'unknown');
    await _pumpNotifications(tester, service);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Notification de test'));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsPage), findsOneWidget);
    expect(
      find.text('Cette destination n’est pas disponible.'),
      findsOneWidget,
    );
  });

  testWidgets('ouvre le motif reçu pour une publication refusée', (
    tester,
  ) async {
    final service = _FakeNotificationApiService(
      routeType: 'moderation',
      routeId: 'post:post-1',
      notificationBody: "Ta publication n'a pas été acceptée : Le texte ne respecte pas les règles.",
    );
    await _pumpNotifications(tester, service);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Notification de test'));
    await tester.pumpAndSettle();

    expect(find.text('Pourquoi ma publication a été refusée'), findsOneWidget);
    expect(find.text('Le texte ne respecte pas les règles.'), findsOneWidget);
    await tester.tap(find.text('Publier autre chose'));
    await tester.pumpAndSettle();
    expect(find.text('Créer une publication'), findsOneWidget);
  });
}

Future<void> _pumpNotifications(
  WidgetTester tester,
  _FakeNotificationApiService service,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final router = createAreneRouter(initialLocation: '/notifications');
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        notificationApiServiceProvider.overrideWith((ref) async => service),
      ],
      child: AreneApp(router: router),
    ),
  );
}

class _FakeNotificationApiService implements NotificationApiService {
  _FakeNotificationApiService({
    this.items,
    this.failFirstInboxRequest = false,
    this.routeType = 'duel',
    this.routeId = 'target-1',
    this.notificationBody = 'Contenu reçu du serveur.',
  });

  final List<NotificationResponse>? items;
  final bool failFirstInboxRequest;
  final String routeType;
  final String routeId;
  final String notificationBody;
  var _inboxRequestCount = 0;
  var _pushEnabled = false;
  var preferenceUpdates = 0;
  var markAllReadCalls = 0;

  @override
  Future<NotificationPageResponse> loadInbox({
    String? cursor,
    int limit = 20,
    String filter = 'all',
  }) async {
    _inboxRequestCount++;
    if (failFirstInboxRequest && _inboxRequestCount == 1) {
      throw const ApiFailure('Connexion interrompue.');
    }
    final loadedItems = items;
    return NotificationPageResponse(
      items:
          loadedItems ??
          [
            NotificationResponse(
              id: 'notice-1',
              category: NotificationResponseCategoryEnum.duelVerdict,
              title: 'Notification de test',
              body: notificationBody,
              routeType: routeType,
              routeId: routeId,
              createdAt: DateTime.now(),
              readAt: null,
              sourceUserName: null,
              sourceAvatarUrl: null,
            ),
          ],
      nextCursor: null,
    );
  }

  @override
  Future<int> loadUnreadCount() async =>
      (items ?? const <NotificationResponse>[])
          .where((notification) => notification.readAt == null)
          .length;

  @override
  Future<void> markRead(String id) async {}

  @override
  Future<void> markAllRead() async {
    markAllReadCalls++;
  }

  @override
  Future<List<NotificationPushPreference>> loadPreferences() async => [
    NotificationPushPreference(
      category: 'future_category',
      pushEnabled: _pushEnabled,
    ),
  ];

  @override
  Future<void> setPreference({
    required String category,
    required bool pushEnabled,
  }) async {
    preferenceUpdates++;
    _pushEnabled = pushEnabled;
  }
}
