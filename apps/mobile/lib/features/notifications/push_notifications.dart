import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/api_failure.dart';
import '../../core/network/notification_api_service.dart';

final pushMessagingGatewayProvider = Provider<PushMessagingGateway>(
  (ref) => FirebasePushMessagingGateway(),
);

final pushRegistrationProvider =
    NotifierProvider<PushRegistrationController, PushRegistrationState>(
      PushRegistrationController.new,
    );

final pushOptInPreferenceStoreProvider = Provider<PushOptInPreferenceStore>(
  (ref) => SharedPreferencesPushOptInPreferenceStore(SharedPreferencesAsync()),
);

abstract interface class PushOptInPreferenceStore {
  Future<bool?> readEnabled(String userId);
  Future<void> writeEnabled(String userId, bool enabled);
}

class SharedPreferencesPushOptInPreferenceStore
    implements PushOptInPreferenceStore {
  const SharedPreferencesPushOptInPreferenceStore(this.preferences);

  final SharedPreferencesAsync preferences;

  String _key(String userId) => 'push_notifications_enabled_$userId';

  @override
  Future<bool?> readEnabled(String userId) => preferences.getBool(_key(userId));

  @override
  Future<void> writeEnabled(String userId, bool enabled) =>
      preferences.setBool(_key(userId), enabled);
}

abstract interface class PushMessagingGateway {
  Future<bool> hasPermission();
  Future<bool> requestPermission();
  Future<String?> register();
  Stream<String> get onRegistered;
  Stream<PushNotificationMessage> get onMessageOpened;
  Stream<PushNotificationMessage> get onForegroundMessage;
  Future<PushNotificationMessage?> get initialMessage;
}

class PushNotificationMessage {
  const PushNotificationMessage(this.data);

  final Map<String, Object?> data;
}

class FirebasePushMessagingGateway implements PushMessagingGateway {
  FirebasePushMessagingGateway([FirebaseMessaging? messaging])
    : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  @override
  Future<bool> hasPermission() async {
    await _messaging.setAutoInitEnabled(true);
    final settings = await _messaging.getNotificationSettings();
    return _isAllowed(settings.authorizationStatus);
  }

  @override
  Future<bool> requestPermission() async {
    await _messaging.setAutoInitEnabled(true);
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    return _isAllowed(settings.authorizationStatus);
  }

  @override
  Future<String?> register() async {
    await _messaging.setAutoInitEnabled(true);
    final registration = _messaging.onRegistered.first.timeout(
      const Duration(seconds: 20),
      onTimeout: () =>
          throw TimeoutException('Le jeton de notification n’a pas été reçu.'),
    );
    await _messaging.register();
    return registration;
  }

  @override
  Stream<String> get onRegistered => _messaging.onRegistered;

  @override
  Stream<PushNotificationMessage> get onMessageOpened => FirebaseMessaging
      .onMessageOpenedApp
      .map((message) => PushNotificationMessage(message.data));

  @override
  Stream<PushNotificationMessage> get onForegroundMessage => FirebaseMessaging
      .onMessage
      .map((message) => PushNotificationMessage(message.data));

  @override
  Future<PushNotificationMessage?> get initialMessage async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : PushNotificationMessage(message.data);
  }

  static bool _isAllowed(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized ||
      status == AuthorizationStatus.provisional;
}

class PushRegistrationState {
  const PushRegistrationState({
    this.isEnabled = false,
    this.isBusy = false,
    this.permissionDenied = false,
    this.errorMessage,
  });

  final bool isEnabled;
  final bool isBusy;
  final bool permissionDenied;
  final String? errorMessage;
}

class PushRegistrationController extends Notifier<PushRegistrationState> {
  String? _userId;
  StreamSubscription<String>? _tokenSubscription;

  @override
  PushRegistrationState build() {
    ref.onDispose(() => unawaited(_tokenSubscription?.cancel()));
    return const PushRegistrationState();
  }

