import 'dart:io';

import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/network/api_failure.dart';
import 'package:arene_mobile/features/auth/auth_session_provider.dart';
import 'package:arene_mobile/features/auth/data/password_recovery_gateway.dart';
import 'package:arene_mobile/features/auth/presentation/login_screen.dart';
import 'package:arene_mobile/features/auth/presentation/password_recovery_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  setUpAll(_loadFonts);

  testWidgets('ouvre la récupération depuis le lien de connexion', (
    tester,
  ) async {
    final gateway = _FakePasswordRecoveryGateway();
    final router = _router();
    addTearDown(router.dispose);

    await _pump(tester, router, gateway);
    await tester.tap(find.text('Mot de passe oublié ?'));
    await tester.pumpAndSettle();

    expect(find.byType(PasswordRecoveryScreen), findsOneWidget);
    await expectLater(
      find.byKey(const ValueKey('password-recovery-screen')),
      matchesGoldenFile('goldens/password-recovery.png'),
    );
  });

  testWidgets('valide l’adresse et suit le parcours jusqu’à la connexion', (
    tester,
  ) async {
    final gateway = _FakePasswordRecoveryGateway();
    final router = _router(initialLocation: '/mot-de-passe-oublie');
    addTearDown(router.dispose);

    await _pump(tester, router, gateway);
    await tester.tap(find.text('Envoyer le code'));
    await tester.pumpAndSettle();
    expect(find.text('Saisis une adresse e-mail valide.'), findsOneWidget);
    expect(gateway.requestedEmails, isEmpty);

    await tester.enterText(
      find.widgetWithText(TextField, 'Adresse e-mail'),
      'nova@example.com',
    );
    await tester.tap(find.text('Envoyer le code'));
    await tester.pumpAndSettle();

    expect(gateway.requestedEmails, ['nova@example.com']);
    expect(
      find.textContaining('Si un compte vérifié avec mot de passe utilise'),
      findsOneWidget,
    );
    expect(
      find.textContaining('que le service e-mail est disponible'),
      findsOneWidget,
    );
    expect(find.textContaining('nova@example.com'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Code reçu par e-mail'),
      '482915',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Nouveau mot de passe'),
      'nouveau-secret-123',
    );
    await tester.tap(find.text('Changer le mot de passe'));
    await tester.pumpAndSettle();

    expect(gateway.resetRequests, [
      ('nova@example.com', '482915', 'nouveau-secret-123'),
    ]);
    expect(
      find.textContaining('Ton mot de passe a été changé.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Retour à la connexion'));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('affiche l’échec de demande sans passer à la saisie du code', (
    tester,
  ) async {
    final gateway = _FakePasswordRecoveryGateway(
      requestError: const ApiFailure('Serveur inaccessible.'),
    );
    final router = _router(initialLocation: '/mot-de-passe-oublie');
    addTearDown(router.dispose);

    await _pump(tester, router, gateway);
    await tester.enterText(
      find.widgetWithText(TextField, 'Adresse e-mail'),
      'nova@example.com',
    );
    await tester.tap(find.text('Envoyer le code'));
    await tester.pumpAndSettle();

    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
    expect(find.text('Code reçu par e-mail'), findsNothing);
  });
}

Future<void> _pump(
  WidgetTester tester,
  GoRouter router,
  PasswordRecoveryGateway gateway,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        apiRuntimeConfigProvider.overrideWithValue(
          const ApiRuntimeConfig(baseUrl: 'https://api.arene.test'),
        ),
        passwordRecoveryGatewayProvider.overrideWithValue(gateway),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: areneTheme(),
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

GoRouter _router({String initialLocation = '/connexion'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: '/connexion',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/mot-de-passe-oublie',
      builder: (context, state) => const RepaintBoundary(
        key: ValueKey('password-recovery-screen'),
        child: PasswordRecoveryScreen(),
      ),
    ),
  ],
);

class _FakePasswordRecoveryGateway implements PasswordRecoveryGateway {
  _FakePasswordRecoveryGateway({this.requestError});

  final ApiFailure? requestError;
  final requestedEmails = <String>[];
  final resetRequests = <(String, String, String)>[];

  @override
  Future<void> requestCode(String email) async {
    requestedEmails.add(email);
    if (requestError case final error?) throw error;
  }

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    resetRequests.add((email, code, newPassword));
  }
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
