import 'dart:io';

import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/design/arene_images.dart';
import 'package:arene_mobile/core/design/arene_colors.dart';
import 'package:arene_mobile/core/network/api_failure.dart';
import 'package:arene_mobile/core/network/token_store.dart';
import 'package:arene_mobile/features/auth/auth_session_provider.dart';
import 'package:arene_mobile/features/auth/data/auth_gateway.dart';
import 'package:arene_mobile/features/auth/data/identity_sign_in_gateway.dart';
import 'package:arene_mobile/features/auth/domain/auth_input.dart';
import 'package:arene_mobile/features/auth/domain/auth_session.dart';
import 'package:arene_mobile/features/auth/presentation/login_screen.dart';
import 'package:arene_mobile/features/auth/presentation/email_verification_screen.dart';
import 'package:arene_mobile/features/auth/presentation/login_challenge_screen.dart';
import 'package:arene_mobile/features/auth/presentation/signup_screen.dart';
import 'package:arene_mobile/features/home/presentation/home_page.dart';
import 'package:arene_mobile/features/notifications/push_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalise les téléphones locaux et les deux indicatifs sans plus', () {
    for (final phone in [
      '01 90 00 00 01',
      '+229 01 90 00 00 01',
      '229 01 90 00 00 01',
      '00229 01 90 00 00 01',
    ]) {
      expect(normalizeAuthPhone(phone), '+2290190000001');
      expect(isValidAuthPhone(phone), isTrue);
    }
    expect(isValidAuthPhone('téléphone'), isFalse);
  });

  test('l’URL API est HTTPS sauf hôte local en mode développement', () {
    expect(
      const ApiRuntimeConfig(baseUrl: 'https://api.arene.test/')
          .validatedBaseUrl(),
      'https://api.arene.test',
    );
    expect(
      const ApiRuntimeConfig(baseUrl: 'http://10.0.2.2:3000')
          .validatedBaseUrl(),
      'http://10.0.2.2:3000',
    );
    expect(
      () =>
          const ApiRuntimeConfig(baseUrl: 'http://api.arene.test')
              .validatedBaseUrl(),
      throwsA(isA<ApiFailure>()),
    );
  });

  testWidgets('les boutons de marque gardent logo et texte alignés', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final location in ['/connexion', '/inscription']) {
      final router = createAreneRouter(initialLocation: location);
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          child: AreneApp(router: router),
        ),
      );
      await tester.pumpAndSettle();

      final googleButton = tester.getRect(
        find.byKey(const ValueKey('brand-sign-in-google')),
      );
      final googleLogo = tester.getRect(
        find.byKey(const ValueKey('brand-sign-in-logo-google')),
      );
      final googleText = tester.getRect(
        find.byKey(const ValueKey('brand-sign-in-label-google')),
      );

      expect(googleButton.size, const Size(358, 52));
      expect(googleLogo.left, closeTo(googleButton.left + 20, 1));
      expect(googleLogo.size, const Size(24, 24));
      expect(googleText.center.dx, closeTo(googleButton.center.dx, 1));
      expect(
        find.byKey(const ValueKey('brand-sign-in-facebook')),
        facebookSignInEnabled ? findsOneWidget : findsNothing,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      router.dispose();
    }
  });

  testWidgets('les trois écrans d’authentification ont leurs goldens', (
    tester,
  ) async {
    await _loadFonts();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final (location, golden, extra) in [
      ('/lancement', 'goldens/lancement.png', null),
      ('/connexion', 'goldens/connexion.png', null),
      ('/inscription', 'goldens/inscription.png', null),
      (
        '/verification-email',
        'goldens/verification-email.png',
        'nova@example.com',
      ),
      (
        '/verification-connexion',
        'goldens/verification-connexion.png',
        const PendingLoginChallenge(
          challengeId: 'challenge-1',
          emailMasked: 'n***@example.com',
        ),
      ),
    ]) {
      final isVerification = location.startsWith('/verification-');
      final router = createAreneRouter(
        initialLocation: isVerification ? '/lancement' : location,
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          child: AreneApp(key: ValueKey(location), router: router),
        ),
      );
      if (isVerification) router.go(location, extra: extra);
      if (location == '/lancement') {
        await tester.runAsync(() async {
          await precacheImage(
            AssetImage(AreneImages.fonds.lancement),
            tester.element(find.byType(Scaffold)),
          );
        });
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile(golden));
    }
  });

  testWidgets('le lancement conduit aux formulaires', (tester) async {
    await _pumpApp(tester, '/lancement');

    await tester.tap(find.text('Commencer'));
    await tester.pumpAndSettle();
    expect(find.byType(SignupScreen), findsOneWidget);

    await tester.ensureVisible(find.text('Se connecter').last);
    await tester.tap(find.text('Se connecter').last);
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('une session enregistrée rouvre directement l’accueil', (
    tester,
  ) async {
    final tokens = _MemoryTokenStore()
      ..accessToken = 'access-token'
      ..refreshToken = 'refresh-token';
    await _pumpApp(
      tester,
      '/lancement',
      gateway: const _FakeAuthGateway(),
      tokenStore: tokens,
    );

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Commencer'), findsNothing);
  });

  testWidgets('sans session enregistrée, le lancement reste affiché', (
    tester,
  ) async {
    await _pumpApp(tester, '/lancement', gateway: const _FakeAuthGateway());

    expect(find.byType(HomePage), findsNothing);
    expect(find.text('Commencer'), findsOneWidget);
  });

  testWidgets('la connexion valide e-mail ou téléphone et mot de passe', (
    tester,
  ) async {
    await _pumpApp(tester, '/connexion', gateway: const _FakeAuthGateway());

    await tester.tap(find.text('Se connecter').last);
    await tester.pumpAndSettle();
    expect(find.text('Saisis un e-mail ou un numéro valide.'), findsOneWidget);
    expect(
      find.text('Le mot de passe doit contenir au moins 8 caractères.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'E-mail ou numéro de téléphone'),
      '+229 97000000',
    );
    await tester.enterText(find.byType(TextField).last, 'motdepasse1');
    await tester.tap(find.text('Se connecter').last);
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);
  });

  testWidgets('la connexion envoie le téléphone sous sa forme normalisée', (
    tester,
  ) async {
    final identifiers = <String>[];
    final gateway = _FakeAuthGateway(
      loginResult: const AuthFlowResult.cancelled(),
      onLogin: identifiers.add,
    );
    await _pumpApp(tester, '/connexion', gateway: gateway);

    for (final phone in [
      '01 90 00 00 01',
      '+229 01 90 00 00 01',
      '229 01 90 00 00 01',
      '00229 01 90 00 00 01',
    ]) {
      await tester.enterText(
        find.widgetWithText(TextField, 'E-mail ou numéro de téléphone'),
        phone,
      );
      await tester.enterText(find.byType(TextField).last, 'motdepasse1');
      await tester.tap(find.text('Se connecter').last);
      await tester.pumpAndSettle();
    }

    expect(identifiers, hasLength(4));
    expect(identifiers, everyElement('+2290190000001'));
  });

  testWidgets('l’inscription envoie le téléphone sous sa forme normalisée', (
    tester,
  ) async {
    String? registeredPhone;
    await _pumpApp(
      tester,
      '/inscription',
      gateway: _FakeAuthGateway(onRegister: (phone) => registeredPhone = phone),
    );

    await tester.enterText(find.byType(TextField).at(0), 'Nova');
    await tester.enterText(find.byType(TextField).at(1), 'nova@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'motdepasse1');
    await tester.enterText(
      find.byType(TextField).at(3),
      '00229 01 90 00 00 01',
    );
    await tester.tap(find.text('Créer mon compte'));
    await tester.pumpAndSettle();

    expect(registeredPhone, '+2290190000001');
    expect(find.byType(EmailVerificationScreen), findsOneWidget);
  });

  testWidgets('le lien du mot de passe oublié est blanc et non gras', (
    tester,
  ) async {
    await _pumpApp(tester, '/connexion', gateway: const _FakeAuthGateway());

    final button = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Mot de passe oublié ?'),
    );
    final style = button.style!;
    expect(style.foregroundColor!.resolve({}), AreneColors.ivory);
    expect(style.textStyle!.resolve({})!.fontWeight, FontWeight.normal);
  });

  testWidgets('la connexion exige la configuration API avant de réussir', (
    tester,
  ) async {
    await _pumpApp(tester, '/connexion');

    await tester.enterText(
      find.widgetWithText(TextField, 'E-mail ou numéro de téléphone'),
      'nova@example.com',
    );
    await tester.enterText(find.byType(TextField).last, 'motdepasse1');
    await tester.tap(find.text('Se connecter').last);
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsNothing);
    final session = ProviderScope.containerOf(
      tester.element(find.byType(LoginScreen)),
    ).read(authSessionProvider);
    expect(session.isLoading, isFalse);
    expect(session.errorMessage, contains('ARENE_API_BASE_URL'));
    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
    expect(find.textContaining('ARENE_API_BASE_URL'), findsNothing);
  });

  testWidgets('une connexion avec double vérification ouvre son défi', (
    tester,
  ) async {
    const challenge = PendingLoginChallenge(
      challengeId: 'challenge-1',
      emailMasked: 'n***@example.com',
    );
    await _pumpApp(
      tester,
      '/connexion',
      gateway: const _FakeAuthGateway(
        loginResult: AuthFlowResult.challenge(challenge),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'E-mail ou numéro de téléphone'),
      'nova@example.com',
    );
    await tester.enterText(find.byType(TextField).last, 'motdepasse1');
    await tester.tap(find.text('Se connecter').last);
    await tester.pumpAndSettle();

    expect(find.byType(LoginChallengeScreen), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });

  testWidgets('une connexion non vérifiée ouvre la vérification de l’e-mail', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      '/connexion',
      gateway: const _FakeAuthGateway(
        loginResult: AuthFlowResult.verificationRequired('nova@example.com'),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'E-mail ou numéro de téléphone'),
      'nova@example.com',
    );
    await tester.enterText(find.byType(TextField).last, 'motdepasse1');
    await tester.tap(find.text('Se connecter').last);
    await tester.pumpAndSettle();

    expect(find.byType(EmailVerificationScreen), findsOneWidget);
    expect(
      find.text('Un nouveau code vient de t’être envoyé.'),
      findsOneWidget,
    );
    expect(find.text('Renvoyer le code (60s)'), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });

  testWidgets('le renvoi d’un code démarre un délai de 60 secondes', (
    tester,
  ) async {
    await _pumpApp(
      tester,
      '/verification-email',
      gateway: const _FakeAuthGateway(),
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'E-mail'),
      'nova@example.com',
    );
    await tester.tap(find.text('Renvoyer le code'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Renvoyer le code (60s)'), findsOneWidget);
  });

  testWidgets('l’inscription exige e-mail et mot de passe valides', (
    tester,
  ) async {
    await _pumpApp(tester, '/inscription', gateway: const _FakeAuthGateway());

    await tester.tap(find.text('Créer mon compte'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Le pseudo doit contenir 3 à 24 lettres, chiffres, points ou tirets bas.',
      ),
      findsOneWidget,
    );
    expect(find.text('Saisis une adresse e-mail valide.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Nova');
    await tester.enterText(find.byType(TextField).at(1), 'nova@example.com');
    await tester.enterText(find.byType(TextField).at(2), 'motdepasse1');
    await tester.tap(find.text('Créer mon compte'));
    await tester.pumpAndSettle();
    expect(find.byType(EmailVerificationScreen), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });
}

Future<void> _pumpApp(
  WidgetTester tester,
  String location, {
  AuthGateway? gateway,
  TokenStore? tokenStore,
}) async {
  final router = createAreneRouter(initialLocation: location);
  addTearDown(router.dispose);
  final activeGateway = gateway;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        tokenStoreProvider.overrideWithValue(tokenStore ?? _MemoryTokenStore()),
        pushOptInPreferenceStoreProvider.overrideWithValue(
          _MemoryPushPreferenceStore(),
        ),
        pushMessagingGatewayProvider.overrideWithValue(_SilentPushGateway()),
        apiRuntimeConfigProvider.overrideWith(
          (ref) => ApiRuntimeConfig(
            baseUrl: activeGateway == null ? '' : 'https://api.arene.test',
          ),
        ),
        if (activeGateway != null)
          authGatewayProvider.overrideWith((ref) => activeGateway),
      ],
      child: AreneApp(router: router),
    ),
  );
  await tester.pumpAndSettle();
}

