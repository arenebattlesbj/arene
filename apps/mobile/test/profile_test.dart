import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:arene_mobile/core/design/arene_images.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/state/home_refresh.dart';
import 'package:arene_mobile/core/widgets/arene_card.dart';
import 'package:arene_mobile/core/widgets/badge_earned_overlay.dart';
import 'package:arene_mobile/core/widgets/glow_image.dart';
import 'package:arene_mobile/features/profile/data/fake_profile_repository.dart';
import 'package:arene_mobile/features/profile/data/profile_repository.dart';
import 'package:arene_mobile/features/profile/domain/profile.dart';
import 'package:arene_mobile/features/profile/presentation/creator_profile_page.dart';
import 'package:arene_mobile/features/profile/presentation/profile_page.dart';
import 'package:arene_mobile/features/profile/presentation/profile_photo_caption_page.dart';
import 'package:arene_mobile/features/profile/presentation/profile_photo_viewer_page.dart';
import 'package:arene_mobile/features/profile/presentation/profile_providers.dart';
import 'package:arene_mobile/features/posts/data/fake_post_repository.dart';
import 'package:arene_mobile/features/posts/domain/post.dart';
import 'package:arene_mobile/features/posts/data/post_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  testWidgets('ouvre les paramètres depuis le profil', (tester) async {
    _setViewport(tester);
    final router = GoRouter(
      initialLocation: '/profil',
      routes: [
        GoRoute(
          path: '/profil',
          builder: (context, state) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const ProfilePage(),
          ),
        ),
        GoRoute(
          path: '/parametres',
          builder: (context, state) =>
              const Scaffold(body: Center(child: Text('Paramètres'))),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        ],
        child: MaterialApp.router(theme: areneTheme(), routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Paramètres'));
    await tester.pumpAndSettle();

    expect(find.text('Paramètres'), findsOneWidget);
  });

  testWidgets('un créateur enregistre le nom et la couleur de son camp', (
    tester,
  ) async {
    _setViewport(tester);
    final repository = FakeProfileRepository();
    await _pumpProfile(tester, repository);

    await tester.tap(find.byTooltip('Personnaliser mon camp'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Les Foudres');
    await tester.tap(find.text('Jade').last);
    await tester.tap(find.text('Enregistrer mon camp'));
    await tester.pumpAndSettle();

    final profile = await repository.fetchMyProfile();
    expect(profile.campName, 'Les Foudres');
    expect(profile.campColorId, 'jade');
    expect(find.text('Les Foudres'), findsOneWidget);
  });

  testWidgets('les cinq écrans du profil à 390 × 844', (tester) async {
    _setViewport(tester);
    final repository = FakeProfileRepository();
    await _pumpProfile(tester, repository);
    await _precacheProfileImages(tester);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/profil-vitrine.png'),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/mon-profil.png'),
    );

    await tester.tap(find.text('Mes badges'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Retour au profil'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/profil-badges.png'),
    );

    await tester.tap(find.text('Voix décisive'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final overlayContext = tester.element(find.byType(BadgeEarnedOverlay));
    final imageSize = (220 * MediaQuery.devicePixelRatioOf(overlayContext))
        .round();
    await tester.runAsync(
      () => precacheImage(
        ResizeImage(
          AssetImage(AreneImages.badges.votantVoixDecisive),
          width: imageSize,
          height: imageSize,
        ),
        overlayContext,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(BadgeEarnedOverlay), findsOneWidget);
    _expectOverlayFontSize(tester, '+1 badge', 40);
    _expectOverlayFontSize(tester, 'Voix décisive', 26);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/badge-gagne.png'),
    );
    await tester.tap(find.byType(BadgeEarnedOverlay));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Retour au profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes votes'));
    await tester.pumpAndSettle();
    _expectFontSize(tester, 'MayaStyle', 22);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/mes-votes.png'),
    );

    await _pumpCreator(tester);
    await tester.pumpAndSettle();
    await _precacheCreatorTrophies(tester);
    _expectFontSize(tester, 'MayaStyle', 22);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/profil-createur.png'),
    );
  });

  testWidgets('golden clair de Mon profil à 390 × 844', (tester) async {
    _setViewport(tester);
    await _pumpProfile(
      tester,
      FakeProfileRepository(),
      theme: areneThemeClair(),
    );
    await _precacheProfileImages(tester);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/mon-profil-clair.png'),
    );
  });

  testWidgets('golden clair de Mes votes à 390 × 844', (tester) async {
    _setViewport(tester);
    await _pumpProfile(
      tester,
      FakeProfileRepository(),
      theme: areneThemeClair(),
    );
    await _precacheProfileImages(tester);
    await tester.tap(find.text('Mes votes'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/mes-votes-clair.png'),
    );
  });

  testWidgets('golden clair du profil créateur à 390 × 844', (tester) async {
    _setViewport(tester);
    await _pumpCreator(tester, theme: areneThemeClair());
    await tester.pumpAndSettle();
    await _precacheCreatorTrophies(tester);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/profil-createur-clair.png'),
    );
  });

  testWidgets('un badge verrouillé affiche sa condition', (tester) async {
    await _pumpProfile(tester, FakeProfileRepository());
    await tester.tap(find.text('Mes badges'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Invaincu'));
    await tester.pumpAndSettle();

    expect(find.text('Comment gagner « Invaincu »'), findsOneWidget);
    expect(find.text('Gagne cinq duels consécutifs.'), findsOneWidget);
  });

  testWidgets('le sélecteur ne propose que les titres gagnés', (tester) async {
    await _pumpProfile(tester, FakeProfileRepository());
    await tester.tap(find.text('Oracle des batailles'));
    await tester.pumpAndSettle();

    final titlePicker = find.byType(BottomSheet);
    expect(
      find.descendant(
        of: titlePicker,
        matching: find.text('Oracle des batailles'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: titlePicker, matching: find.text('Voix du peuple')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: titlePicker,
        matching: find.text('Champion de saison'),
      ),
      findsNothing,
    );
  });

  test('le dépôt refuse un titre non gagné', () async {
    final repository = FakeProfileRepository();
    await expectLater(
      repository.chooseTitle(
        const EarnedTitle(name: 'Champion de saison', isSeasonChampion: true),
      ),
      throwsArgumentError,
    );
  });

  testWidgets('un vote en attente ne montre aucun pourcentage', (tester) async {
    await _pumpProfile(tester, FakeProfileRepository());
    await tester.tap(find.text('Mes votes'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('En attente · verdict à 21 h'),
      120,
      scrollable: find.byType(Scrollable).last,
    );

    final pendingVote = find.ancestor(
      of: find.text('En attente · verdict à 21 h'),
      matching: find.byType(AreneCard),
    );
    expect(pendingVote, findsOneWidget);
    final visibleText = tester
        .widgetList<Text>(
          find.descendant(of: pendingVote, matching: find.byType(Text)),
        )
        .map((text) => text.data ?? '')
        .join(' ');
    expect(visibleText, isNot(contains('%')));
  });

  testWidgets('les champs de profil non servis restent indisponibles', (
    tester,
  ) async {
    await _pumpProfile(tester, _ServerProfileRepository());

    expect(find.text('Compte de test'), findsOneWidget);
    expect(find.text('Titre indisponible'), findsOneWidget);
    expect(find.text('MayaStyle'), findsNothing);

    await tester.tap(find.text('Mes badges'));
    await tester.pumpAndSettle();
    expect(find.text('Tes badges apparaîtront ici.'), findsOneWidget);

    await tester.tap(find.byTooltip('Retour au profil'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mes votes'));
    await tester.pumpAndSettle();
    expect(
      find.text('Ton historique de votes apparaîtra ici.'),
      findsOneWidget,
    );
  });

  testWidgets('un suivi public n’est indiqué qu’après confirmation serveur', (
    tester,
  ) async {
    final repository = _ServerProfileRepository();
    await _pumpCreator(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('S’abonner'), findsOneWidget);
    await tester.tap(find.text('S’abonner'));
    await tester.pumpAndSettle();

    expect(repository.isFollowing, isTrue);
    expect(find.text('Abonné'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Les publications de ce profil ne sont pas disponibles ici.'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.text('Les publications de ce profil ne sont pas disponibles ici.'),
      findsOneWidget,
    );
  });

  testWidgets('les photos du profil s’ouvrent en grand ou proposent un ajout', (
    tester,
  ) async {
    await HttpOverrides.runZoned(() async {
      await _pumpProfile(tester, _ServerProfileRepository(withPhotos: true));

      await tester.tap(find.byKey(const ValueKey('profile-avatar')));
      await tester.pumpAndSettle();
      expect(find.text('Voir la photo de profil'), findsOneWidget);
      await tester.tap(find.text('Voir la photo de profil'));
      await tester.pumpAndSettle();
      expect(find.byType(ProfilePhotoViewerPage), findsOneWidget);

      await tester.tap(find.byTooltip('Fermer la photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('profile-cover')));
      await tester.pumpAndSettle();
      expect(find.text('Voir la couverture'), findsOneWidget);
      await tester.tap(find.text('Voir la couverture'));
      await tester.pumpAndSettle();
      expect(find.text('Photo de couverture'), findsOneWidget);
      await tester.tap(find.byTooltip('Fermer la photo'));
      await tester.pumpAndSettle();

      await _pumpProfile(tester, _ServerProfileRepository());
      await tester.tap(find.byKey(const ValueKey('profile-avatar')));
      await tester.pumpAndSettle();
      expect(find.text('Ajouter la photo de profil'), findsOneWidget);
      expect(find.text('Voir la photo de profil'), findsNothing);
    }, createHttpClient: (_) => _ImageHttpClient());
  });

  test(
    'un changement de photo déclenche le rafraîchissement du profil',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final initialRequest = container.read(homeRefreshRequestProvider);

      await updateProfileMediaAndRefresh(
        repository: FakeProfileRepository(),
        avatar: XFile('avatar.jpg'),
        onUpdated: () =>
            container.read(homeRefreshRequestProvider.notifier).state++,
      );

      expect(container.read(homeRefreshRequestProvider), initialRequest + 1);
    },
  );

  test(
    'publie la photo après la mise à jour du profil et rafraîchit ensuite',
    () async {
      final events = <String>[];
      await updateProfileMediaAndRefresh(
        repository: _OrderedProfileRepository(events),
        postRepository: _OrderedPostRepository(events),
        avatar: XFile('avatar.jpg'),
        caption: 'Mon nouveau portrait',
        shareInFeed: true,
        onUpdated: () => events.add('refresh'),
      );

      expect(events, [
        'profile update',
        'media pending_moderation',
        'post avatarUpdate Mon nouveau portrait avatar-media',
        'refresh',
      ]);
    },
  );

  testWidgets('la légende est facultative et le partage est coché par défaut', (
    tester,
  ) async {
    ProfilePhotoShare? result;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await Navigator.of(context).push<ProfilePhotoShare>(
                  MaterialPageRoute(
                    builder: (_) => const ProfilePhotoCaptionPage(),
                  ),
                );
              },
              child: const Text('Ouvrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();

    expect(
      find.text('Dis quelque chose sur ta nouvelle photo…'),
      findsOneWidget,
    );
    expect(
      tester.widget<CheckboxListTile>(find.byType(CheckboxListTile)).value,
      isTrue,
    );
    await tester.enterText(
      find.byKey(const ValueKey('profile-photo-caption')),
      'Mon nouveau portrait',
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(result?.caption, 'Mon nouveau portrait');
    expect(result?.shareInFeed, isTrue);
  });

  testWidgets('GlowImage ne s’anime pas si disableAnimations est actif', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: GlowImage(
              image: AreneImages.badges.votantSerie,
              size: 96,
              animations: {
                GlowImageAnimation.respire,
                GlowImageAnimation.reflet,
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.binding.transientCallbackCount, 0);
    await tester.pump(const Duration(seconds: 4));
    expect(tester.binding.transientCallbackCount, 0);
  });
}

void _expectFontSize(WidgetTester tester, String text, double size) {
  final finder = find.text(text);
  expect(finder, findsOneWidget);
  expect(tester.widget<Text>(finder).style?.fontSize, size);
}

void _expectOverlayFontSize(WidgetTester tester, String text, double size) {
  final finder = find.descendant(
    of: find.byType(BadgeEarnedOverlay),
    matching: find.text(text),
  );
  expect(finder, findsOneWidget);
  expect(tester.widget<Text>(finder).style?.fontSize, size);
}

Future<void> _pumpProfile(
  WidgetTester tester,
  ProfileRepository repository, {
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? areneTheme(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const ProfilePage(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _pumpCreator(
  WidgetTester tester, {
  ProfileRepository? repository,
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(
          repository ?? FakeProfileRepository(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? areneTheme(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const CreatorProfilePage(creatorId: 'maya'),
          ),
        ),
      ),
    ),
  );
}

class _ServerProfileRepository implements ProfileRepository {
  _ServerProfileRepository({this.withPhotos = false});

  final bool withPhotos;
  var isFollowing = false;

  @override
  Future<UserProfile> fetchMyProfile() async => UserProfile(
    name: 'Compte de test',
    initial: 'C',
    title: EarnedTitle(name: 'Titre indisponible', isSeasonChampion: false),
    earnedTitles: [],
    followers: 0,
    following: 0,
    trophies: [],
    badges: [],
    votes: [],
    isServerData: true,
    avatarUrl: withPhotos ? 'https://images.example.test/avatar.jpg' : null,
    coverUrl: withPhotos ? 'https://images.example.test/cover.jpg' : null,
  );

  @override
  Future<CreatorProfile?> fetchCreator(String id) async => CreatorProfile(
    id: id,
    name: 'Créateur de test',
    initial: 'C',
    category: 'Catégorie non renseignée',
    followers: '0',
    publicationCount: 0,
    likes: '',
    presentation: 'Aucune présentation renseignée.',
    publications: const [],
    tribeName: null,
    tribeSupporters: null,
    isFollowing: isFollowing,
    isServerData: true,
  );

  @override
  Future<CreatorProfile> setFollowing(String id, bool isFollowing) async {
    this.isFollowing = isFollowing;
    return (await fetchCreator(id))!;
  }

  @override
  Future<void> chooseTitle(EarnedTitle title) async {
    throw const ProfileRepositoryException(
      'Le choix du titre n’est pas disponible.',
    );
  }

  @override
  Future<ProfileMediaUpdate> updateProfileMedia({
    XFile? avatar,
    XFile? cover,
  }) async => ProfileMediaUpdate(profile: await fetchMyProfile());

  @override
  Future<UserProfile> updateCampIdentity({
    required String campName,
    required String campColorId,
  }) async => (await fetchMyProfile());
}

class _OrderedProfileRepository extends FakeProfileRepository {
  _OrderedProfileRepository(this.events);

  final List<String> events;

  @override
  Future<ProfileMediaUpdate> updateProfileMedia({
    XFile? avatar,
    XFile? cover,
  }) async {
    events.add('profile update');
    return ProfileMediaUpdate(
      profile: await fetchMyProfile(),
      avatarMediaId: avatar == null ? null : 'avatar-media',
      coverMediaId: cover == null ? null : 'cover-media',
    );
  }
}

class _OrderedPostRepository extends FakePostRepository {
  _OrderedPostRepository(this.events);

  final List<String> events;

  @override
  Future<UploadedMedia> refreshMedia(String mediaId) async {
    events.add('media pending_moderation');
    return UploadedMedia(id: mediaId, status: 'pending_moderation');
  }

  @override
  Future<Post> publish({
    required String description,
    required PostVisibility visibility,
    required List<String> mediaIds,
    PostKind kind = PostKind.normal,
  }) {
    events.add('post ${kind.name} $description ${mediaIds.join(',')}');
    return super.publish(
      description: description,
      visibility: visibility,
      mediaIds: mediaIds,
      kind: kind,
    );
  }
}

class _ImageHttpClient implements HttpClient {
  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async => _ImageHttpClientRequest();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ImageHttpClientRequest implements HttpClientRequest {
  @override
  HttpHeaders get headers => _ImageHttpHeaders();

  @override
  Future<HttpClientResponse> close() async => _ImageHttpClientResponse(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/l9sAAAAASUVORK5CYII=',
    ),
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ImageHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _ImageHttpClientResponse(this._bytes);

  final List<int> _bytes;

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => _bytes.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  HttpHeaders get headers => _ImageHttpHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(_bytes).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ImageHttpHeaders implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void _setViewport(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _precacheProfileImages(WidgetTester tester) async {
  final images = {
    AreneImages.coupes.vainqueurBataille: 132,
    AreneImages.coupes.coupeSupporters: 132,
    AreneImages.coupes.championSaison: 132,
    AreneImages.badges.createurPremiereVictoire: 70,
    AreneImages.badges.createurRemontee: 70,
    AreneImages.badges.createurInvaincu: 70,
    AreneImages.badges.votantVoixDecisive: 70,
    AreneImages.badges.votantSerie: 70,
    AreneImages.badges.votantOracle: 70,
    AreneImages.badges.tribuPlusGrandCri: 70,
    AreneImages.badges.tribuChampionne: 70,
    AreneImages.badges.tribuFidele: 70,
  };
  for (final entry in images.entries) {
    await tester.runAsync(
      () => precacheImage(
        ResizeImage(
          AssetImage(entry.key),
          width: entry.value,
          height: entry.value,
        ),
        tester.element(find.byType(ProfilePage)),
      ),
    );
  }
  await tester.pump();
}

Future<void> _precacheCreatorTrophies(WidgetTester tester) async {
  final context = tester.element(find.byType(CreatorProfilePage));
  for (final image in [
    AreneImages.coupes.vainqueurBataille,
    AreneImages.coupes.coupeSupporters,
  ]) {
    await tester.runAsync(
      () => precacheImage(
        ResizeImage(AssetImage(image), width: 68, height: 68),
        context,
      ),
    );
  }
  await tester.pump();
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
