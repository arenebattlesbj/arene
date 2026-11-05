import 'package:arene_mobile/core/design/arene_palette.dart';
import 'package:arene_mobile/core/design/arene_images.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/network/my_profile_avatar_provider.dart';
import 'package:arene_mobile/features/duels/data/feed_repository.dart';
import 'package:arene_mobile/features/duels/data/fake_duel_repository.dart';
import 'package:arene_mobile/features/duels/presentation/feed_controller.dart';
import 'package:arene_mobile/features/home/presentation/home_page.dart';
import 'package:arene_mobile/features/notifications/notifications_provider.dart';
import 'package:arene_mobile/features/posts/data/fake_post_repository.dart';
import 'package:arene_mobile/features/posts/presentation/post_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/polices.dart';

void main() {
  setUpAll(chargerPolicesArene);

  for (final (label, palette) in [
    ('nuit', ArenePalette.nuit),
    ('clair', ArenePalette.clair),
  ]) {
    testWidgets('golden Tendances en $label', (tester) async {
      final repository = _DiscoveryFeedRepository();
      await _pumpHome(tester, repository, palette);
      await tester.tap(find.text('Tendances'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Ça buzz'), findsOneWidget);
      expect(find.text('Créateurs populaires'), findsOneWidget);
      expect(find.textContaining('#danse'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/fil-tendances-$label.png'),
      );
    });

    testWidgets('golden Suivis avec des contenus en $label', (tester) async {
      final repository = _DiscoveryFeedRepository(followingHasItems: true);
      await _pumpHome(tester, repository, palette);
      await tester.tap(find.text('Suivis'));
      await tester.pumpAndSettle();

      expect(
        find.text('Suis des créateurs pour voir leurs publications ici.'),
        findsNothing,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/fil-suivis-$label.png'),
      );
    });

    testWidgets('golden Suivis sans abonnements en $label', (tester) async {
      final repository = _DiscoveryFeedRepository();
      await _pumpHome(tester, repository, palette);
      await tester.tap(find.text('Suivis'));
      await tester.pumpAndSettle();

      expect(
        find.text('Suis des créateurs pour voir leurs publications ici.'),
        findsOneWidget,
      );
      expect(find.text('Créateurs à découvrir'), findsOneWidget);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/fil-suivis-vide-$label.png'),
      );
    });
  }
}

Future<void> _pumpHome(
  WidgetTester tester,
  FeedRepository repository,
  ArenePalette palette,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        feedRepositoryProvider.overrideWithValue(repository),
        postRepositoryProvider.overrideWith((ref) => FakePostRepository()),
        notificationUnreadCountProvider.overrideWith((ref) async => 0),
        myProfileAvatarProvider.overrideWith(
          (ref) async => const MyProfileAvatar(initial: '?'),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: areneTheme(palette),
        home: const HomePage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final target = tester.element(find.byType(Scaffold).first);
    await precacheImage(AssetImage(AreneImages.logo), target);
    await precacheImage(AssetImage(AreneImages.coupes.heureDuVerdict), target);
  });
  await tester.pumpAndSettle();
}

class _DiscoveryFeedRepository extends FakeFeedRepository {
  _DiscoveryFeedRepository({this.followingHasItems = false})
    : super(delay: Duration.zero);

  final bool followingHasItems;
  static final _creator = FeedCreator(
    id: 'creator-nova',
    name: 'Nova',
    followers: 245000,
    campName: 'Camp de Nova',
    campColorId: 'lagoon',
  );

  @override
  Future<FeedPage> page(
    String? cursor, {
    FeedMode mode = FeedMode.forYou,
  }) async {
    if (mode == FeedMode.following) {
      return FeedPage(
        items: followingHasItems
            ? [
                FeedEntry(
                  id: 'followed-duel',
                  type: FeedItemType.duel,
                  duel: FakeDuelRepository.sampleDuels.first,
                ),
              ]
            : const [],
        nextCursor: null,
        suggestedCreators: followingHasItems ? const [] : [_creator],
      );
    }
    final page = await super.page(cursor, mode: FeedMode.forYou);
    return FeedPage(
      items: page.items,
      nextCursor: page.nextCursor,
      trendingCreators: mode == FeedMode.trends ? [_creator] : const [],
      trendingHashtags: mode == FeedMode.trends
          ? const [FeedHashtag(tag: 'danse', uses: 1200)]
          : const [],
    );
  }
}
