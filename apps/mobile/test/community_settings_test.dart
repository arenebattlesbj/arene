import 'dart:io';

import 'package:arene_api_client/arene_api_client.dart';
import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/network/notification_api_service.dart';
import 'package:arene_mobile/core/settings/gift_sounds_preference.dart';
import 'package:arene_mobile/features/communities/presentation/community_pages.dart';
import 'package:arene_mobile/features/help/presentation/help_page.dart';
import 'package:arene_mobile/features/notifications/presentation/notifications_page.dart';
import 'package:arene_mobile/features/search/presentation/search_page.dart';
import 'package:arene_mobile/features/settings/presentation/settings_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  testWidgets('rejoindre puis quitter une communauté', (tester) async {
    await _pump(tester, const CommunitiesPage());
    await tester.tap(find.text('Découvrir'));
    await tester.pumpAndSettle();

    expect(find.text('Gaming'), findsOneWidget);
    await tester.tap(find.text('Rejoindre').first);
    await tester.pumpAndSettle();
    expect(find.text('Membre').first, findsOneWidget);

    await tester.tap(find.text('Membre').first);
    await tester.pumpAndSettle();
    expect(find.text('Rejoindre').first, findsOneWidget);
  });

  testWidgets('les camps hebdomadaires restent un seul choix', (tester) async {
    await _pump(tester, const CommunitiesPage());
    await tester.tap(find.text('Rejoindre ce camp').first);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('community-row-afrobeats')),
        matching: find.text('Membre'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Rejoindre ce camp'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('community-row-afrobeats')),
        matching: find.text('Rejoindre ce camp'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('community-row-zinli')),
        matching: find.text('Membre'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('les camps hebdomadaires restent un seul choix', (tester) async {
    await _pump(tester, const CommunitiesPage());
    await tester.tap(find.text('Rejoindre ce camp').first);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('community-row-afrobeats')),
        matching: find.text('Membre'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Rejoindre ce camp'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('community-row-afrobeats')),
        matching: find.text('Rejoindre ce camp'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('community-row-zinli')),
        matching: find.text('Membre'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('suivre puis ne plus suivre un membre', (tester) async {
    await _pump(tester, const FollowersPage());
    expect(find.text('Suivi').first, findsOneWidget);

    await tester.tap(find.text('Suivi').first);
    await tester.pumpAndSettle();
    expect(find.text('Suivre').first, findsOneWidget);

    await tester.tap(find.text('Suivre').first);
    await tester.pumpAndSettle();
    expect(find.text('Suivi').first, findsOneWidget);
  });

  testWidgets('un signalement exige un motif avant de pouvoir envoyer', (
    tester,
  ) async {
    await _pump(tester, const HelpPage());
    await tester.tap(find.text('Signaler un contenu'));
    await tester.pumpAndSettle();

    var sendButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Envoyer'),
    );
    expect(sendButton.onPressed, isNull);

    await tester.tap(find.text('Harcèlement'));
    await tester.pumpAndSettle();
    sendButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Envoyer'),
    );
    expect(sendButton.onPressed, isNotNull);

    await tester.tap(find.widgetWithText(FilledButton, 'Envoyer'));
    await tester.pumpAndSettle();
    expect(find.text('Signalement envoyé'), findsOneWidget);
  });

  testWidgets('se déconnecter demande confirmation', (tester) async {
    await _pump(tester, const SettingsPage());
    await tester.ensureVisible(find.text('Se déconnecter'));
    await tester.tap(find.text('Se déconnecter').first);
    await tester.pumpAndSettle();

    expect(find.text('Se déconnecter ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Se déconnecter ?'), findsNothing);
  });

  testWidgets('la confidentialité des votes est privée par défaut', (
    tester,
  ) async {
    await _pump(tester, const SettingsPage());
    await tester.tap(find.text('Confidentialité'));
    await tester.pumpAndSettle();
    expect(find.text('Personne'), findsOneWidget);
  });

  testWidgets('le réglage des cris est partagé et enregistré', (tester) async {
    await _setViewport(tester);
    final preferenceStore = _MemoryGiftSoundsPreferenceStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          giftSoundsPreferenceStoreProvider.overrideWithValue(preferenceStore),
        ],
        child: MaterialApp(theme: areneTheme(), home: const SettingsPage()),
      ),
    );
    await tester.pumpAndSettle();

    final switchTile = find.ancestor(
      of: find.text('Cris des cadeaux'),
      matching: find.byType(SwitchListTile),
    );
    expect(tester.widget<SwitchListTile>(switchTile).value, isTrue);
    await tester.tap(switchTile);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(switchTile).value, isFalse);
    expect(preferenceStore.enabled, isFalse);
  });

  testWidgets('la confidentialité des votes est privée par défaut', (
    tester,
  ) async {
    await _pump(tester, const SettingsPage());
    await tester.tap(find.text('Confidentialité'));
    await tester.pumpAndSettle();
    expect(find.text('Personne'), findsOneWidget);
  });

  testWidgets('la loupe et la cloche ouvrent leurs écrans', (tester) async {
    final router = createAreneRouter(initialLocation: '/accueil');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [_notificationServiceOverride],
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Rechercher'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchPage), findsOneWidget);

    router.go('/accueil');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Notifications'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);
  });

  testWidgets('les six nouveaux écrans ont leurs goldens 390 × 844', (
    tester,
  ) async {
    await _setViewport(tester);
    final pages = <(String, String)>[
      ('/communautes', 'goldens/communautes.png'),
      ('/abonnes', 'goldens/abonnes.png'),
      ('/notifications', 'goldens/notifications.png'),
      ('/recherche', 'goldens/recherche.png'),
      ('/parametres', 'goldens/parametres.png'),
      ('/aide', 'goldens/centre-aide.png'),
    ];

    for (final (path, golden) in pages) {
      final router = createAreneRouter(initialLocation: path);
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            _notificationServiceOverride,
            giftSoundsPreferenceStoreProvider.overrideWithValue(
              _MemoryGiftSoundsPreferenceStore(),
            ),
          ],
          child: AreneApp(router: router),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile(golden));
      await tester.pumpWidget(const SizedBox());
      router.dispose();
    }
  });
}