  Future<void> syncAuthenticatedUser(String? userId) async {
    if (_userId != userId) {
      await _tokenSubscription?.cancel();
      _tokenSubscription = null;
      state = const PushRegistrationState();
    }
    _userId = userId;
    if (userId == null) {
      return;
    }
    if (state.isBusy) return;
    try {
      if (await ref
              .read(pushOptInPreferenceStoreProvider)
              .readEnabled(userId) ==
          false) {
        state = const PushRegistrationState();
        return;
      }
      final messaging = ref.read(pushMessagingGatewayProvider);
      if (!await messaging.hasPermission()) {
        if (!await messaging.requestPermission()) {
          state = const PushRegistrationState(
            permissionDenied: true,
            errorMessage:
                'Les notifications ne sont pas autorisées sur ce téléphone.',
          );
          return;
        }
      }
    } on FirebaseException catch (error) {
      _reportNotificationError(error);
      state = PushRegistrationState(
        errorMessage: 'Impossible de vérifier les notifications. Réessaie.',
      );
      return;
    } on PlatformException catch (error) {
      _reportNotificationError(error);
      state = PushRegistrationState(
        errorMessage: 'Impossible de vérifier les notifications. Réessaie.',
      );
    } on MissingPluginException catch (error) {
      _reportNotificationError(error);
      state = PushRegistrationState(
        errorMessage: 'Les notifications sont indisponibles. Réessaie.',
      );
      return;
    }
    await _registerCurrentToken(userId);
  }

  Future<void> enableForUser(String userId) async {
    if (state.isBusy) return;
    _userId = userId;
    state = const PushRegistrationState(isBusy: true);
    try {
      final messaging = ref.read(pushMessagingGatewayProvider);
      if (!await messaging.requestPermission()) {
        state = const PushRegistrationState(
          permissionDenied: true,
          errorMessage: 'Autorisation refusée. Tu peux l’activer dans les paramètres du téléphone.',
        );
        return;
      }
      await ref
          .read(pushOptInPreferenceStoreProvider)
          .writeEnabled(userId, true);
      final token = await messaging.register();
      if (token == null || token.trim().isEmpty) {
        state = const PushRegistrationState(
          errorMessage: 'Le téléphone n’a pas fourni de jeton de notification.',
        );
        return;
      }
      await _registerToken(userId, token);
      _listenForTokenRefresh(userId, messaging);
      state = const PushRegistrationState(isEnabled: true);
    } on ApiFailure catch (failure) {
      state = PushRegistrationState(errorMessage: areneErrorMessage(failure));
    } on FirebaseException catch (error) {
      _reportNotificationError(error);
      state = PushRegistrationState(
        errorMessage: 'Impossible d’activer les notifications. Réessaie.',
      );
    } on PlatformException catch (error) {
      _reportNotificationError(error);
      state = PushRegistrationState(
        errorMessage: 'Impossible d’activer les notifications. Réessaie.',
      );
    } on MissingPluginException catch (error) {
      _reportNotificationError(error);
      state = PushRegistrationState(
        errorMessage: 'Les notifications sont indisponibles. Réessaie.',
      );
    }
  }

  Future<void> disableForUser(String userId) async {
    if (state.isBusy) return;
    final wasEnabled = state.isEnabled;
    state = const PushRegistrationState(isBusy: true);
    try {
      await ref
          .read(pushOptInPreferenceStoreProvider)
          .writeEnabled(userId, false);
      await (await ref.read(notificationPushTokenServiceProvider.future))
          .unregisterPushToken();
      await _tokenSubscription?.cancel();
      _tokenSubscription = null;
      _userId = userId;
      state = const PushRegistrationState();
    } on ApiFailure catch (failure) {
      try {
        await ref
            .read(pushOptInPreferenceStoreProvider)
            .writeEnabled(userId, wasEnabled);
      } on PlatformException catch (error) {
        _reportNotificationError(error);
        state = PushRegistrationState(
          isEnabled: wasEnabled,
          errorMessage: 'Impossible d’enregistrer ce choix. Réessaie.',
        );
        return;
      }
      state = PushRegistrationState(
        isEnabled: wasEnabled,
        errorMessage: areneErrorMessage(failure),
      );
    } on PlatformException catch (error) {
      _reportNotificationError(error);
      state = PushRegistrationState(
        isEnabled: wasEnabled,
        errorMessage: 'Impossible d’enregistrer ce choix. Réessaie.',
      );
    } on MissingPluginException catch (error) {
      _reportNotificationError(error);
      state = PushRegistrationState(
        isEnabled: wasEnabled,
        errorMessage: 'Les notifications sont indisponibles. Réessaie.',
      );
    }
  }

