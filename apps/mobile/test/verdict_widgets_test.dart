import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/design/arene_colors.dart';
import 'package:arene_mobile/core/design/camp_palette.dart';
import 'package:arene_mobile/core/widgets/badge_earned_overlay.dart';
import 'package:arene_mobile/features/verdict/presentation/ceremony_page.dart';
import 'package:arene_mobile/features/verdict/presentation/decisive_voice_page.dart';
import 'package:arene_mobile/features/verdict/presentation/verdict_hour_page.dart';
import 'package:arene_mobile/features/verdict/domain/official_verdict.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/monde_essai.dart';

void main() {
  testWidgets('le bouton de l’accueil ouvre l’Heure du Verdict', (
    tester,
  ) async {
    final router = createAreneRouter(initialLocation: '/accueil');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(verdicts: VerdictsEssai()),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Voir les détails'));
    await tester.tap(find.text('Voir les détails'));
    await tester.pumpAndSettle();

    expect(find.byType(VerdictHourPage), findsOneWidget);
    expect(find.text('Mes duels du jour'), findsOneWidget);
  });

  testWidgets(
    'garder le doigt sur un candidat l’éclaire, le flair vient du serveur',
    (tester) async {
      await _pumpCeremony(tester);
      await tester.pump(const Duration(seconds: 4));
      final gesture = await tester.startGesture(const Offset(600, 300));
      await tester.pump();
      final halo = find.byKey(const ValueKey('ceremony-finger-halo'));
      expect(halo, findsOneWidget);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.widget<AnimatedScale>(halo).scale, greaterThan(1));
      final haloContainer = tester.widget<Container>(
        find.descendant(of: halo, matching: find.byType(Container)),
      );
      final haloGradient =
          (haloContainer.decoration! as BoxDecoration).gradient!
              as RadialGradient;
      expect(
        haloGradient.colors.first,
        CampPalette.colorFor(
          'lagoon',
          fallback: AreneColors.campB,
        ).withValues(alpha: .48),
      );
      await tester.pump(const Duration(seconds: 12));

      expect(find.textContaining('+40 flair'), findsNothing);
      await tester.pump();
      expect(find.text('Ton flair actuel · 120'), findsOneWidget);
      await gesture.up();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('le halo éclate en or si le favori gagne', (tester) async {
    await _pumpCeremony(tester);
    await tester.pump(const Duration(seconds: 4));
    final gesture = await tester.startGesture(const Offset(600, 300));
    await tester.pump();
    await tester.pump(const Duration(seconds: 8));

    final halo = find.byKey(const ValueKey('ceremony-finger-halo-burst'));
    expect(halo, findsOneWidget);
    final haloGradient =
        (tester.widget<Container>(halo).decoration! as BoxDecoration).gradient!
            as RadialGradient;
    expect(haloGradient.colors.first, AreneColors.gold.withValues(alpha: .72));
    await gesture.up();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('le halo s’éteint avec le message si le favori perd', (
    tester,
  ) async {
    await _pumpCeremony(tester);
    await tester.pump(const Duration(seconds: 4));
    final gesture = await tester.startGesture(const Offset(100, 300));
    await tester.pump();
    await tester.pump(const Duration(seconds: 8));

    final halo = find.byKey(const ValueKey('ceremony-finger-halo-fade'));
    expect(halo, findsOneWidget);
    final haloGradient =
        (tester.widget<Container>(halo).decoration! as BoxDecoration).gradient!
            as RadialGradient;
    expect(
      haloGradient.colors.first,
      CampPalette.colorFor(
        'electric_blue',
        fallback: AreneColors.campA,
      ).withValues(alpha: .72),
    );
    expect(find.text('Merci d’avoir fait vibrer l’arène'), findsOneWidget);
    await gesture.up();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('sans doigt posé, aucun halo ni message de fair-play', (
    tester,
  ) async {
    await _pumpCeremony(tester);
    await tester.pump(const Duration(seconds: 13));

    expect(
      find.byKey(const ValueKey('ceremony-finger-halo-burst')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('ceremony-finger-halo-fade')),
      findsNothing,
    );
    expect(find.text('Merci d’avoir fait vibrer l’arène'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('le bouton Continuer conduit à la voix décisive', (tester) async {
    final router = createAreneRouter(initialLocation: '/ceremonie/dance');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(verdicts: VerdictsEssai()),
        child: AreneApp(router: router),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 16));
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();

    expect(find.byType(DecisiveVoicePage), findsOneWidget);
    expect(
      find.textContaining('Il a manqué 214 voix à Zenith.'),
      findsOneWidget,
    );
    expect(find.text('La tienne a tenu.'), findsOneWidget);
  });

  testWidgets('la voix décisive affiche le flair gagné et le compteur profil', (
    tester,
  ) async {
    final router = createAreneRouter(initialLocation: '/voix-decisive/dance');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(
          verdicts: VerdictsEssai(predictionCorrect: true, flairEarned: 20),
        ),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Il a manqué 214 voix à Zenith.'), findsOneWidget);
    expect(find.text('La tienne a tenu.'), findsOneWidget);
    expect(find.text('+20 flair'), findsOneWidget);
    expect(find.text('Tu as 4 voix décisives sur ton profil'), findsOneWidget);
    expect(find.text('Partager sur WhatsApp'), findsOneWidget);
  });

  testWidgets('le partage ouvre la feuille Android avec le texte attendu', (
    tester,
  ) async {
    const channel = MethodChannel('dev.fluttercommunity.plus/share');
    final sharedTexts = <String?>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'share');
          sharedTexts.add((call.arguments as Map)['text'] as String?);
          return 'shared';
        });
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null),
    );
    final router = createAreneRouter(initialLocation: '/voix-decisive/dance');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(verdicts: VerdictsEssai()),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Partager sur WhatsApp'));
    await tester.pump();

    expect(sharedTexts, ['Ma voix a tenu pour Nova sur Arène !']);
  });

  testWidgets('un badge gagné s’anime puis ouvre Mes badges', (tester) async {
    final router = createAreneRouter(initialLocation: '/voix-decisive/dance');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(
          verdicts: VerdictsEssai(
            badgesEarned: const [
              VerdictEarnedBadge(
                code: 'voter-decisive-voice',
                family: 'voter',
                name: 'Voix décisive',
              ),
            ],
          ),
        ),
        child: AreneApp(router: router),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(BadgeEarnedOverlay), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Voir mes badges'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Voir mes badges'));
    await tester.pumpAndSettle();

    expect(find.text('Mes badges'), findsOneWidget);
    expect(find.byKey(const ValueKey('badge-Voix décisive')), findsOneWidget);
  });

  testWidgets('sans voix décisive, le contenu de cet écran est masqué', (
    tester,
  ) async {
    final router = createAreneRouter(initialLocation: '/voix-decisive/dance');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(verdicts: VerdictsEssai(isDecisiveVoter: false)),
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Cette voix ne donne pas accès à cet écran.'),
      findsOneWidget,
    );
    expect(find.textContaining('Il a manqué'), findsNothing);
    expect(find.text('Partager sur WhatsApp'), findsNothing);
  });

  testWidgets('une voix non décisive conduit à l’Heure du Verdict', (
    tester,
  ) async {
    final router = createAreneRouter(initialLocation: '/ceremonie/dance');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(verdicts: VerdictsEssai(isDecisiveVoter: false)),
        child: AreneApp(router: router),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(seconds: 16));
    await tester.tap(find.text('Continuer'));
    await tester.pumpAndSettle();

    expect(find.byType(VerdictHourPage), findsOneWidget);
    expect(find.byType(DecisiveVoicePage), findsNothing);
  });

  testWidgets(
    'le résultat reste caché jusqu’à la clé de révélation temps réel',
    (tester) async {
      final repository = VerdictsEssai(serverRevealed: false);
      await tester.pumpWidget(
        ProviderScope(
          overrides: mondeEssai(verdicts: repository),
          child: const MaterialApp(
            home: CeremonyPage(duelId: 'dance', startDelay: Duration.zero),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 11));
      expect(find.text('Zenith'), findsOneWidget);
      expect(find.text('NOVA'), findsNothing);

      repository.revealForCeremony('dance');
      await tester.pump();
      expect(find.text('NOVA'), findsOneWidget);
      expect(find.text('Il a manqué 214 voix à Zenith'), findsOneWidget);
    },
  );

  testWidgets(
    'attend la confirmation serveur avant de router une voix décisive',
    (tester) async {
      final repository = VerdictsEssai(
        serverRevealed: false,
        realtimeIsDecisiveVoter: null,
      );
      final router = createAreneRouter(initialLocation: '/ceremonie/dance');
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: mondeEssai(verdicts: repository),
          child: AreneApp(router: router),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Quel talent fera vibrer l’arène ?'), findsOneWidget);

      repository.revealForCeremony('dance');
      await tester.pumpAndSettle();
      expect(find.text('Il a manqué 214 voix à Zenith'), findsOneWidget);
      await tester.tap(find.text('Continuer'));
      await tester.pumpAndSettle();

      expect(find.byType(DecisiveVoicePage), findsOneWidget);
    },
  );

  testWidgets(
    'relit le verdict au serveur si l’événement temps réel est manqué',
    (tester) async {
      final repository = VerdictsEssai(serverRevealed: false);
      await tester.pumpWidget(
        ProviderScope(
          overrides: mondeEssai(
            verdicts: repository,
            verdictClock: () => DateTime.utc(2026, 11, 5, 21),
          ),
          child: const MaterialApp(home: CeremonyPage(duelId: 'dance')),
        ),
      );
      await tester.pump();
      await tester.pump();
      repository.serverRevealed = true;
      await tester.pump(const Duration(seconds: 1));

      expect(find.text('NOVA'), findsOneWidget);
      expect(find.text('Il a manqué 214 voix à Zenith'), findsOneWidget);
    },
  );

  testWidgets('les animations réduites affichent directement le résultat', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: mondeEssai(verdicts: VerdictsEssai()),
        child: MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: const CeremonyPage(
              duelId: 'dance',
              startDelay: Duration.zero,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('Il a manqué 214 voix à Zenith'), findsOneWidget);
    expect(find.text('Continuer'), findsOneWidget);
    expect(find.textContaining('+40 flair'), findsNothing);
  });
}

Future<void> _pumpCeremony(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: mondeEssai(verdicts: VerdictsEssai()),
      child: const MaterialApp(
        home: CeremonyPage(duelId: 'dance', startDelay: Duration.zero),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1));
}
