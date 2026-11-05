import 'dart:async';
import 'dart:io';

import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/design/arene_images.dart';
import 'package:arene_mobile/core/design/arene_palette.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/settings/theme_preference.dart';
import 'package:arene_mobile/core/widgets/arene_bottom_bar.dart';
import 'package:arene_mobile/core/widgets/arene_logo.dart';
import 'package:arene_mobile/features/verdict/presentation/ceremony_page.dart';
import 'package:arene_mobile/features/verdict/presentation/decisive_voice_page.dart';
import 'package:arene_mobile/features/verdict/presentation/verdict_hour_page.dart';
import 'package:arene_mobile/core/widgets/badge_earned_overlay.dart';
import 'package:arene_mobile/features/verdict/domain/official_verdict.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/monde_essai.dart';
import 'support/polices.dart';

void main() {
  testWidgets('l’Heure du Verdict avant 21 h à 390 × 844', (tester) async {
    await chargerPolicesArene();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await _pumpRoute(
      tester,
      '/verdict',
      now: DateTime.utc(2026, 11, 5, 19),
      dayRevealed: false,
      themePreference: MemoryThemePreferenceStore(
        preference: AreneThemePreference.clair,
      ),
    );
    await tester.pumpAndSettle();
    await _precache(tester, AreneImages.logo, find.byType(AreneLogo));
    await _precache(
      tester,
      AreneImages.coupes.heureDuVerdict,
      find.byType(VerdictHourPage),
    );
    expect(find.byType(VerdictHourPage), findsOneWidget);
    expect(find.byType(AreneLogo), findsOneWidget);
    expect(
      Theme.of(tester.element(find.byType(VerdictHourPage)))
          .extension<ArenePalette>()
          ?.background,
      ArenePalette.nuit.background,
    );
    expect(
      Theme.of(tester.element(find.byType(AreneBottomBar)))
          .extension<ArenePalette>()
          ?.background,
      ArenePalette.nuit.background,
    );
    _expectFontSize(tester, 'L’Heure du Verdict', 22);
    _expectFontSize(tester, 'Mes duels du jour', 22);
    _expectFontSize(tester, 'Danse', 13);
    expect(find.text('Révélation dans 01:00:00'), findsOneWidget);
    expect(
      find.text('Tu avais vu juste 2 fois sur 3 · +40 flair'),
      findsNothing,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/verdict-heure-avant.png'),
    );
  });

  testWidgets('l’Heure du Verdict après 21 h à 390 × 844', (tester) async {
    await chargerPolicesArene();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await _pumpRoute(
      tester,
      '/verdict',
      now: DateTime.utc(2026, 11, 5, 20),
      dayRevealed: true,
    );
    await tester.pumpAndSettle();
    await _precache(tester, AreneImages.logo, find.byType(AreneLogo));
    await _precache(
      tester,
      AreneImages.coupes.heureDuVerdict,
      find.byType(VerdictHourPage),
    );
    expect(find.byType(VerdictHourPage), findsOneWidget);
    expect(find.text('21 h'), findsOneWidget);
    expect(find.text('Révélation dans 01:00:00'), findsNothing);
    expect(
      find.text('Tu avais vu juste 2 fois sur 3 · +40 flair'),
      findsOneWidget,
    );
    expect(find.text('Zenith vs Nova'), findsOneWidget);
    expect(find.text('Nova'), findsWidgets);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/verdict-heure-apres.png'),
    );
  });

  testWidgets('cérémonie et voix décisive à 390 × 844', (tester) async {
    await chargerPolicesArene();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final previousHttpClientProvider = debugNetworkImageHttpClientProvider;
    debugNetworkImageHttpClientProvider = _ceremonyHttpClient;
    try {
      await _pumpCeremony(tester);
      await _precache(
        tester,
        AreneImages.fonds.ceremonie,
        find.byType(CeremonyPage),
      );
      await _precacheCeremonyPhotos(tester);
      _expectFontSize(tester, 'La cérémonie', 22);
      _expectFontSize(tester, 'Quel talent fera vibrer l’arène ?', 18);
      _expectFontSize(tester, 'Les Étoiles', 13);
      expect(find.text('Zenith'), findsOneWidget);
      expect(find.text('Nova'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/ceremonie-nomines.png'),
      );

      await tester.pump(const Duration(seconds: 5));
      _expectFontSize(tester, 'Garde le doigt sur ton favori', 26);
      final gesture = await tester.startGesture(const Offset(290, 600));
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.byKey(const ValueKey('ceremony-finger-halo')),
        findsOneWidget,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/ceremonie-ombre.png'),
      );
      await gesture.up();
      await tester.pump();

      await _pumpCeremony(tester);
      await _precache(
        tester,
        AreneImages.fonds.ceremonie,
        find.byType(CeremonyPage),
      );
      await _precacheCeremonyPhotos(tester);
      await tester.pump(const Duration(seconds: 13));
      _expectFontSize(tester, 'NOVA', 64);
      _expectFontSize(tester, 'Il a manqué 214 voix à Zenith', 20);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/ceremonie-boum.png'),
      );
    } finally {
      debugNetworkImageHttpClientProvider = previousHttpClientProvider;
    }
  });

  testWidgets('voix décisive à 390 × 844', (tester) async {
    await chargerPolicesArene();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final previousHttpClientProvider = debugNetworkImageHttpClientProvider;
    debugNetworkImageHttpClientProvider = _ceremonyHttpClient;
    try {
      await _pumpRoute(
        tester,
        '/voix-decisive/dance',
        testVerdicts: VerdictsEssai(predictionCorrect: true, flairEarned: 20),
      );
      await tester.pumpAndSettle();
      await _precache(tester, AreneImages.logo, find.byType(AreneLogo));
      final page = find.byType(DecisiveVoicePage);
      await tester.runAsync(
        () => precacheImage(
          NetworkImage('https://images.example.test/commentaires-media'),
          tester.element(page),
        ),
      );
      await tester.pump();

      expect(find.text('La tienne a tenu.'), findsOneWidget);
      expect(find.text('+20 flair'), findsOneWidget);
      expect(find.text('Partager sur WhatsApp'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/voix-decisive.png'),
      );
    } finally {
      debugNetworkImageHttpClientProvider = previousHttpClientProvider;
    }
  });

  testWidgets('badge gagné à 390 × 844', (tester) async {
    await chargerPolicesArene();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await _pumpRoute(
      tester,
      '/voix-decisive/dance',
      testVerdicts: VerdictsEssai(
        badgesEarned: const [
          VerdictEarnedBadge(
            code: 'voter-decisive-voice',
            family: 'voter',
            name: 'Voix décisive',
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final overlay = find.byType(BadgeEarnedOverlay);
    expect(overlay, findsOneWidget);
    await _precache(tester, AreneImages.badges.votantVoixDecisive, overlay);
    await tester.pump(const Duration(milliseconds: 1300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/badge-gagne.png'),
    );
  });
}

void _expectFontSize(WidgetTester tester, String text, double fontSize) {
  final finder = find.byWidgetPredicate(
    (widget) =>
        widget is Text &&
        (widget.data == text || widget.textSpan?.toPlainText() == text),
  );
  expect(finder, findsOneWidget);
  expect(tester.widget<Text>(finder).style?.fontSize, fontSize);
}

Future<void> _pumpRoute(
  WidgetTester tester,
  String location, {
  DateTime? now,
  bool dayRevealed = true,
  MemoryThemePreferenceStore? themePreference,
  VerdictsEssai? testVerdicts,
}) async {
  final router = createAreneRouter(initialLocation: location);
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: mondeEssai(
        verdicts: testVerdicts ?? VerdictsEssai(dayRevealed: dayRevealed),
        verdictClock: now == null ? null : () => now,
        themePreference: themePreference,
      ),
      child: AreneApp(router: router),
    ),
  );
}

Future<void> _pumpCeremony(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: mondeEssai(verdicts: VerdictsEssai()),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: areneTheme(),
        home: CeremonyPage(duelId: 'dance', startDelay: Duration.zero),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 1));
}

Future<void> _precache(WidgetTester tester, String image, Finder finder) async {
  await tester.runAsync(
    () => precacheImage(AssetImage(image), tester.element(finder)),
  );
  await tester.pump();
}

Future<void> _precacheCeremonyPhotos(WidgetTester tester) async {
  final context = tester.element(find.byType(CeremonyPage));
  await tester.runAsync(() async {
    for (final url in _ceremonyPhotoUrls) {
      await precacheImage(NetworkImage(url), context);
    }
  });
  await tester.pump();
}

const _ceremonyPhotoUrls = [
  'https://images.example.test/publier-photo',
  'https://images.example.test/commentaires-media',
  'https://images.example.test/commentaires-avatar-koffi',
  'https://images.example.test/commentaires-avatar-aicha',
];

HttpClient _ceremonyHttpClient() => _CeremonyImageHttpClient({
  '/publier-photo': File('test/fixtures/publier-photo.png').readAsBytesSync(),
  '/commentaires-media': File('test/fixtures/commentaires-media.png')
      .readAsBytesSync(),
  '/commentaires-avatar-koffi': File(
    'test/fixtures/commentaires-avatar-koffi.png',
  ).readAsBytesSync(),
  '/commentaires-avatar-aicha': File(
    'test/fixtures/commentaires-avatar-aicha.png',
  ).readAsBytesSync(),
});

class _CeremonyImageHttpClient implements HttpClient {
  _CeremonyImageHttpClient(this.images);

  final Map<String, List<int>> images;

  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    final bytes = images[url.path];
    if (bytes == null) {
      throw HttpException('Image de test inconnue : ${url.path}', uri: url);
    }
    return _CeremonyImageHttpRequest(bytes);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CeremonyImageHttpRequest implements HttpClientRequest {
  _CeremonyImageHttpRequest(this.bytes);

  final List<int> bytes;

  @override
  HttpHeaders get headers => _CeremonyImageHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _CeremonyImageHttpResponse(bytes);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CeremonyImageHttpResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _CeremonyImageHttpResponse(this.bytes);

  final List<int> bytes;

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => bytes.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  HttpHeaders get headers => _CeremonyImageHttpHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(bytes).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CeremonyImageHttpHeaders implements HttpHeaders {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
