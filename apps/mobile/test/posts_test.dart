import 'dart:io';

import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/design/arene_images.dart';
import 'package:arene_mobile/core/widgets/neon_button.dart';
import 'package:arene_mobile/core/widgets/creator_emblem.dart';
import 'package:arene_mobile/features/duels/data/feed_repository.dart';
import 'package:arene_mobile/features/duels/presentation/feed_controller.dart';
import 'package:arene_mobile/features/home/presentation/home_page.dart';
import 'package:arene_mobile/features/posts/data/fake_post_repository.dart';
import 'package:arene_mobile/features/posts/domain/post.dart';
import 'package:arene_mobile/features/posts/presentation/post_pages.dart';
import 'package:arene_mobile/features/posts/presentation/post_providers.dart';
import 'package:arene_mobile/features/profile/data/fake_profile_repository.dart';
import 'package:arene_mobile/features/profile/presentation/creator_profile_page.dart';
import 'package:arene_mobile/features/profile/presentation/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  test('aimer puis retirer son J’aime met à jour le compteur', () async {
    final repository = FakePostRepository();
    final post = repository.posts.first;
    final originalCount = post.likeCount;

    expect(await repository.toggleLike(post.id), isTrue);
    expect(repository.findPost(post.id)?.likeCount, originalCount + 1);
    expect(await repository.toggleLike(post.id), isFalse);
    expect(repository.findPost(post.id)?.likeCount, originalCount);
  });

  test('enregistrer puis retrouver une publication dans les favoris', () async {
    final repository = FakePostRepository();
    final post = repository.posts.first;

    expect(await repository.toggleSaved(post.id), isTrue);
    expect(repository.savedPosts.map((saved) => saved.id), contains(post.id));
    expect(await repository.toggleSaved(post.id), isFalse);
    expect(repository.savedPosts, isEmpty);
  });

  testWidgets('enregistrer puis retrouver une publication', (tester) async {
    final repository = FakePostRepository();
    final post = repository.posts.first;
    await _pump(
      tester: tester,
      child: PostDetailPage(postId: post.id, initialPost: post),
      repository: repository,
      scopeKey: const ValueKey('shared-post-repository'),
    );

    await tester.tap(find.byTooltip('Enregistrer'));
    await tester.pump();
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('shared-post-repository'),
        overrides: [postRepositoryProvider.overrideWith((ref) => repository)],
        child: MaterialApp(theme: areneTheme(), home: const SavedPostsPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mes enregistrements'), findsOneWidget);
    expect(find.text(post.creatorName), findsOneWidget);
  });

  test('prépare le texte à transmettre à la feuille de partage Android', () {
    final post = FakePostRepository().posts.first;

    expect(
      buildPostShareText(post),
      'MayaStyle sur Arène : « J’adore ce look ! Qu’en pensez-vous ? 😍 »',
    );
    expect(buildPostShareText(post), isNot(contains('https://')));
  });

  testWidgets('le signalement demande un motif puis confirme la réponse', (
    tester,
  ) async {
    final repository = FakePostRepository();
    final post = repository.posts.first;
    await _pump(
      tester: tester,
      child: Scaffold(
        body: SingleChildScrollView(child: PublicationCard(post: post)),
      ),
      repository: repository,
    );

    await tester.ensureVisible(find.byTooltip('Plus d’actions'));
    await tester.tap(find.byTooltip('Plus d’actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Signaler'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Autre'));
    await tester.pumpAndSettle();

    expect(find.text('Merci, la modération va regarder.'), findsOneWidget);
  });

  testWidgets('la carte n’invente ni tribu ni hashtags', (tester) async {
    final repository = FakePostRepository();
    final post = repository.posts.first;
    await _pump(
      tester: tester,
      child: Scaffold(
        body: SingleChildScrollView(child: PublicationCard(post: post)),
      ),
      repository: repository,
    );

    expect(find.text('Tribu Zenith'), findsNothing);
    expect(find.text('12 418'), findsNothing);
    expect(find.text('#mode #style #afrique'), findsNothing);
    expect(find.text('Suivi indisponible'), findsNothing);
    expect(find.text('Suivre'), findsOneWidget);
    expect(find.text('MayaStyle'), findsOneWidget);
  });

  testWidgets('une story vue est marquée et avance au toucher', (tester) async {
    final repository = FakePostRepository();
    final story = repository.stories.firstWhere(
      (item) => item.id == 'maya-story',
    );
    await _pump(
      tester: tester,
      child: StoryViewerPage(storyId: story.id),
      repository: repository,
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      repository.stories.firstWhere((item) => item.id == story.id).isViewed,
      isTrue,
    );
    expect(find.text('M').first, findsOneWidget);
    await tester.tapAt(const Offset(350, 420));
    await tester.pump();
    expect(find.text('A'), findsOneWidget);
  });

  testWidgets('ajouter un commentaire le rend visible dans le détail', (
    tester,
  ) async {
    final repository = FakePostRepository();
    final post = repository.posts.first;
    await _pump(
      tester: tester,
      child: PostDetailPage(postId: post.id, initialPost: post),
      repository: repository,
    );

    await tester.enterText(
      find.byKey(const ValueKey('post-comment-input')),
      'Très belle publication !',
    );
    await tester.tap(find.byTooltip('Envoyer le commentaire'));
    await tester.pumpAndSettle();

    expect(find.text('Très belle publication !'), findsOneWidget);
    expect(repository.findPost(post.id)?.commentCount, post.commentCount + 1);
  });

  testWidgets(
    'le menu permet au propriétaire de supprimer ou signaler un commentaire',
    (tester) async {
      final repository = FakePostRepository();
      final post = repository.posts.firstWhere((post) => post.isMine);
      await _pump(
        tester: tester,
        child: PostDetailPage(postId: post.id, initialPost: post),
        repository: repository,
      );
      await tester.drag(find.byType(ListView).first, const Offset(0, -420));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Actions sur le commentaire').first);
      await tester.pumpAndSettle();

      expect(find.text('Supprimer'), findsOneWidget);
      expect(find.text('Signaler'), findsOneWidget);
    },
  );

  testWidgets('publier est impossible sans texte ni média', (tester) async {
    final repository = FakePostRepository();
    final before = repository.posts.length;
    await _pump(
      tester: tester,
      child: const PostComposerPage(),
      repository: repository,
    );
    final publishButton = tester.widget<NeonButton>(find.byType(NeonButton));
    expect(publishButton.onPressed, isNull);
    expect(repository.posts, hasLength(before));
    await expectLater(
      repository.publish(
        description: '',
        visibility: PostVisibility.everyone,
        mediaIds: const [],
      ),
      throwsArgumentError,
    );
  });

  testWidgets('S’abonner devient Abonné sur un profil public', (tester) async {
    await _setViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        ],
        child: MaterialApp(
          theme: areneTheme(),
          home: const CreatorProfilePage(creatorId: 'maya'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('S’abonner'));
    // L'abonnement part au serveur, puis le profil est relu : on attend la fin.
    await tester.pumpAndSettle();

    expect(find.text('Abonné'), findsOneWidget);
  });

  testWidgets('le profil public montre la tribu et les badges gagnés', (
    tester,
  ) async {
    await _setViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        ],
        child: MaterialApp(
          theme: areneTheme(),
          home: const CreatorProfilePage(creatorId: 'maya'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tribu Zenith · 12 418 supporters'), findsOneWidget);
    expect(find.byType(CreatorEmblem), findsOneWidget);
    expect(find.textContaining('Camp Orange'), findsNothing);
    await tester.tap(find.text('Badges'));
    await tester.pumpAndSettle();
    expect(find.text('Première victoire'), findsOneWidget);
    expect(find.text('Invaincu'), findsNothing);
  });

  testWidgets('un profil non vérifié ne montre pas de bouclier', (
    tester,
  ) async {
    await _setViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          profileRepositoryProvider.overrideWithValue(FakeProfileRepository()),
        ],
        child: MaterialApp(
          theme: areneTheme(),
          home: const CreatorProfilePage(creatorId: 'nova'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(CreatorEmblem), findsNothing);
    expect(find.text('Tribu Nova · 8 200 supporters'), findsOneWidget);
  });

  testWidgets('goldens des stories, publications et profil', (tester) async {
    await _setViewport(tester);
    final postRepository = FakePostRepository();
    final post = postRepository.posts.first;

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          feedRepositoryProvider.overrideWithValue(_StoriesFeedRepository()),
          postRepositoryProvider.overrideWith((ref) => postRepository),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneTheme(),
          home: const HomePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => precacheImage(
        const AssetImage(AreneImages.logo),
        tester.element(find.byType(HomePage)),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/stories.png'),
    );

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          postRepositoryProvider.overrideWith((ref) => FakePostRepository()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneTheme(),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: const StoryViewerPage(storyId: 'maya-story'),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/story-visionneuse.png'),
    );

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          postRepositoryProvider.overrideWith((ref) => FakePostRepository()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneTheme(),
          home: Scaffold(
            body: SingleChildScrollView(child: PublicationCard(post: post)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/publication-fil.png'),
    );

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          postRepositoryProvider.overrideWith((ref) => FakePostRepository()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneTheme(),
          home: PostDetailPage(postId: post.id, initialPost: post),
        ),
      ),
    );
    await tester.pumpAndSettle();
    _postDetailScrollable(tester).position.jumpTo(0);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/publication-detail.png'),
    );

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          postRepositoryProvider.overrideWith((ref) => FakePostRepository()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneTheme(),
          home: const PostComposerPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/publier.png'),
    );
  });

  testWidgets('goldens clairs de la publication et de la visionneuse', (
    tester,
  ) async {
    await _setViewport(tester);
    final postRepository = FakePostRepository();
    final post = postRepository.posts.first;

    await _pump(
      tester: tester,
      child: Scaffold(
        body: SingleChildScrollView(child: PublicationCard(post: post)),
      ),
      repository: postRepository,
      theme: areneThemeClair(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/publication-fil-clair.png'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    final router = createAreneRouter(initialLocation: '/stories/maya-story');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          postRepositoryProvider.overrideWith((ref) => FakePostRepository()),
        ],
        child: MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: areneThemeClair(),
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      Theme.of(tester.element(find.byType(StoryViewerPage))).brightness,
      Brightness.dark,
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/story-visionneuse-clair.png'),
    );
  });

  testWidgets('le fil terminé et le fil vide ont leurs deux thèmes', (
    tester,
  ) async {
    await _setViewport(tester);
    final repository = FakePostRepository();

    await _pumpHome(
      tester,
      repository: repository,
      feedRepository: _StoriesFeedRepository(),
    );
    expect(find.text('Tu as tout vu. Reviens plus tard !'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/fil-fin.png'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpHome(
      tester,
      repository: FakePostRepository(),
      feedRepository: _StoriesFeedRepository(),
      theme: areneThemeClair(),
    );
    expect(find.text('Tu as tout vu. Reviens plus tard !'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/fil-fin-clair.png'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpHome(
      tester,
      repository: FakePostRepository(),
      feedRepository: _EmptyFeedRepository(),
    );
    expect(
      find.text(
        'Rien à voir pour l’instant. Suis des créateurs ou publie ta première photo.',
      ),
      findsOneWidget,
    );
    expect(find.text('Publier'), findsOneWidget);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/fil-vide.png'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await _pumpHome(
      tester,
      repository: FakePostRepository(),
      feedRepository: _EmptyFeedRepository(),
      theme: areneThemeClair(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/fil-vide-clair.png'),
    );
  });

  testWidgets('goldens du détail et des commentaires dans les deux thèmes', (
    tester,
  ) async {
    await _setViewport(tester);
    var repository = FakePostRepository();
    var post = repository.posts.first;

    await _pump(
      tester: tester,
      child: PostDetailPage(postId: post.id, initialPost: post),
      repository: repository,
      theme: areneTheme(),
    );
    _postDetailScrollable(tester).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -100));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/commentaires.png'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    repository = FakePostRepository();
    post = repository.posts.first;
    await _pump(
      tester: tester,
      child: PostDetailPage(postId: post.id, initialPost: post),
      repository: repository,
      theme: areneThemeClair(),
    );
    _postDetailScrollable(tester).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView).first, const Offset(0, -100));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/commentaires-clair.png'),
    );

    await tester.pumpWidget(const SizedBox.shrink());
    repository = FakePostRepository();
    post = repository.posts.first;
    await _pump(
      tester: tester,
      child: PostDetailPage(postId: post.id, initialPost: post),
      repository: repository,
      theme: areneThemeClair(),
    );
    await tester.pumpAndSettle();
    _postDetailScrollable(tester).position.jumpTo(0);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/publication-detail-clair.png'),
    );
  });

  testWidgets('golden du commentaire en attente dans les deux thèmes', (
    tester,
  ) async {
    for (final themeCase in <({ThemeData theme, String suffix})>[
      (theme: areneTheme(), suffix: ''),
      (theme: areneThemeClair(), suffix: '-clair'),
    ]) {
      final repository = _PendingCommentPostRepository();
      final post = repository.posts.first;
      await _pump(
        tester: tester,
        child: PostDetailPage(postId: post.id, initialPost: post),
        repository: repository,
        theme: themeCase.theme,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/commentaires-attente${themeCase.suffix}.png',
        ),
      );
    }
  });
}

