import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/design/arene_theme.dart';
import '../core/settings/theme_preference.dart';
import '../features/auth/auth_session_provider.dart';
import '../features/notifications/notifications_provider.dart';
import '../features/notifications/push_notifications.dart';
import 'router.dart';

class AreneApp extends ConsumerStatefulWidget {
  const AreneApp({super.key, this.router});

  final GoRouter? router;

  @override
  ConsumerState<AreneApp> createState() => _AreneAppState();
}

class _AreneAppState extends ConsumerState<AreneApp> {
  late final GoRouter _router = widget.router ?? createAreneRouter();
  late final bool _ownsRouter = widget.router == null;
  PushNotificationCoordinator? _pushCoordinator;

  @override
  void initState() {
    super.initState();
    if (Firebase.apps.isNotEmpty) {
      _pushCoordinator = PushNotificationCoordinator(
        messaging: FirebasePushMessagingGateway(),
        onOpen: (destination) => _router.go(destination),
        onForegroundMessage: () {
          ref.invalidate(notificationInboxProvider);
          ref.invalidate(notificationUnreadCountProvider);
        },
      );
      unawaited(
        _pushCoordinator!.start().catchError((Object error, StackTrace stack) {
          FlutterError.reportError(
            FlutterErrorDetails(
              exception: error,
              stack: stack,
              library: 'notifications push',
            ),
          );
        }),
      );
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(authSessionProvider.notifier).restore());
    });
  }

  @override
  void dispose() {
    unawaited(_pushCoordinator?.dispose());
    if (_ownsRouter) _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themePreference = ref.watch(themePreferenceProvider);
    ref.listen(authSessionProvider, (previous, next) {
      final previousUserId = previous?.user?.id;
      final userId = next.user?.id;
      // Session retrouvée au démarrage : on quitte l'écran de lancement.
      if (previousUserId == null &&
          userId != null &&
          _router.routerDelegate.currentConfiguration.uri.path ==
              '/lancement') {
        _router.go('/accueil');
      }
      if (previousUserId != userId) {
        unawaited(
          ref
              .read(pushRegistrationProvider.notifier)
              .syncAuthenticatedUser(userId),
        );
      }
    });
    return MaterialApp.router(
      title: 'Arène',
      debugShowCheckedModeBanner: false,
      theme: areneThemeClair(),
      darkTheme: areneThemeNuit(),
      themeMode: themePreference.asData?.value.themeMode ?? ThemeMode.dark,
      routerConfig: _router,
    );
  }
}
