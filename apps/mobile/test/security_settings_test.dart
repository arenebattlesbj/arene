import 'dart:io';

import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/features/profile/presentation/creator_profile_page.dart';
import 'package:arene_mobile/features/profile/presentation/creator_feature_pages.dart';
import 'package:arene_mobile/features/settings/presentation/security_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/monde_essai.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  testWidgets('la sécurité du compte est annoncée sans ouvrir la page', (
    tester,
  ) async {
    final router = createAreneRouter(initialLocation: '/parametres');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Compte et sécurité'));
    await tester.pumpAndSettle();

    expect(find.byType(AccountSecurityPage), findsNothing);
    expect(find.text('Bientôt'), findsOneWidget);
  });

  testWidgets('les changements de sécurité restent indisponibles', (
    tester,
  ) async {
    await _setViewport(tester);
    final router = createAreneRouter(initialLocation: '/parametres');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: AreneApp(router: router),
      ),
    );
    router.push('/securite', extra: false);
    await tester.pumpAndSettle();

    expect(find.text('Connexion sociale'), findsOneWidget);
    expect(
      find.text('Les réglages de sécurité de ton compte arrivent bientôt.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Changer').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Changement d’e-mail : bientôt disponible.'),
      findsOneWidget,
    );
  });

  testWidgets('la sécurité du compte a son golden 390 × 844', (tester) async {
    await _setViewport(tester);
    final router = createAreneRouter(initialLocation: '/securite');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/securite.png'),
    );
  });

  testWidgets('changer l’e-mail ne modifie pas les données affichées', (
    tester,
  ) async {
    await _setViewport(tester);
    final router = createAreneRouter(initialLocation: '/securite');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Changer').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Changement d’e-mail : bientôt disponible.'),
      findsOneWidget,
    );
    expect(find.text('maya@example.com'), findsOneWidget);
  });

  testWidgets(
    'la double vérification et les alertes ne simulent pas d’action',
    (tester) async {
      final router = createAreneRouter(initialLocation: '/securite');
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: mondeEssai(),
          child: AreneApp(router: router),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byType(SwitchListTile),
        120,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        tester
            .widget<SwitchListTile>(find.byType(SwitchListTile).first)
            .onChanged,
        isNull,
      );

      await tester.scrollUntilVisible(
        find.text('Les alertes de sécurité apparaîtront ici.'),
        120,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        find.text('Les alertes de sécurité apparaîtront ici.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('la demande de vérification a son golden et son formulaire', (
    tester,
  ) async {
    await _setViewport(tester);
    final router = createAreneRouter(initialLocation: '/verification-createur');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Nous ne demandons et ne conservons aucune pièce d’identité dans l’application.',
      ),
      findsOneWidget,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/verification-createur.png'),
    );
  });

  testWidgets('un créateur vérifié peut ouvrir le formulaire de défi', (
    tester,
  ) async {
    final router = createAreneRouter(initialLocation: '/createur/nova');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CreatorProfilePage), findsOneWidget);
    expect(find.text('Défier'), findsOneWidget);
    await tester.tap(find.text('Défier'));
    await tester.pumpAndSettle();
    expect(find.byType(CreatorChallengeCreatePage), findsOneWidget);
    expect(find.text('Défier un créateur'), findsOneWidget);
    expect(find.byType(CreatorVerificationPage), findsNothing);
  });

  testWidgets('le motif de refus est présenté au créateur', (tester) async {
    final router = createAreneRouter(initialLocation: '/parametres');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: AreneApp(router: router),
      ),
    );
    router.push(
      '/verification-createur?reason=Liens%20publics%20insuffisants',
      extra: CreatorVerificationStatus.rejected,
    );
    await tester.pumpAndSettle();

    expect(find.text('Demande refusée'), findsOneWidget);
    expect(
      find.text('Demande refusée : Liens publics insuffisants'),
      findsOneWidget,
    );
  });

  testWidgets('le formulaire indique que la demande n’est pas envoyée', (
    tester,
  ) async {
    final router = createAreneRouter(initialLocation: '/verification-createur');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('La vérification des créateurs arrivera bientôt.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField).at(0), 'https://exemple.bj');
    await tester.enterText(find.byType(TextField).at(1), '12000');
    await tester.enterText(find.byType(TextField).at(2), 'Créatrice de danse.');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Envoyer ma demande'),
      160,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Envoyer ma demande'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Demande non envoyée : cette fonction n’est pas encore disponible.',
      ),
      findsOneWidget,
    );
  });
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
