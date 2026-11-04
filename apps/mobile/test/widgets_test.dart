import 'package:arene_mobile/core/design/arene_colors.dart';
import 'package:arene_mobile/core/design/arene_palette.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/design/tokens.dart';
import 'package:arene_mobile/core/widgets/arene_bottom_bar.dart';
import 'package:arene_mobile/core/widgets/camp_button.dart';
import 'package:arene_mobile/core/widgets/neon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('NeonButton déclenche son action', (tester) async {
    var pressed = false;
    await tester.pumpWidget(
      MaterialApp(
        theme: areneTheme(),
        home: Scaffold(
          body: NeonButton(label: 'Commencer', onPressed: () => pressed = true),
        ),
      ),
    );

    await tester.tap(find.text('Commencer'));
    expect(pressed, isTrue);
  });

  testWidgets(
    'AreneBottomBar affiche ses cinq onglets et colore le sélectionné',
    (tester) async {
      int? selected;
      var publishPressed = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: areneTheme(),
          home: Scaffold(
            bottomNavigationBar: AreneBottomBar(
              currentIndex: 1,
              onDestinationSelected: (index) => selected = index,
              onPublish: () => publishPressed = true,
            ),
          ),
        ),
      );

      expect(find.text('Accueil'), findsOneWidget);
      expect(find.text('Duels'), findsOneWidget);
      expect(find.text('Défis'), findsOneWidget);
      expect(find.text('Profil'), findsOneWidget);
      expect(find.byTooltip('Publier'), findsOneWidget);
      expect(find.byIcon(Icons.sports_mma_outlined), findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.size == const Size.square(AreneTokens.iconSize),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Icon>(find.byIcon(Icons.local_fire_department_outlined))
            .color,
        ArenePalette.nuit.secondaryText,
      );
      expect(
        tester.widget<Icon>(find.byIcon(Icons.home_outlined)).color,
        ArenePalette.nuit.secondaryText,
      );
      final publishButton = tester.widget<IconButton>(find.byType(IconButton));
      expect(publishButton.style?.shape?.resolve({}), const CircleBorder());
      expect(
        publishButton.style?.fixedSize?.resolve({}),
        const Size.square(56),
      );

      await tester.tap(find.text('Défis'));
      expect(selected, 2);
      await tester.tap(find.byTooltip('Publier'));
      expect(publishPressed, isTrue);
    },
  );

  testWidgets('AreneBottomBar affiche 9+ puis retire le compteur', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: areneTheme(),
        home: Scaffold(
          bottomNavigationBar: AreneBottomBar(
            currentIndex: 0,
            homeNewCount: 10,
            onDestinationSelected: (_) {},
            onPublish: () {},
          ),
        ),
      ),
    );

    expect(find.text('9+'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: areneTheme(),
        home: Scaffold(
          bottomNavigationBar: AreneBottomBar(
            currentIndex: 0,
            homeNewCount: 0,
            onDestinationSelected: (_) {},
            onPublish: () {},
          ),
        ),
      ),
    );
    expect(find.text('9+'), findsNothing);
    semantics.dispose();
  });

  testWidgets('CampButton nomme le créateur sur la couleur de son camp', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: areneTheme(),
        home: Scaffold(
          body: CampButton(
            creatorName: 'Nova',
            camp: AreneCamp.b,
            onPressed: () {},
          ),
        ),
      ),
    );

    expect(find.text('Voter pour Nova'), findsOneWidget);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.style?.backgroundColor?.resolve({}), AreneColors.campB);
  });
}