Future<void> _pump({
  required WidgetTester tester,
  required Widget child,
  required FakePostRepository repository,
  bool settle = true,
  ThemeData? theme,
  Key? scopeKey,
}) async {
  await _setViewport(tester);
  await tester.pumpWidget(
    ProviderScope(
      key: scopeKey ?? UniqueKey(),
      overrides: [postRepositoryProvider.overrideWith((ref) => repository)],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? areneTheme(),
        home: child,
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _setViewport(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

ScrollableState _postDetailScrollable(WidgetTester tester) => find
    .descendant(
      of: find.byType(ListView).first,
      matching: find.byType(Scrollable),
    )
    .evaluate()
    .map((element) => (element as StatefulElement).state as ScrollableState)
    .firstWhere((state) => state.position.axisDirection == AxisDirection.down);

class _StoriesFeedRepository implements FeedRepository {
  @override
  Future<int> countNewPosts(DateTime after) async => 0;

  @override
  Future<FeedPage> page(String? cursor) async => FeedPage(
    items: cursor == null
        ? [
            FeedEntry(
              id: 'maya-1',
              type: FeedItemType.publication,
              title: 'MayaStyle',
              description: 'J’adore ce look ! Qu’en pensez-vous ?',
              serverContent: {
                'id': 'maya-1',
                'ownerId': 'maya',
                'ownerName': 'MayaStyle',
                'ownerFollowed': false,
                'ownerVerified': false,
                'isMine': false,
                'body': 'J’adore ce look ! Qu’en pensez-vous ?',
                'media': [],
                'visibility': 'public',
                'createdAt': '2026-10-30T20:00:00.000Z',
                'likeCount': 0,
                'commentCount': 0,
                'liked': false,
                'saved': false,
              },
            ),
          ]
        : const [],
    nextCursor: null,
  );
}

class _PendingCommentPostRepository extends FakePostRepository {
  @override
  List<PostComment> commentsFor(String postId) => [
    const PostComment(
      id: 'pending-comment',
      author: 'Toi',
      initial: 'T',
      text: 'Ce texte est en attente de validation.',
      createdAt: 'À l’instant',
      isMine: true,
      status: 'pending_moderation',
    ),
    ...super.commentsFor(postId),
  ];
}

class _EmptyFeedRepository implements FeedRepository {
  @override
  Future<int> countNewPosts(DateTime after) async => 0;

  @override
  Future<FeedPage> page(String? cursor) async =>
      const FeedPage(items: [], nextCursor: null);
}

Future<void> _pumpHome(
  WidgetTester tester, {
  required FakePostRepository repository,
  required FeedRepository feedRepository,
  ThemeData? theme,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        postRepositoryProvider.overrideWith((ref) => repository),
        feedRepositoryProvider.overrideWithValue(feedRepository),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? areneTheme(),
        home: const HomePage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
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