final _notificationServiceOverride = notificationApiServiceProvider
    .overrideWith((ref) async => _TestNotificationApiService());

class _TestNotificationApiService implements NotificationApiService {
  @override
  Future<NotificationPageResponse> loadInbox({
    String? cursor,
    int limit = 20,
  }) async => NotificationPageResponse(
    items: [
      _notification(
        id: 'verdict',
        category: NotificationResponseCategoryEnum.duelVerdict,
        title: 'L’Heure du Verdict commence à 21 h',
        body: 'Les résultats seront révélés ce soir.',
      ),
      _notification(
        id: 'decisive',
        category: NotificationResponseCategoryEnum.decisiveVote,
        title: 'Ta voix a été décisive dans le duel de Maya',
        body: 'Merci d’avoir voté.',
        readAt: DateTime.now(),
      ),
      _notification(
        id: 'badge',
        category: NotificationResponseCategoryEnum.badge,
        title: 'Tu as gagné le badge Première victoire',
        body: 'Cette distinction rejoint ton profil.',
        readAt: DateTime.now(),
      ),
      _notification(
        id: 'challenge',
        category: NotificationResponseCategoryEnum.challenge,
        title: 'Un nouveau défi t’attend dans ta communauté',
        body: 'Découvre le défi du jour.',
      ),
      _notification(
        id: 'follow',
        category: NotificationResponseCategoryEnum.follow,
        title: 'Zenith_Officiel a commencé à te suivre',
        body: 'Un nouveau membre te suit.',
        readAt: DateTime.now(),
      ),
      _notification(
        id: 'comment',
        category: NotificationResponseCategoryEnum.comment,
        title: 'Lina a commenté ta publication',
        body: 'Une nouvelle réponse est disponible.',
        readAt: DateTime.now(),
      ),
      _notification(
        id: 'live',
        category: NotificationResponseCategoryEnum.live,
        title: 'Le duel de ce soir est en ligne',
        body: 'La publication est prête à être regardée.',
        readAt: DateTime.now(),
      ),
    ],
    nextCursor: cursor == null ? 'next' : null,
  );

  @override
  Future<void> markRead(String id) async {}

  @override
  Future<void> markAllRead() async {}

  @override
  Future<List<NotificationPushPreference>> loadPreferences() async => const [
    NotificationPushPreference(category: 'duel_verdict', pushEnabled: true),
    NotificationPushPreference(category: 'decisive_vote', pushEnabled: true),
    NotificationPushPreference(category: 'badge', pushEnabled: true),
    NotificationPushPreference(category: 'challenge', pushEnabled: true),
    NotificationPushPreference(category: 'follow', pushEnabled: true),
    NotificationPushPreference(category: 'comment', pushEnabled: true),
    NotificationPushPreference(category: 'live', pushEnabled: true),
    NotificationPushPreference(category: 'moderation', pushEnabled: true),
  ];

  @override
  Future<void> setPreference({
    required String category,
    required bool pushEnabled,
  }) async {}

  NotificationResponse _notification({
    required String id,
    required NotificationResponseCategoryEnum category,
    required String title,
    required String body,
    DateTime? readAt,
  }) => NotificationResponse(
    id: id,
    category: category,
    title: title,
    body: body,
    routeType: 'duel',
    routeId: id,
    createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    readAt: readAt,
  );
}

Future<void> _pump(WidgetTester tester, Widget page) async {
  await _setViewport(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        giftSoundsPreferenceStoreProvider.overrideWithValue(
          _MemoryGiftSoundsPreferenceStore(),
        ),
      ],
      child: MaterialApp(theme: areneTheme(), home: page),
    ),
  );
  await tester.pumpAndSettle();
}

class _MemoryGiftSoundsPreferenceStore implements GiftSoundsPreferenceStore {
  bool? enabled = true;

  @override
  Future<bool?> readEnabled() async => enabled;

  @override
  Future<void> writeEnabled(bool value) async {
    enabled = value;
  }
}

Future<void> _setViewport(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Poppins')
    ..addFont(rootBundle.load('assets/fonts/Poppins-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Medium.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-SemiBold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-Bold.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Poppins-ExtraBold.ttf'));
  await loader.load();

  final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
  final iconFont = File(
    '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  final bytes = iconFont.readAsBytesSync();
  final iconData = ByteData.view(
    bytes.buffer,
    bytes.offsetInBytes,
    bytes.lengthInBytes,
  );
  await (FontLoader('MaterialIcons')..addFont(Future.value(iconData))).load();
}
