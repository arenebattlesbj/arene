import 'dart:async';
import 'dart:io';

import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/design/arene_colors.dart';
import 'package:arene_mobile/core/design/arene_images.dart';
import 'package:arene_mobile/core/design/arene_palette.dart';
import 'package:arene_mobile/core/widgets/neon_button.dart';
import 'package:arene_mobile/core/widgets/creator_emblem.dart';
import 'package:arene_mobile/core/network/my_profile_avatar_provider.dart';
import 'package:arene_mobile/core/state/home_refresh.dart';
import 'package:arene_mobile/features/duels/data/feed_repository.dart';
import 'package:arene_mobile/features/duels/presentation/feed_controller.dart';
import 'package:arene_mobile/features/home/presentation/home_page.dart';
import 'package:arene_mobile/features/posts/data/fake_post_repository.dart';
import 'package:arene_mobile/features/posts/data/post_repository.dart';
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
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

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

  testWidgets('les photos gardent le bon cadre et s’ouvrent en galerie', (
    tester,
  ) async {
    final post = Post(
      id: 'media-dimensions',
      creatorId: 'maya',
      creatorName: 'MayaStyle',
      initial: 'M',
      description: 'Photos du jour',
      media: const [],
      likeCount: 0,
      commentCount: 0,
      createdAt: DateTime.now(),
      mediaAssets: const [
        PostMedia(
          id: 'portrait',
          kind: PostMediaKind.photo,
          imageUrl: 'https://images.example.test/portrait.jpg',
          width: 1024,
          height: 1536,
        ),
        PostMedia(
          id: 'landscape',
          kind: PostMediaKind.photo,
          imageUrl: 'https://images.example.test/landscape.jpg',
          width: 1920,
          height: 1080,
        ),
      ],
    );
    final repository = FakePostRepository();
    await _pump(
      tester: tester,
      child: Scaffold(
        body: ListView(children: [PublicationCard(post: post)]),
      ),
      repository: repository,
    );

    final feedPortrait = find.byKey(const ValueKey('feed-photo-portrait'));
    final feedSize = tester.getSize(feedPortrait);
    expect(feedSize.width / feedSize.height, closeTo(.8, .01));
    await tester.tap(feedPortrait);
    await tester.pumpAndSettle();
    expect(find.byType(PostPhotoViewerPage), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);

    await tester.drag(
      find.byKey(const ValueKey('post-photo-viewer-pages')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('2/2'), findsOneWidget);
    await tester.tap(find.byTooltip('Fermer la photo'));
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await _pump(
      tester: tester,
      child: PostDetailPage(postId: post.id, initialPost: post),
      repository: FakePostRepository(),
    );
    final detailPortrait = find.byKey(const ValueKey('detail-photo-portrait'));
    final detailSize = tester.getSize(find.byType(PageView).first);
    expect(detailSize.width / detailSize.height, closeTo(.8, .01));
    await tester.tap(detailPortrait);
    await tester.pumpAndSettle();
    expect(find.byType(PostPhotoViewerPage), findsOneWidget);
  });

  testWidgets('Mon story utilise la photo du profil courant', (tester) async {
    final repository = FakePostRepository(
      myAvatarUrlOverride: 'https://images.example.test/avatar.jpg',
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          postRepositoryProvider.overrideWith((ref) => repository),
          myProfileAvatarProvider.overrideWith(
            (ref) async => const MyProfileAvatar(initial: '?'),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: StoriesStrip())),
      ),
    );
    await tester.pumpAndSettle();

    // The card shows my profile photo (as its picture or in its round badge).
    final card = find.byKey(const ValueKey('story-my-story'));
    final urls = <String>[
      for (final image in tester.widgetList<Image>(
        find.descendant(of: card, matching: find.byType(Image)),
      ))
        if (image.image is NetworkImage) (image.image as NetworkImage).url,
      for (final avatar in tester.widgetList<CircleAvatar>(
        find.descendant(of: card, matching: find.byType(CircleAvatar)),
      ))
        if (avatar.foregroundImage is NetworkImage)
          (avatar.foregroundImage! as NetworkImage).url,
    ];
    expect(urls, contains('https://images.example.test/avatar.jpg'));
  });

  testWidgets(
    'publier une story montre la progression puis un message humain',
    (tester) async {
      attenteMediaMax = Duration.zero;
      addTearDown(() => attenteMediaMax = const Duration(minutes: 2));
      final uploadResult = Completer<UploadedMedia>();
      final repository = _StoryUploadPostRepository(
        uploadResult: uploadResult,
        refreshStatuses: ['processing', 'ready'],
      );
      await _pump(
        tester: tester,
        child: Scaffold(
          body: StoriesStrip(
            pickMedia: () async => XFile('/tmp/story-photo.jpg'),
          ),
        ),
        repository: repository,
        settle: false,
      );

      await tester.tap(find.byKey(const ValueKey('story-my-story')));
      await tester.pumpAndSettle();
      if (find
          .byKey(const ValueKey('ajouter-une-story'))
          .evaluate()
          .isNotEmpty) {
        await tester.tap(find.byKey(const ValueKey('ajouter-une-story')));
      }
      await tester.pump();
      await tester.pump();
      expect(find.text('Envoi de ta story'), findsOneWidget);
      expect(
        tester
            .widget<LinearProgressIndicator>(
              find.byType(LinearProgressIndicator),
            )
            .value,
        .5,
      );

      uploadResult.complete(
        const UploadedMedia(id: 'story-media', status: 'uploaded'),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Ton média est en préparation. Reviens dans un instant pour publier ta story.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Média envoyé au traitement'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('story-my-story')));
      await tester.pumpAndSettle();
      if (find
          .byKey(const ValueKey('ajouter-une-story'))
          .evaluate()
          .isNotEmpty) {
        await tester.tap(find.byKey(const ValueKey('ajouter-une-story')));
        await tester.pumpAndSettle();
      }
      expect(repository.uploadCount, 1);
      expect(repository.createdMediaIds, ['story-media']);
    },
  );

  testWidgets(
    'la lecture met à jour l’anneau et le glissement ferme la story',
    (tester) async {
      await _setViewport(tester);
      final repository = FakePostRepository();
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const Scaffold(body: StoriesStrip()),
          ),
          GoRoute(
            path: '/stories/:id',
            builder: (context, state) =>
                StoryViewerPage(storyId: state.pathParameters['id']!),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            postRepositoryProvider.overrideWith((ref) => repository),
            myProfileAvatarProvider.overrideWith(
              (ref) async => const MyProfileAvatar(initial: '?'),
            ),
          ],
          child: MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: areneTheme(),
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      Color ringColor() {
        final ring = find.descendant(
          of: find.byKey(const ValueKey('story-maya-story')),
          matching: find.byType(Container),
        );
        return tester.widget<Container>(ring.first).decoration is BoxDecoration
            ? (tester.widget<Container>(ring.first).decoration!
                      as BoxDecoration)
                  .color!
            : Colors.transparent;
      }

      expect(ringColor(), AreneColors.action);
      await tester.tap(find.byKey(const ValueKey('story-maya-story')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        repository.stories
            .firstWhere((story) => story.id == 'maya-story')
            .isViewed,
        isTrue,
      );
      await tester.drag(
        find.byKey(const ValueKey('story-viewer-gestures')),
        const Offset(0, 200),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.byType(StoryViewerPage), findsNothing);
      expect(ringColor(), ArenePalette.nuit.secondaryText);
    },
  );

  testWidgets(
    'la story avance au toucher et passe automatiquement à la suivante',
    (tester) async {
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

      await tester.tapAt(const Offset(350, 420));
      await tester.pump();
      expect(find.text('A'), findsOneWidget);
      await tester.tapAt(const Offset(30, 420));
      await tester.pump();
      expect(find.text('M').first, findsOneWidget);

      await tester.pump(const Duration(milliseconds: 5100));
      expect(find.text('A'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 5100));
      expect(find.text('Y'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 5100));
      expect(find.text('Yasmine'), findsOneWidget);
    },
  );

  testWidgets('le rafraîchissement du fil recharge aussi les stories', (
    tester,
  ) async {
    final repository = _RefreshCountingPostRepository();
    final container = ProviderContainer(
      overrides: [
        postRepositoryProvider.overrideWith((ref) => repository),
        feedRepositoryProvider.overrideWithValue(_EmptyFeedRepository()),
        myProfileAvatarProvider.overrideWith(
          (ref) async => const MyProfileAvatar(initial: '?'),
        ),
      ],
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.storyLoads, 1);

    container.read(homeRefreshRequestProvider.notifier).state++;
    await tester.pumpAndSettle();

    expect(repository.storyLoads, 2);
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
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
        overrides: [
          postRepositoryProvider.overrideWith((ref) => repository),
          myProfileAvatarProvider.overrideWith(
            (ref) async => const MyProfileAvatar(initial: '?'),
          ),
        ],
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
      'MayaStyle sur Arène : « J’adore ce look ! Qu’en pensez-vous ? »',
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

    expect(find.text('Merci, notre équipe va regarder.'), findsOneWidget);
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

  testWidgets('répondre à une réponse garde le commentaire d’origine', (
    tester,
  ) async {
    final repository = FakePostRepository();
    final post = repository.posts.firstWhere((item) => item.id == 'user-1');
    await _pump(
      tester: tester,
      child: PostDetailPage(postId: post.id, initialPost: post),
      repository: repository,
    );
    final repliesButton = find.byKey(
      const ValueKey('comment-replies-comment-user-1'),
    );
    await tester.scrollUntilVisible(
      repliesButton,
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(repliesButton);
    await tester.pumpAndSettle();
    final replyButton = find.byKey(
      const ValueKey('comment-reply-reply-user-1'),
    );
    await tester.tap(replyButton);
    await tester.pump();

    final input = tester.widget<TextField>(
      find.byKey(const ValueKey('post-comment-input')),
    );
    expect(input.controller!.text, '@Toi ');

    await tester.enterText(
      find.byKey(const ValueKey('post-comment-input')),
      '@Toi Encore merci !',
    );
    await tester.tap(find.byTooltip('Envoyer le commentaire'));
    await tester.pumpAndSettle();

    final reply = repository.repliesFor('user-1', 'comment-user-1').first;
    expect(reply.parentId, 'comment-user-1');
    expect(reply.text, '@Toi Encore merci !');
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
    final post = _withPortraitPhoto(postRepository.posts.first);

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          feedRepositoryProvider.overrideWithValue(_StoriesFeedRepository()),
          postRepositoryProvider.overrideWith((ref) => postRepository),
          myProfileAvatarProvider.overrideWith(
            (ref) async => const MyProfileAvatar(initial: '?'),
          ),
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
          myProfileAvatarProvider.overrideWith(
            (ref) async => const MyProfileAvatar(initial: '?'),
          ),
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

    final previousHttpClientProvider = debugNetworkImageHttpClientProvider;
    debugNetworkImageHttpClientProvider = () => _publicationImageHttpClient();
    try {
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
      await tester.runAsync(
        () => precacheImage(
          NetworkImage(_publicationImageUrl),
          tester.element(find.byType(PublicationCard)),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(PageView).first).width /
            tester.getSize(find.byType(PageView).first).height,
        closeTo(.8, .01),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/publication-fil.png'),
      );

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            postRepositoryProvider.overrideWith((ref) => FakePostRepository()),
            myProfileAvatarProvider.overrideWith(
              (ref) async => const MyProfileAvatar(initial: '?'),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: areneTheme(),
            home: PostDetailPage(postId: post.id, initialPost: post),
          ),
        ),
      );
      await tester.runAsync(() async {
        final context = tester.element(find.byType(PostDetailPage));
        await precacheImage(const AssetImage(AreneImages.logo), context);
        await precacheImage(NetworkImage(_publicationImageUrl), context);
      });
      await tester.pumpAndSettle();
      _postDetailScrollable(tester).position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.text('1/3'), findsNothing);
      final detailGallerySize = tester.getSize(find.byType(PageView).first);
      expect(
        detailGallerySize.width / detailGallerySize.height,
        closeTo(.8, .01),
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/publication-detail.png'),
      );
    } finally {
      debugNetworkImageHttpClientProvider = previousHttpClientProvider;
    }
  });

  testWidgets('goldens clairs de la publication et de la visionneuse', (
    tester,
  ) async {
    await _setViewport(tester);
    final postRepository = FakePostRepository();
    final post = _withPortraitPhoto(postRepository.posts.first);

    final previousHttpClientProvider = debugNetworkImageHttpClientProvider;
    debugNetworkImageHttpClientProvider = () => _publicationImageHttpClient();
    try {
      await _pump(
        tester: tester,
        child: Scaffold(
          body: SingleChildScrollView(child: PublicationCard(post: post)),
        ),
        repository: postRepository,
        theme: areneThemeClair(),
      );
      await tester.runAsync(
        () => precacheImage(
          NetworkImage(_publicationImageUrl),
          tester.element(find.byType(PublicationCard)),
        ),
      );
      await tester.pumpAndSettle();
      final gallerySize = tester.getSize(find.byType(PageView).first);
      expect(gallerySize.width / gallerySize.height, closeTo(.8, .01));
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
      expect(
        tester.widget<Scaffold>(find.byType(Scaffold).last).backgroundColor,
        ArenePalette.nuit.background,
      );
    } finally {
      debugNetworkImageHttpClientProvider = previousHttpClientProvider;
    }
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
    await tester.scrollUntilVisible(
      find.text('Tu as tout vu. Reviens plus tard !'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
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
    await tester.scrollUntilVisible(
      find.text('Tu as tout vu. Reviens plus tard !'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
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
    post = _withPortraitPhoto(repository.posts.first);
    final previousHttpClientProvider = debugNetworkImageHttpClientProvider;
    debugNetworkImageHttpClientProvider = () => _publicationImageHttpClient();
    try {
      await _pump(
        tester: tester,
        child: PostDetailPage(postId: post.id, initialPost: post),
        repository: repository,
        theme: areneThemeClair(),
      );
      await tester.runAsync(() async {
        final context = tester.element(find.byType(PostDetailPage));
        await precacheImage(const AssetImage(AreneImages.logo), context);
        await precacheImage(NetworkImage(_publicationImageUrl), context);
      });
      await tester.pumpAndSettle();
      _postDetailScrollable(tester).position.jumpTo(0);
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/publication-detail-clair.png'),
      );
    } finally {
      debugNetworkImageHttpClientProvider = previousHttpClientProvider;
    }
  });

  testWidgets(
    'golden des réponses et actions de commentaire dans les deux thèmes',
    (tester) async {
      await _setViewport(tester);
      final images = _commentGoldenImages();
      final imageClient = _CommentImageHttpClient(images);
      final previousHttpClientProvider = debugNetworkImageHttpClientProvider;
      debugNetworkImageHttpClientProvider = () => imageClient;
      try {
        for (final themeCase in <({ThemeData theme, String suffix})>[
          (theme: areneTheme(), suffix: ''),
          (theme: areneThemeClair(), suffix: '-clair'),
        ]) {
          final repository = _CommentsGoldenRepository();
          final post = repository.goldenPost;
          await _pump(
            tester: tester,
            child: PostDetailPage(postId: post.id, initialPost: post),
            repository: repository,
            theme: themeCase.theme,
            myAvatar: MyProfileAvatar(
              initial: 'M',
              url: _commentGoldenUrl('/commentaires-avatar-moi'),
            ),
          );
          final pageContext = tester.element(find.byType(PostDetailPage));
          for (final url in _commentGoldenUrls) {
            unawaited(precacheImage(NetworkImage(url), pageContext));
          }
          await tester.pumpAndSettle();
          await tester.runAsync(() async {
            await imageClient.allImagesLoaded.future.timeout(
              const Duration(seconds: 5),
              onTimeout: () => throw StateError(
                'Images reçues : ${imageClient.loadedPaths.join(', ')}',
              ),
            );
            await Future<void>.delayed(const Duration(milliseconds: 100));
          });
          await tester.pumpAndSettle();

          final repliesButton = find.byKey(
            const ValueKey('comment-replies-comment-1'),
          );
          await tester.scrollUntilVisible(
            repliesButton,
            120,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.tap(repliesButton);
          await tester.pumpAndSettle();

          expect(find.text('Merci beaucoup !'), findsOneWidget);
          expect(find.text('par MayaStyle'), findsOneWidget);
          expect(
            tester
                .widget<Semantics>(
                  find.byKey(
                    const ValueKey('comment-liked-by-author-maya-reply-1'),
                  ),
                )
                .properties
                .label,
            '❤ par MayaStyle',
          );
          expect(find.text('Cette tenue est magnifique.'), findsOneWidget);
          _postDetailScrollable(tester).position.jumpTo(0);
          await tester.pumpAndSettle();
          expect(_postDetailScrollable(tester).position.pixels, 0);
          expect(
            tester.getTopLeft(find.byType(PageView).first).dy,
            kToolbarHeight,
          );
          final mediaSize = tester.getSize(find.byType(PageView).first);
          expect(mediaSize.width / mediaSize.height, closeTo(1.55, .01));
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/commentaires-reponses${themeCase.suffix}.png',
            ),
          );
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
        }
      } finally {
        debugNetworkImageHttpClientProvider = previousHttpClientProvider;
      }
    },
  );

  testWidgets(
    'affiche le motif des publications de photo de profil et couverture',
    (tester) async {
      for (final (kind, label) in [
        (PostKind.avatarUpdate, 'a changé sa photo de profil'),
        (PostKind.coverUpdate, 'a changé sa photo de couverture'),
      ]) {
        final post = Post(
          id: 'profile-photo-${kind.name}',
          creatorId: 'creator',
          creatorName: 'Créatrice',
          initial: 'C',
          description: 'Une légende',
          media: const ['C'],
          likeCount: 0,
          commentCount: 0,
          createdAt: DateTime.utc(2026),
          kind: kind,
        );
        await _pump(
          tester: tester,
          child: Scaffold(
            body: ListView(children: [PublicationCard(post: post)]),
          ),
          repository: FakePostRepository(),
        );
        expect(find.text(label), findsOneWidget);
        await tester.pumpWidget(const SizedBox.shrink());
      }
    },
  );

  testWidgets('répond, aime et épingle un commentaire de son propre post', (
    tester,
  ) async {
    final repository = FakePostRepository();
    final post = repository.posts.firstWhere((item) => item.id == 'user-1');
    await _pump(
      tester: tester,
      child: PostDetailPage(postId: post.id, initialPost: post),
      repository: repository,
    );
    final likeButton = find.byKey(
      const ValueKey('comment-like-comment-user-1'),
    );
    await tester.scrollUntilVisible(
      likeButton,
      120,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('par Toi'), findsOneWidget);
    expect(
      tester
          .widget<Semantics>(
            find.byKey(
              const ValueKey('comment-liked-by-author-comment-user-1'),
            ),
          )
          .properties
          .label,
      '❤ par Toi',
    );
    expect(find.text('12'), findsOneWidget);
    await tester.tap(likeButton);
    await tester.pumpAndSettle();
    expect(repository.commentsFor(post.id).first.likeCount, 13);
    expect(repository.commentsFor(post.id).first.likedByMe, isTrue);

    final actions = find.byKey(
      const ValueKey('comment-actions-comment-user-1'),
    );
    await tester.tap(actions);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Désépingler'));
    await tester.pumpAndSettle();
    expect(repository.commentsFor(post.id).first.pinned, isFalse);
    expect(find.text('Épinglé'), findsNothing);

    await tester.tap(actions);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Épingler'));
    await tester.pumpAndSettle();
    expect(repository.commentsFor(post.id).first.pinned, isTrue);
    expect(find.text('Épinglé'), findsOneWidget);

    final replyButton = find.byKey(
      const ValueKey('comment-reply-comment-user-1'),
    );
    await tester.tap(replyButton);
    await tester.pumpAndSettle();
    final input = tester.widget<TextField>(
      find.byKey(const ValueKey('post-comment-input')),
    );
    expect(input.controller?.text, '@Koffi_Style ');
    expect(find.text('Réponse à Koffi_Style'), findsOneWidget);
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
  MyProfileAvatar? myAvatar,
}) async {
  await _setViewport(tester);
  await tester.pumpWidget(
    ProviderScope(
      key: scopeKey ?? UniqueKey(),
      overrides: [
        postRepositoryProvider.overrideWith((ref) => repository),
        myProfileAvatarProvider.overrideWith(
          (ref) async => myAvatar ?? const MyProfileAvatar(initial: '?'),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? areneTheme(),
        home: child,
      ),
    ),
  );
  if (find.byType(PostDetailPage).evaluate().isNotEmpty) {
    await tester.runAsync(
      () => precacheImage(
        const AssetImage(AreneImages.logo),
        tester.element(find.byType(PostDetailPage).first),
      ),
    );
  }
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
  Future<FeedPage> page(
    String? cursor, {
    FeedMode mode = FeedMode.forYou,
  }) async => FeedPage(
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

class _CommentsGoldenRepository extends FakePostRepository {
  final goldenPost = Post(
    id: 'maya-1',
    creatorId: 'maya',
    creatorName: 'MayaStyle',
    initial: 'M',
    description: 'Un look simple mais qui fait toute la différence ! #Mode #Style #Afrique',
    media: const ['M'],
    likeCount: 4200,
    commentCount: 312,
    // Relative à maintenant : « il y a 2 h » ne doit pas changer d'un jour à l'autre.
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    creatorVerified: true,
    ownerAvatarUrl: _commentGoldenUrl('/commentaires-avatar-maya'),
    mediaAssets: [
      PostMedia(
        id: 'comments-photo',
        kind: PostMediaKind.photo,
        imageUrl: _commentGoldenUrl('/commentaires-media'),
      ),
    ],
  );

  @override
  Post? findPost(String id) =>
      id == goldenPost.id ? goldenPost : super.findPost(id);

  @override
  void ensurePost(Post post) {}

  @override
  List<PostComment> commentsFor(String postId) {
    final comments = super.commentsFor(postId);
    if (postId != goldenPost.id) return comments;
    return comments.map(_withCommentGoldenAvatar).toList(growable: false);
  }

  @override
  List<PostComment> repliesFor(String postId, String commentId) {
    final replies = super.repliesFor(postId, commentId);
    if (postId != goldenPost.id) return replies;
    return replies.map(_withCommentGoldenAvatar).toList(growable: false);
  }
}

PostComment _withCommentGoldenAvatar(PostComment comment) {
  final imagePath = switch (comment.id) {
    'comment-1' => '/commentaires-avatar-lina',
    'comment-2' => '/commentaires-avatar-koffi',
    'comment-3' => '/commentaires-avatar-aicha',
    'maya-reply-1' => '/commentaires-avatar-maya',
    'maya-reply-2' => '/commentaires-avatar-koffi',
    _ => null,
  };
  return PostComment(
    id: comment.id,
    author: comment.author,
    initial: comment.initial,
    text: comment.text,
    createdAt: comment.createdAt,
    isMine: comment.isMine,
    status: comment.status,
    avatarUrl: imagePath == null ? null : _commentGoldenUrl(imagePath),
    parentId: comment.parentId,
    replyCount: comment.replyCount,
    likeCount: comment.likeCount,
    likedByMe: comment.likedByMe,
    likedByPostAuthor: comment.likedByPostAuthor,
    pinned: comment.pinned,
  );
}

const _publicationImageUrl = 'https://images.example.test/publication-portrait';

Post _withPortraitPhoto(Post post) => Post(
  id: '${post.id}-portrait',
  creatorId: post.creatorId,
  creatorName: post.creatorName,
  initial: post.initial,
  description: post.description,
  media: const ['M'],
  likeCount: post.likeCount,
  commentCount: post.commentCount,
  createdAt: post.createdAt,
  creatorVerified: post.creatorVerified,
  isMine: post.isMine,
  isLiked: post.isLiked,
  isFollowing: post.isFollowing,
  isSaved: post.isSaved,
  mediaKind: post.mediaKind,
  visibility: post.visibility,
  mediaAssets: const [
    PostMedia(
      id: 'publication-portrait',
      kind: PostMediaKind.photo,
      imageUrl: _publicationImageUrl,
      width: 1024,
      height: 1536,
    ),
  ],
  status: post.status,
  ownerAvatarUrl: post.ownerAvatarUrl,
  kind: post.kind,
);

_CommentImageHttpClient _publicationImageHttpClient() =>
    _CommentImageHttpClient({
      '/publication-portrait': File('test/fixtures/publier-photo.png')
          .readAsBytesSync(),
    });

const _commentGoldenUrls = [
  'https://images.example.test/commentaires-media',
  'https://images.example.test/commentaires-avatar-maya',
  'https://images.example.test/commentaires-avatar-lina',
  'https://images.example.test/commentaires-avatar-koffi',
  'https://images.example.test/commentaires-avatar-aicha',
  'https://images.example.test/commentaires-avatar-moi',
];

String _commentGoldenUrl(String path) => 'https://images.example.test$path';

Map<String, List<int>> _commentGoldenImages() {
  const fixtures = {
    '/commentaires-media': 'commentaires-media.png',
    '/commentaires-avatar-maya': 'commentaires-avatar-maya.png',
    '/commentaires-avatar-lina': 'commentaires-avatar-lina.png',
    '/commentaires-avatar-koffi': 'commentaires-avatar-koffi.png',
    '/commentaires-avatar-aicha': 'commentaires-avatar-aicha.png',
    '/commentaires-avatar-moi': 'commentaires-avatar-moi.png',
  };
  return {
    for (final entry in fixtures.entries)
      entry.key: File('test/fixtures/${entry.value}').readAsBytesSync(),
  };
}

class _CommentImageHttpClient implements HttpClient {
  _CommentImageHttpClient(this.images);

  final Map<String, List<int>> images;
  final Set<String> _loadedPaths = {};
  final Completer<void> allImagesLoaded = Completer<void>();
  Set<String> get loadedPaths => _loadedPaths;

  @override
  bool autoUncompress = true;

  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    final bytes = images[url.path];
    if (bytes == null) {
      throw HttpException('Image de test inconnue : ${url.path}', uri: url);
    }
    return _CommentImageHttpClientRequest(bytes, () {
      _loadedPaths.add(url.path);
      if (_loadedPaths.length == images.length &&
          !allImagesLoaded.isCompleted) {
        allImagesLoaded.complete();
      }
    });
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CommentImageHttpClientRequest implements HttpClientRequest {
  _CommentImageHttpClientRequest(this.bytes, this.onLoaded);

  final List<int> bytes;
  final VoidCallback onLoaded;

  @override
  HttpHeaders get headers => _CommentImageHttpHeaders();

  @override
  Future<HttpClientResponse> close() async =>
      _CommentImageHttpClientResponse(bytes, onLoaded);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CommentImageHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  _CommentImageHttpClientResponse(this.bytes, this.onLoaded);

  final List<int> bytes;
  final VoidCallback onLoaded;

  @override
  int get statusCode => HttpStatus.ok;

  @override
  int get contentLength => bytes.length;

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  HttpHeaders get headers => _CommentImageHttpHeaders();

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream<List<int>>.value(bytes).listen(
    onData,
    onError: onError,
    onDone: () {
      onLoaded();
      onDone?.call();
    },
    cancelOnError: cancelOnError,
  );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _CommentImageHttpHeaders implements HttpHeaders {
  @override
  void add(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _RefreshCountingPostRepository extends FakePostRepository {
  var storyLoads = 0;

  @override
  Future<void> loadStories({bool followingOnly = false}) async {
    storyLoads++;
    await super.loadStories(followingOnly: followingOnly);
  }
}

class _EmptyFeedRepository implements FeedRepository {
  @override
  Future<int> countNewPosts(DateTime after) async => 0;

  @override
  Future<FeedPage> page(
    String? cursor, {
    FeedMode mode = FeedMode.forYou,
  }) async => const FeedPage(items: [], nextCursor: null);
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
        myProfileAvatarProvider.overrideWith(
          (ref) async => const MyProfileAvatar(initial: '?'),
        ),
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

class _StoryUploadPostRepository extends FakePostRepository {
  _StoryUploadPostRepository({
    required this.uploadResult,
    required this.refreshStatuses,
  });

  final Completer<UploadedMedia> uploadResult;
  final List<String> refreshStatuses;
  final List<String> createdMediaIds = [];
  var uploadCount = 0;
  var refreshCount = 0;

  @override
  Future<UploadedMedia> uploadMedia(
    XFile file, {
    MediaUploadProgress? onProgress,
  }) {
    uploadCount++;
    onProgress?.call(50, 100);
    return uploadResult.future;
  }

  @override
  Future<UploadedMedia> refreshMedia(String mediaId) async {
    final status = refreshStatuses[refreshCount++];
    return UploadedMedia(id: mediaId, status: status);
  }

  @override
  Future<CreatorStory> createStory({
    required List<String> mediaIds,
    required PostVisibility visibility,
  }) async {
    createdMediaIds.addAll(mediaIds);
    return CreatorStory(
      id: 'my-new-story',
      creatorName: 'Moi',
      initial: 'M',
      frames: const ['M'],
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
      isMine: true,
    );
  }
}