class _MemoryTokenStore implements TokenStore {
  String? accessToken;
  String? refreshToken;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clear() async {
    accessToken = null;
    refreshToken = null;
  }
}

class _MemoryPushPreferenceStore implements PushOptInPreferenceStore {
  final _values = <String, bool>{};

  @override
  Future<bool?> readEnabled(String userId) async => _values[userId];

  @override
  Future<void> writeEnabled(String userId, bool enabled) async =>
      _values[userId] = enabled;
}

/// Notifications refusées : les tests d'authentification ne touchent pas Firebase.
class _SilentPushGateway implements PushMessagingGateway {
  @override
  Future<bool> hasPermission() async => false;

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<String?> register() async => null;

  @override
  Stream<String> get onRegistered => const Stream.empty();

  @override
  Stream<PushNotificationMessage> get onMessageOpened => const Stream.empty();

  @override
  Stream<PushNotificationMessage> get onForegroundMessage =>
      const Stream.empty();

  @override
  Future<PushNotificationMessage?> get initialMessage async => null;
}

const _testUser = AuthenticatedUser(
  id: 'user-1',
  email: 'nova@example.com',
  pseudo: 'Nova',
  roles: ['membre'],
);

class _FakeAuthGateway implements AuthGateway {
  const _FakeAuthGateway({
    this.loginResult = const AuthFlowResult.authenticated(_testUser),
    this.onLogin,
    this.onRegister,
  });

  final AuthFlowResult loginResult;
  final void Function(String identifier)? onLogin;
  final void Function(String? phone)? onRegister;

  @override
  Future<AuthenticatedUser> currentUser() async => _testUser;

  @override
  Future<AuthFlowResult> login(String identifier, String password) async {
    onLogin?.call(identifier);
    return loginResult;
  }

  @override
  Future<void> logout() async {}

  @override
  Future<void> register({
    required String pseudo,
    required String email,
    required String password,
    String? phone,
  }) async {
    onRegister?.call(phone);
  }

  @override
  Future<void> resendVerificationCode(String email) async {}

  @override
  Future<AuthFlowResult> signInWithProvider(SocialProvider provider) async =>
      const AuthFlowResult.authenticated(_testUser);

  @override
  Future<AuthenticatedUser> verifyEmail(String email, String code) async =>
      _testUser;

  @override
  Future<AuthFlowResult> verifyLoginChallenge(
    String challengeId,
    String code,
  ) async => const AuthFlowResult.authenticated(_testUser);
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
