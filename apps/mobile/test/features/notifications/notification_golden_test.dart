import 'dart:io';

import 'package:arene_api_client/arene_api_client.dart';
import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/network/notification_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  testWidgets('notifications connectées à 390 × 844', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final router = createAreneRouter(initialLocation: '/notifications');
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notificationApiServiceProvider.overrideWith(
            (ref) async => const _GoldenNotificationApiService(),
          ),
        ],
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../../goldens/notifications.png'),
    );
  });
}

class _GoldenNotificationApiService implements NotificationApiService {
  const _GoldenNotificationApiService();

  @override
  Future<NotificationPageResponse> loadInbox({
    String? cursor,
    int limit = 20,
  }) async => NotificationPageResponse(
    items: [
      _notification(
        'verdict',
        NotificationResponseCategoryEnum.duelVerdict,
        'L’Heure du Verdict commence à 21 h',
        'Les résultats seront révélés ce soir.',
      ),
      _notification(
        'decisive',
        NotificationResponseCategoryEnum.decisiveVote,
        'Ta voix a été décisive dans le duel de Maya',
        'Merci d’avoir voté.',
        readAt: true,
      ),
      _notification(
        'badge',
        NotificationResponseCategoryEnum.badge,
        'Tu as gagné le badge Première victoire',
        'Cette distinction rejoint ton profil.',
        readAt: true,
      ),
      _notification(
        'challenge',
        NotificationResponseCategoryEnum.challenge,
        'Un nouveau défi t’attend dans ta communauté',
        'Découvre le défi du jour.',
      ),
      _notification(
        'follow',
        NotificationResponseCategoryEnum.follow,
        'Zenith_Officiel a commencé à te suivre',
        'Un nouveau membre te suit.',
        readAt: true,
      ),
      _notification(
        'comment',
        NotificationResponseCategoryEnum.comment,
        'Lina a commenté ta publication',
        'Une nouvelle réponse est disponible.',
        readAt: true,
      ),
      _notification(
        'live',
        NotificationResponseCategoryEnum.live,
        'Le duel de ce soir est en ligne',
        'La publication est prête à être regardée.',
        readAt: true,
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

  NotificationResponse _notification(
    String id,
    NotificationResponseCategoryEnum category,
    String title,
    String body, {
    bool readAt = false,
  }) => NotificationResponse(
    id: id,
    category: category,
    title: title,
    body: body,
    routeType: 'duel',
    routeId: id,
    createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    readAt: readAt ? DateTime.now() : null,
  );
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
