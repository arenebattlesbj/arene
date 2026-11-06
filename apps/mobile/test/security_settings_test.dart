import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/features/help/presentation/help_page.dart';
import 'package:arene_mobile/features/profile/presentation/creator_profile_page.dart';
import 'package:arene_mobile/features/profile/presentation/creator_feature_pages.dart';
import 'package:arene_mobile/features/settings/presentation/account_preferences_page.dart';
import 'package:arene_mobile/features/settings/presentation/security_pages.dart';
import 'package:arene_mobile/core/settings/theme_preference.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/monde_essai.dart';
import 'support/polices.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(chargerPolicesArene);

  testWidgets('les paramètres ouvrent la sécurité du compte', (tester) async {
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

    expect(find.byType(AccountSecurityPage), findsOneWidget);
    expect(find.text('maya@example.com'), findsOneWidget);
  });

  testWidgets('les changements de sécurité ouvrent leur formulaire', (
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
    await tester.tap(find.text('Changer').first);
    await tester.pumpAndSettle();
    expect(find.text('Changer d’e-mail'), findsOneWidget);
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

  testWidgets('le changement d’e-mail demande les nouvelles coordonnées', (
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
    expect(find.text('Changer d’e-mail'), findsOneWidget);
    expect(find.text('maya@example.com'), findsOneWidget);
  });

  testWidgets(
    'la double vérification est interactive et les alertes sont chargées',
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
        isNotNull,
      );

      await tester.scrollUntilVisible(
        find.text('Aucune alerte de sécurité récente.'),
        120,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Aucune alerte de sécurité récente.'), findsOneWidget);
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

  for (final (suffix, preference) in [
    ('', AreneThemePreference.nuit),
    ('-clair', AreneThemePreference.clair),
  ]) {
    for (final screen in [
      'changer-email',
      'appareils',
      'confidentialite',
      'economie-donnees',
      'contacter',
      'supprimer-compte',
    ]) {
      testWidgets('golden $screen $suffix à 390 × 844', (tester) async {
        await _setViewport(tester);
        final page = switch (screen) {
          'confidentialite' => const AccountPreferencesPage(),
          'economie-donnees' => const AccountPreferencesPage(
            dataSaverOnly: true,
          ),
          'contacter' => const HelpPage(),
          _ => const AccountSecurityPage(),
        };
        await _pumpGoldenPage(tester, page, preference);
        await _prepareGoldenScreen(tester, screen);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/$screen$suffix.png'),
        );
      });
    }
  }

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

Future<void> _pumpGoldenPage(
  WidgetTester tester,
  Widget page,
  AreneThemePreference preference,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [networkClientEssai()],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: preference == AreneThemePreference.clair
            ? areneThemeClair()
            : areneThemeNuit(),
        home: page,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _prepareGoldenScreen(WidgetTester tester, String screen) async {
  switch (screen) {
    case 'changer-email':
      await tester.tap(find.text('Changer').first);
      break;
    case 'appareils':
      await _scrollToText(tester, 'Appareils connectés');
      break;
    case 'contacter':
      await _scrollToText(tester, 'Nous contacter');
      await tester.tap(find.text('Nous contacter'));
      break;
    case 'supprimer-compte':
      final deleteButton = find.text('Supprimer mon compte');
      final pageScroll = find.byType(Scrollable).first;
      await tester.scrollUntilVisible(
        deleteButton,
        120,
        scrollable: pageScroll,
      );
      await tester.drag(pageScroll, const Offset(0, -100));
      await tester.pumpAndSettle();
      await tester.tap(deleteButton);
      break;
  }
  await tester.pumpAndSettle();
}

Future<void> _scrollToText(WidgetTester tester, String text) async {
  final target = find.text(text);
  final scrollable = find
      .ancestor(of: target, matching: find.byType(Scrollable))
      .first;
  await tester.scrollUntilVisible(target, 120, scrollable: scrollable);
  await tester.drag(scrollable, const Offset(0, -100));
  await tester.pumpAndSettle();
}
