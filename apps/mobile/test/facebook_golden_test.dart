import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/design/arene_images.dart';
import 'package:arene_mobile/core/settings/theme_preference.dart';
import 'package:arene_mobile/features/auth/data/identity_sign_in_gateway.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/monde_essai.dart';
import 'support/polices.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(chargerPolicesArene);

  testWidgets('la connexion Facebook apparaît seulement si elle est activée', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final router = createAreneRouter(initialLocation: '/connexion');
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

    final facebookButton = find.byKey(const ValueKey('brand-sign-in-facebook'));
    expect(
      facebookButton,
      facebookSignInEnabled ? findsOneWidget : findsNothing,
    );
    expect(
      Theme.of(tester.element(find.byType(Scaffold))).brightness,
      Brightness.dark,
    );

    if (!facebookSignInEnabled) return;
    await tester.runAsync(() async {
      final context = tester.element(find.byType(Scaffold));
      for (final image in [
        AreneImages.logo,
        AreneImages.googleBrand,
        AreneImages.facebookBrand,
      ]) {
        await precacheImage(AssetImage(image), context);
      }
    });
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/connexion-facebook.png'),
    );
  });
}
