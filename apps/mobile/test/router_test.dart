import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/design/arene_palette.dart';
import 'package:arene_mobile/core/settings/theme_preference.dart';
import 'package:arene_mobile/features/duels/presentation/duels_page.dart';
import 'package:arene_mobile/features/duels/presentation/duel_feed.dart';
import 'package:arene_mobile/features/home/presentation/home_page.dart';
import 'package:arene_mobile/features/challenges/presentation/challenges_page.dart';
import 'package:arene_mobile/features/auth/presentation/launch_screen.dart';
import 'package:arene_mobile/features/duels/presentation/duel_card.dart';
import 'package:arene_mobile/features/profile/presentation/creator_profile_page.dart';
import 'package:arene_mobile/features/profile/presentation/profile_page.dart';
import 'package:arene_mobile/features/settings/presentation/settings_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/monde_essai.dart';

void main() {
  testWidgets('un duel du fil ouvre son écran plein écran', (tester) async {
    final router = createAreneRouter(initialLocation: '/accueil');
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Qui a livré la meilleure danse ?'));
    await tester.pumpAndSettle();

    expect(find.byType(DuelFeedScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('active-duel-dance')), findsOneWidget);
    expect(find.byType(DuelScreen), findsWidgets);
    expect(find.text('Duel en cours'), findsOneWidget);
    expect(find.text('12 418 votants · verdict à 21 h'), findsOneWidget);
  });

  testWidgets('la route du pronostic affiche son écran plein écran', (
    tester,
  ) async {
    final router = createAreneRouter(initialLocation: '/pronostic/dance');
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Qui va gagner ?'), findsOneWidget);
    // Le flair n'est jamais promis avant le verdict officiel, et aucun argent n'est en jeu.
    expect(
      find.text('Le flair éventuel sera confirmé après le verdict'),
      findsOneWidget,
    );
    expect(find.text('Aucun argent n’est en jeu'), findsOneWidget);
    expect(find.textContaining('+20 flair'), findsNothing);
  });

  testWidgets('le routeur ouvre chaque onglet et la page Publier', (
    tester,
  ) async {
    final router = createAreneRouter(initialLocation: '/accueil');
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onglet-Duels')));
    await tester.pumpAndSettle();
    expect(find.byType(DuelsPage), findsOneWidget);
    expect(find.byKey(const ValueKey('duels-page-view')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onglet-Défis')));
    await tester.pumpAndSettle();
    expect(find.byType(ChallengesPage), findsOneWidget);
    expect(find.text('Quêtes du jour'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onglet-Profil')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.text('MayaStyle'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onglet-Accueil')));
    await tester.pumpAndSettle();
    expect(find.byType(HomePage), findsOneWidget);

    await tester.tap(find.byTooltip('Publier'));
    await tester.pumpAndSettle();
    expect(find.text('Publier'), findsOneWidget);
  });

  testWidgets('la route de départ Lancement existe', (tester) async {
    final router = createAreneRouter();
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LaunchScreen), findsOneWidget);
    expect(find.text('Le réseau social où le public décide'), findsOneWidget);
  });

  testWidgets('un duel reste en thème Nuit si le choix général est Clair', (
    tester,
  ) async {
    final router = createAreneRouter(initialLocation: '/duel/dance');
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(
          themePreference: MemoryThemePreferenceStore(
            preference: AreneThemePreference.clair,
          ),
        ),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    final duel = find.byType(DuelPage);
    expect(duel, findsOneWidget);
    final duelContext = tester.element(duel);
    expect(Theme.of(duelContext).brightness, Brightness.dark);
    expect(Theme.of(duelContext).extension<ArenePalette>(), ArenePalette.nuit);
    final overlay = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find
          .ancestor(
            of: duel,
            matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>),
          )
          .first,
    );
    expect(overlay.value.statusBarIconBrightness, Brightness.light);
  });

  testWidgets('la route /duels reste sombre avec le thème clair général', (
    tester,
  ) async {
    final router = createAreneRouter(initialLocation: '/duels');
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(
          themePreference: MemoryThemePreferenceStore(
            preference: AreneThemePreference.clair,
          ),
        ),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    final page = find.byType(DuelsPage);
    expect(page, findsOneWidget);
    final pageContext = tester.element(page);
    expect(Theme.of(pageContext).brightness, Brightness.dark);
    expect(Theme.of(pageContext).extension<ArenePalette>(), ArenePalette.nuit);
  });

  testWidgets('le choix Apparence applique le thème immédiatement', (
    tester,
  ) async {
    final themePreference = MemoryThemePreferenceStore();
    final router = createAreneRouter(initialLocation: '/parametres');
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(themePreference: themePreference),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Apparence'));
    final appearanceScrollable = find.ancestor(
      of: find.text('Apparence'),
      matching: find.byType(Scrollable),
    );
    await tester.drag(appearanceScrollable, const Offset(0, -160));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apparence'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clair'));
    await tester.pumpAndSettle();

    expect(themePreference.preference, AreneThemePreference.clair);
    expect(
      Theme.of(tester.element(find.byType(SettingsPage))).brightness,
      Brightness.light,
    );
  });

  testWidgets('la route créateur affiche le profil demandé', (tester) async {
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
    expect(find.text('Profil créateur'), findsOneWidget);
    expect(find.text('Nova'), findsOneWidget);
  });
}
