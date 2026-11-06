import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/settings/gift_sounds_preference.dart';
import 'package:arene_mobile/core/settings/theme_preference.dart';
import 'package:arene_mobile/features/auth/auth_session_provider.dart';
import 'package:arene_mobile/features/auth/domain/auth_session.dart';
import 'package:arene_mobile/features/settings/presentation/settings_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('les réglages du compte sont accessibles depuis les paramètres', (
    tester,
  ) async {
    final controller = _TestAuthSessionController();
    final router = _router();
    addTearDown(router.dispose);

    _setViewport(tester);
    await tester.pumpWidget(_app(router, controller));
    await tester.pumpAndSettle();

    expect(find.text('Compte et sécurité'), findsOneWidget);
    expect(find.text('Confidentialité'), findsOneWidget);
    expect(find.text('Économie de données'), findsOneWidget);
  });

  testWidgets('enregistre le choix d’apparence', (tester) async {
    final controller = _TestAuthSessionController();
    final store = _TestThemePreferenceStore();
    final router = _router();
    addTearDown(router.dispose);

    _setViewport(tester);
    await tester.pumpWidget(_app(router, controller, themeStore: store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Apparence'));
    await tester.pumpAndSettle();
    expect(find.text('Sombre'), findsOneWidget);
    expect(find.text('Clair'), findsOneWidget);
    expect(find.text('Comme le téléphone'), findsOneWidget);
    await tester.tap(find.text('Clair'));
    await tester.pumpAndSettle();

    expect(store.preference, AreneThemePreference.clair);
  });

  testWidgets('déconnecte la session après confirmation', (tester) async {
    final controller = _TestAuthSessionController();
    final router = _router();
    addTearDown(router.dispose);

    _setViewport(tester);
    await tester.pumpWidget(_app(router, controller));
    await tester.pumpAndSettle();
    await _confirmSignOut(tester);

    expect(controller.logoutCalled, isTrue);
    expect(find.text('Commencer'), findsOneWidget);
  });

  testWidgets('signale un échec de révocation après avoir déconnecté', (
    tester,
  ) async {
    final controller = _TestAuthSessionController(
      errorMessage: 'Serveur inaccessible.',
    );
    final router = _router();
    addTearDown(router.dispose);

    _setViewport(tester);
    await tester.pumpWidget(_app(router, controller));
    await tester.pumpAndSettle();
    await _confirmSignOut(tester);

    expect(controller.logoutCalled, isTrue);
    expect(find.text('Commencer'), findsOneWidget);
    expect(
      find.text('La déconnexion n’a pas abouti. Réessaie.'),
      findsOneWidget,
    );
  });
}

Future<void> _confirmSignOut(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Se déconnecter'),
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.text('Se déconnecter').first);
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Se déconnecter'));
  await tester.pumpAndSettle();
}

Widget _app(
  GoRouter router,
  _TestAuthSessionController controller, {
  ThemePreferenceStore? themeStore,
}) => ProviderScope(
  overrides: [
    authSessionProvider.overrideWith(() => controller),
    giftSoundsPreferenceStoreProvider.overrideWithValue(
      _TestGiftSoundsPreferenceStore(),
    ),
    themePreferenceStoreProvider.overrideWithValue(
      themeStore ?? _TestThemePreferenceStore(),
    ),
  ],
  child: MaterialApp.router(theme: areneTheme(), routerConfig: router),
);

GoRouter _router() => GoRouter(
  initialLocation: '/parametres',
  routes: [
    GoRoute(
      path: '/parametres',
      builder: (context, state) => const SettingsPage(),
    ),
    GoRoute(
      path: '/connexion',
      builder: (context, state) =>
          const Scaffold(body: Center(child: Text('Connexion'))),
    ),
    GoRoute(
      path: '/lancement',
      builder: (context, state) =>
          const Scaffold(body: Center(child: Text('Commencer'))),
    ),
  ],
);

class _TestAuthSessionController extends AuthSessionController {
  _TestAuthSessionController({this.errorMessage});

  final String? errorMessage;
  var logoutCalled = false;

  @override
  AuthSessionState build() => const AuthSessionState(
    user: AuthenticatedUser(
      id: 'user-test',
      email: 'test@arene.local',
      pseudo: 'Test',
      roles: ['membre'],
    ),
  );

  @override
  Future<void> logout() async {
    logoutCalled = true;
    state = AuthSessionState(errorMessage: errorMessage);
  }
}

class _TestGiftSoundsPreferenceStore implements GiftSoundsPreferenceStore {
  @override
  Future<bool?> readEnabled() async => true;

  @override
  Future<void> writeEnabled(bool enabled) async {}
}

class _TestThemePreferenceStore implements ThemePreferenceStore {
  AreneThemePreference? preference = AreneThemePreference.nuit;

  @override
  Future<AreneThemePreference?> readPreference() async => preference;

  @override
  Future<void> writePreference(AreneThemePreference preference) async {
    this.preference = preference;
  }
}

void _setViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}
