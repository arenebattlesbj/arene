import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/features/search/data/search_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/polices.dart';

void main() {
  setUpAll(chargerPolicesArene);

  testWidgets(
    'recherche, filtres, abonnements et adhésions utilisent le serveur',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final repository = _MemorySearchRepository();
      final recentSearches = _MemoryRecentSearchesStore();
      final router = createAreneRouter(initialLocation: '/recherche');
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            searchRepositoryProvider.overrideWithValue(repository),
            recentSearchesStoreProvider.overrideWithValue(recentSearches),
          ],
          child: AreneApp(router: router),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'nova');
      await tester.pump(const Duration(milliseconds: 351));
      await tester.pumpAndSettle();

      expect(repository.queries, [('nova', 'all')]);
      expect(find.text('Nova'), findsNWidgets(2));
      expect(find.text('Camp de Nova'), findsOneWidget);

      await tester.tap(find.text('Suivre'));
      await tester.pumpAndSettle();
      expect(repository.following, {'creator-nova'});
      expect(find.text('Suivi'), findsOneWidget);

      await tester.tap(find.text('Rejoindre'));
      await tester.pumpAndSettle();
      expect(repository.memberships, {'creator-nova'});
      expect(find.text('Membre'), findsOneWidget);
      expect(recentSearches.searches, ['nova']);
    },
  );
}

class _MemorySearchRepository implements SearchRepository {
  final List<(String, String)> queries = [];
  final Set<String> following = {};
  final Set<String> memberships = {};

  @override
  Future<SearchPageResult> search({
    required String query,
    required String type,
    String? cursor,
  }) async {
    queries.add((query, type));
    final items = <SearchResult>[
      SearchResult(
        id: 'creator-nova',
        type: 'creators',
        title: 'Nova',
        ownerId: 'creator-nova',
        createdAt: DateTime.utc(2026, 11, 5),
        verified: true,
        category: 'Musique',
        followerCount: 245000,
        memberCount: 0,
        isFollowing: following.contains('creator-nova'),
        isMember: false,
      ),
      SearchResult(
        id: 'tribe-nova',
        type: 'communities',
        title: 'Camp de Nova',
        ownerId: 'creator-nova',
        createdAt: DateTime.utc(2026, 11, 4),
        verified: false,
        category: null,
        followerCount: 0,
        memberCount: memberships.contains('creator-nova') ? 1 : 0,
        isFollowing: false,
        isMember: memberships.contains('creator-nova'),
      ),
      SearchResult(
        id: 'post-nova',
        type: 'posts',
        title: 'Nova',
        ownerId: 'creator-nova',
        createdAt: DateTime.utc(2026, 11, 3),
        body: 'Une publication récente',
        verified: false,
        category: null,
        followerCount: 0,
        memberCount: 0,
        isFollowing: false,
        isMember: false,
      ),
    ];
    final filtered = switch (type) {
      'creators' => items.where((item) => item.type == 'creators').toList(),
      'posts' => items.where((item) => item.type == 'posts').toList(),
      'communities' =>
        items.where((item) => item.type == 'communities').toList(),
      _ => items,
    };
    return SearchPageResult(items: filtered, nextCursor: null);
  }

  @override
  Future<void> setFollowing(String userId, {required bool following}) async {
    following ? this.following.add(userId) : this.following.remove(userId);
  }

  @override
  Future<void> setTribeMembership(
    String creatorId, {
    required bool joined,
  }) async {
    joined ? memberships.add(creatorId) : memberships.remove(creatorId);
  }
}

class _MemoryRecentSearchesStore implements RecentSearchesStore {
  List<String> searches = [];

  @override
  Future<List<String>> read() async => List.of(searches);

  @override
  Future<void> write(List<String> value) async => searches = List.of(value);

  @override
  Future<void> clear() async => searches = [];
}