  Future<void> _registerCurrentToken(String userId) async {
    if (state.isBusy) return;
    state = const PushRegistrationState(isBusy: true);
    try {
      final messaging = ref.read(pushMessagingGatewayProvider);
      final token = await messaging.register();
      if (token == null || token.trim().isEmpty) {
        state = const PushRegistrationState(
          errorMessage: 'Le téléphone n’a pas fourni de jeton de notification.',
        );
        return;
      }
      await _registerToken(userId, token);
      _listenForTokenRefresh(userId, messaging);
      state = const PushRegistrationState(isEnabled: true);
    } on ApiFailure catch (failure) {
      state = PushRegistrationState(errorMessage: areneErrorMessage(failure));
    } on FirebaseException catch (error) {
      _reportNotificationError(error);
      state = PushRegistrationState(
        errorMessage: 'Impossible d’activer les notifications. Réessaie.',
      );
    } on PlatformException catch (error) {
      _reportNotificationError(error);
      state = PushRegistrationState(
        errorMessage: 'Impossible d’activer les notifications. Réessaie.',
      );
    }
  }

  Future<void> _registerToken(String userId, String token) async {
    if (_userId != userId) return;
    await (await ref.read(notificationPushTokenServiceProvider.future))
        .registerPushToken(token);
  }

  void _listenForTokenRefresh(String userId, PushMessagingGateway messaging) {
    if (_tokenSubscription != null) return;
    _tokenSubscription = messaging.onRegistered.listen(
      (token) {
        unawaited(_refreshToken(userId, token));
      },
      onError: (Object error, StackTrace stackTrace) {
        _reportNotificationError(error, stackTrace);
        state = PushRegistrationState(
          isEnabled: state.isEnabled,
          errorMessage: 'Impossible d’activer les notifications. Réessaie.',
        );
      },
    );
  }

  Future<void> _refreshToken(String userId, String token) async {
    if (_userId != userId || token.trim().isEmpty) return;
    try {
      await _registerToken(userId, token);
      state = const PushRegistrationState(isEnabled: true);
    } on ApiFailure catch (failure) {
      state = PushRegistrationState(errorMessage: areneErrorMessage(failure));
    }
  }

  void _reportNotificationError(Object error, [StackTrace? stackTrace]) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace ?? StackTrace.current,
        library: 'notifications',
      ),
    );
  }
}

class PushNotificationCoordinator {
  PushNotificationCoordinator({
    required this.messaging,
    required this.onOpen,
    required this.onForegroundMessage,
  });

  final PushMessagingGateway messaging;
  final void Function(String destination) onOpen;
  final void Function() onForegroundMessage;
  StreamSubscription<PushNotificationMessage>? _openSubscription;
  StreamSubscription<PushNotificationMessage>? _foregroundSubscription;

  Future<void> start() async {
    _openSubscription = messaging.onMessageOpened.listen(
      _open,
      onError: _report,
    );
    _foregroundSubscription = messaging.onForegroundMessage.listen(
      (_) => onForegroundMessage(),
      onError: _report,
    );
    final message = await messaging.initialMessage;
    if (message != null) _open(message);
  }

  Future<void> dispose() async {
    await _openSubscription?.cancel();
    await _foregroundSubscription?.cancel();
  }

  void _open(PushNotificationMessage message) {
    final routeType = message.data['routeType'];
    final routeId = message.data['routeId'];
    if (routeType is! String || routeId is! String) return;
    final destination = notificationDestinationForPush(
      routeType: routeType,
      routeId: routeId,
    );
    if (destination != null) onOpen(destination);
  }

  void _report(Object error, StackTrace stackTrace) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stackTrace,
        library: 'notifications push',
      ),
    );
  }
}

String? notificationDestinationForPush({
  required String routeType,
  required String routeId,
}) {
  if (routeType == 'challenge') return '/defis';
  if (routeType == 'creator_challenge') return '/defis-createurs';
  if (routeType == 'challenge_results' && routeId.isNotEmpty) {
    return '/defis/vote/${Uri.encodeComponent(routeId)}';
  }
  if (routeId.isEmpty) return null;
  if (routeType == 'moderation') {
    final separator = routeId.indexOf(':');
    if (separator <= 0 ||
        routeId.substring(0, separator) != 'post' ||
        separator == routeId.length - 1) {
      return null;
    }
    return '/publication-refusee/${Uri.encodeComponent(routeId.substring(separator + 1))}';
  }
  if (routeId.contains('/')) return null;
  return switch (routeType) {
    'duel' => '/duel/${Uri.encodeComponent(routeId)}',
    'profile' => '/createur/${Uri.encodeComponent(routeId)}',
    'post' => '/publication/${Uri.encodeComponent(routeId)}',
    'story' => '/stories/${Uri.encodeComponent(routeId)}',
    'battle' => '/direct/${Uri.encodeComponent(routeId)}',
    'ceremony' => '/ceremonie/${Uri.encodeComponent(routeId)}',
    'verdict_today' => '/verdict',
    _ => null,
  };
}
