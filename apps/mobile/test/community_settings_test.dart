import 'package:arene_api_client/arene_api_client.dart';
import 'package:arene_mobile/app/app.dart';
import 'package:arene_mobile/app/router.dart';
import 'package:arene_mobile/core/design/arene_palette.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/network/notification_api_service.dart';
import 'package:arene_mobile/core/settings/gift_sounds_preference.dart';
import 'package:arene_mobile/core/settings/theme_preference.dart';
import 'package:arene_mobile/features/communities/data/community_repository.dart';
import 'package:arene_mobile/features/communities/presentation/community_pages.dart';
import 'package:arene_mobile/features/help/presentation/help_page.dart';
import 'package:arene_mobile/features/notifications/presentation/notifications_page.dart';
import 'package:arene_mobile/features/search/data/search_repository.dart';
import 'package:arene_mobile/features/search/presentation/search_page.dart';
import 'package:arene_mobile/features/settings/presentation/settings_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'support/polices.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(chargerPolicesArene);

  testWidgets('les camps et les communautés affichent un état lisible', (
    tester,
  ) async {
    await _pump(tester, const CommunitiesPage());

    expect(find.text('Team A'), findsOneWidget);
    expect(find.text('Les communautés arrivent bientôt.'), findsOneWidget);
    expect(find.text('Gaming'), findsNothing);
  });

  testWidgets('le choix du camp est confirmé après enregistrement', (
    tester,
  ) async {
    final repository = _TestCommunityRepository();
    await _pump(
      tester,
      const CommunitiesPage(),
      communityRepository: repository,
    );

    await tester.tap(find.text('Choisir').first);
    await tester.pumpAndSettle();

    expect(repository.selectedSide, 'A');
    expect(find.text('Ton choix est enregistré.'), findsOneWidget);
  });

  testWidgets('un échec de choix ne présente pas le camp comme rejoint', (
    tester,
  ) async {
    final repository = _TestCommunityRepository(failJoin: true);
    await _pump(
      tester,
      const CommunitiesPage(),
      communityRepository: repository,
    );

    await tester.tap(find.text('Choisir').first);
    await tester.pumpAndSettle();

    expect(find.text('Ton choix est enregistré.'), findsNothing);
    expect(find.text('Une erreur est survenue. Réessaie.'), findsOneWidget);
  });

  testWidgets('un camp absent et une erreur réseau ont des états explicites', (
    tester,
  ) async {
    await _pump(
      tester,
      const CommunitiesPage(),
      communityRepository: _TestCommunityRepository(noCamp: true),
    );
    expect(
      find.text('Aucun camp n’est disponible cette semaine.'),
      findsOneWidget,
    );

    await _pump(
      tester,
      const CommunitiesPage(),
      communityRepository: _TestCommunityRepository(failFetch: true),
    );
    expect(
      find.text('Impossible de charger le camp de la semaine.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'les abonnements se chargent en continu et le désabonnement est confirmé',
    (tester) async {
      final repository = _TestFollowRepository();
      await _pump(tester, const FollowersPage(), followRepository: repository);

      expect(find.text('Maya'), findsOneWidget);
      await tester.tap(find.text('Abonnements'));
      await tester.pumpAndSettle();
      expect(find.text('Nova'), findsOneWidget);
      expect(find.text('Afi'), findsOneWidget);

      await tester.tap(find.text('Suivi').first);
      await tester.pumpAndSettle();
      expect(repository.isFollowing, isFalse);
      expect(find.text('Aucun membre dans cette liste.'), findsOneWidget);
    },
  );

  testWidgets('goldens des abonnés en Nuit et Clair à 390 × 844', (
    tester,
  ) async {
    await _pump(
      tester,
      const FollowersPage(),
      followRepository: _GoldenFollowRepository(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/abonnes.png'),
    );

    await _pump(
      tester,
      const FollowersPage(),
      followRepository: _GoldenFollowRepository(),
      theme: areneThemeClair(),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/abonnes-clair.png'),
    );
  });

  testWidgets('un signalement indique clairement qu’il n’est pas envoyé', (
    tester,
  ) async {
    await _pump(tester, const HelpPage());
    await tester.tap(find.text('Signaler un contenu'));
    await tester.pumpAndSettle();

    var sendButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Envoyer'),
    );
    expect(sendButton.onPressed, isNull);

    await tester.tap(find.text('Harcèlement'));
    await tester.pumpAndSettle();
    sendButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Envoyer'),
    );
    expect(sendButton.onPressed, isNotNull);

    await tester.tap(find.widgetWithText(FilledButton, 'Envoyer'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Signalement non envoyé : cette fonction n’est pas encore disponible.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('le contact assistance ne prétend pas envoyer de message', (
    tester,
  ) async {
    await _pump(tester, const HelpPage());
    await tester.tap(find.text('Nous contacter'));
    await tester.pumpAndSettle();

    expect(
      find.text('Contact indisponible : aucun message n’a été envoyé.'),
      findsOneWidget,
    );
  });

  testWidgets('se déconnecter demande confirmation', (tester) async {
    await _pump(tester, const SettingsPage());
    final logoutButton = tester.getRect(find.text('Se déconnecter'));
    expect(logoutButton.bottom, lessThanOrEqualTo(844));
    await tester.tap(find.text('Se déconnecter').first);
    await tester.pumpAndSettle();

    expect(find.text('Se déconnecter ?'), findsOneWidget);
    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();
    expect(find.text('Se déconnecter ?'), findsNothing);
  });

  testWidgets(
    'la confidentialité, pas encore branchée, est annoncée « Bientôt »',
    (tester) async {
      await _pump(tester, const SettingsPage());
      final ligne = find.ancestor(
        of: find.text('Confidentialité'),
        matching: find.byType(ListTile),
      );
      expect(
        find.descendant(of: ligne, matching: find.text('Bientôt')),
        findsOneWidget,
      );
      await tester.tap(find.text('Confidentialité'));
      await tester.pumpAndSettle();
      expect(find.text('Qui peut voir mes votes'), findsNothing);
    },
  );

  testWidgets('le réglage des cris est partagé et enregistré', (tester) async {
    await _setViewport(tester);
    final preferenceStore = _MemoryGiftSoundsPreferenceStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          _notificationServiceOverride,
          giftSoundsPreferenceStoreProvider.overrideWithValue(preferenceStore),
        ],
        child: MaterialApp(
          theme: areneTheme(),
          home: const NotificationsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cris des cadeaux'), findsNothing);
    await tester.tap(find.text('Préférences de notifications'));
    await tester.pumpAndSettle();
    final switchTile = find.ancestor(
      of: find.text('Cris des cadeaux'),
      matching: find.byType(SwitchListTile),
    );
    expect(tester.widget<SwitchListTile>(switchTile).value, isTrue);
    await tester.tap(switchTile);
    await tester.pumpAndSettle();

    expect(tester.widget<SwitchListTile>(switchTile).value, isFalse);
    expect(preferenceStore.enabled, isFalse);
  });

  testWidgets('les paramètres principaux ne gardent que les lignes prévues', (
    tester,
  ) async {
    await _pump(tester, const SettingsPage());

    expect(find.text('Cris des cadeaux'), findsNothing);
    expect(find.text('Données mobiles'), findsNothing);
  });

  testWidgets('la loupe et la cloche ouvrent leurs écrans', (tester) async {
    final router = createAreneRouter(initialLocation: '/accueil');
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          _notificationServiceOverride,
          _searchRepositoryOverride,
          _recentSearchesStoreOverride,
        ],
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Rechercher'));
    await tester.pumpAndSettle();
    expect(find.byType(SearchPage), findsOneWidget);

    router.go('/accueil');
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is IconButton &&
            widget.tooltip?.contains('notifications non lues') == true,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);
  });

  testWidgets(
    'les écrans d’aide et de réglage gardent leurs goldens 390 × 844',
    (tester) async {
      await _setViewport(tester);
      final pages = <(String, String)>[
        ('/notifications', 'goldens/notifications-reglages.png'),
        ('/recherche', 'goldens/recherche.png'),
        ('/parametres', 'goldens/parametres.png'),
        ('/aide', 'goldens/centre-aide.png'),
      ];

      for (final (path, golden) in pages) {
        final router = createAreneRouter(initialLocation: path);
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              _notificationServiceOverride,
              _searchRepositoryOverride,
              _recentSearchesStoreOverride,
              communityRepositoryProvider.overrideWithValue(
                _TestCommunityRepository(),
              ),
              followRepositoryProvider.overrideWithValue(
                _TestFollowRepository(),
              ),
              giftSoundsPreferenceStoreProvider.overrideWithValue(
                _MemoryGiftSoundsPreferenceStore(),
              ),
            ],
            child: AreneApp(router: router),
          ),
        );
        await tester.pumpAndSettle();
        if (path == '/recherche') {
          await tester.enterText(find.byType(TextField), 'nova');
          await tester.pump(const Duration(milliseconds: 351));
          await tester.pumpAndSettle();
        }
        await expectLater(find.byType(MaterialApp), matchesGoldenFile(golden));
        await tester.pumpWidget(const SizedBox());
        router.dispose();
      }
    },
  );

  testWidgets('golden clair des Paramètres à 390 × 844', (tester) async {
    await _setViewport(tester);
    final router = createAreneRouter(initialLocation: '/parametres');
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          themePreferenceStoreProvider.overrideWithValue(
            _LightThemePreferenceStore(),
          ),
        ],
        child: AreneApp(router: router),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/parametres-clair.png'),
    );
  });

  testWidgets('goldens clairs des notifications et de la recherche', (
    tester,
  ) async {
    await _setViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          _notificationServiceOverride,
          giftSoundsPreferenceStoreProvider.overrideWithValue(
            _MemoryGiftSoundsPreferenceStore(),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneThemeClair(),
          home: const NotificationsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/notifications-clair.png'),
    );

    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [_searchRepositoryOverride, _recentSearchesStoreOverride],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: areneThemeClair(),
          home: const SearchPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'nova');
    await tester.pump(const Duration(milliseconds: 351));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/recherche-clair.png'),
    );

    // Après « Suivre » et « Rejoindre », le texte reste lisible en clair.
    await tester.tap(find.text('Suivre').first);
    await tester.tap(find.text('Rejoindre').first);
    await tester.pumpAndSettle();
    for (final label in ['Suivi', 'Membre']) {
      final text = tester.widget<Text>(find.text(label).first);
      final style = DefaultTextStyle.of(tester.element(find.text(label).first))
          .style
          .merge(text.style);
      expect(style.color, ArenePalette.clair.text, reason: label);
    }
  });
}

class _LightThemePreferenceStore implements ThemePreferenceStore {
  @override
  Future<AreneThemePreference?> readPreference() async =>
      AreneThemePreference.clair;

  @override
  Future<void> writePreference(AreneThemePreference preference) async {}
}

final _notificationServiceOverride = notificationApiServiceProvider
    .overrideWith((ref) async => _TestNotificationApiService());
final _searchRepositoryOverride = searchRepositoryProvider.overrideWithValue(
  _TestSearchRepository(),
);
final _recentSearchesStoreOverride = recentSearchesStoreProvider
    .overrideWithValue(_TestRecentSearchesStore());

class _TestSearchRepository implements SearchRepository {
  final Set<String> following = {};
  final Set<String> members = {};

  @override
  Future<SearchPageResult> search({
    required String query,
    required String type,
    String? cursor,
  }) async {
    final items = <SearchResult>[
      _creator('maya', 'MayaStyle', 'Mode', 245000),
      _creator('zenith', 'Zenith_Officiel', 'Musique', 182000),
      _tribe('camp-orange', 'Camp Orange', 12400),
      _tribe('danse-talent', 'Danse & Talent', 8700),
      _creator('lina', 'Lina Style', 'Mode', 98000),
      _tribe('humour-detente', 'Humour & Détente', 6200),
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

  SearchResult _creator(
    String id,
    String name,
    String category,
    int followers,
  ) => SearchResult(
    id: id,
    type: 'creators',
    title: name,
    ownerId: id,
    createdAt: DateTime.utc(2026, 11, 5),
    verified: true,
    category: category,
    followerCount: followers,
    memberCount: 0,
    isFollowing: following.contains(id),
    isMember: false,
  );

  SearchResult _tribe(String id, String name, int membersCount) {
    final creatorId = switch (id) {
      'camp-orange' => 'maya',
      'danse-talent' => 'zenith',
      _ => 'lina',
    };
    return SearchResult(
      id: id,
      type: 'communities',
      title: name,
      ownerId: creatorId,
      createdAt: DateTime.utc(2026, 11, 4),
      verified: false,
      category: null,
      followerCount: 0,
      memberCount: members.contains(creatorId)
          ? membersCount + 1
          : membersCount,
      isFollowing: false,
      isMember: members.contains(creatorId),
    );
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
    joined ? members.add(creatorId) : members.remove(creatorId);
  }
}

class _TestRecentSearchesStore implements RecentSearchesStore {
  @override
  Future<List<String>> read() async => [];

  @override
  Future<void> write(List<String> searches) async {}

  @override
  Future<void> clear() async {}
}

class _TestCommunityRepository implements CommunityRepository {
  _TestCommunityRepository({
    this.noCamp = false,
    this.failFetch = false,
    this.failJoin = false,
  });

  final bool noCamp;
  final bool failFetch;
  final bool failJoin;
  String? selectedSide;

  @override
  Future<WeeklyCamp?> fetchCurrentCamp() async {
    if (failFetch) {
      throw const CommunityRepositoryException('serveur indisponible.');
    }
    if (noCamp) return null;
    return _camp();
  }

  @override
  Future<WeeklyCamp> joinCamp(String side) async {
    if (failJoin) {
      throw const CommunityRepositoryException('serveur indisponible.');
    }
    selectedSide = side;
    return _camp();
  }

  WeeklyCamp _camp() => WeeklyCamp(
    weekStart: '2026-10-26',
    nameA: 'Team A',
    nameB: 'Team B',
    membersA: 120,
    membersB: 98,
    selectedSide: selectedSide,
    startsAt: DateTime.utc(2026, 10, 26),
    endsAt: DateTime.utc(2026, 11, 2),
  );
}

class _TestFollowRepository implements FollowRepository {
  var isFollowing = true;

  @override
  Future<FollowConnectionsPage> fetchConnections({
    required bool following,
    String? cursor,
  }) async {
    if (following) {
      if (!isFollowing) return const FollowConnectionsPage(items: []);
      if (cursor == null) {
        return const FollowConnectionsPage(
          items: [
            FollowMember(
              id: 'nova-id',
              name: 'Nova',
              verified: true,
              followers: 12300,
              isFollowing: true,
            ),
          ],
          nextCursor: 'next',
        );
      }
      return const FollowConnectionsPage(
        items: [
          FollowMember(
            id: 'afi-id',
            name: 'Afi',
            verified: false,
            followers: 0,
            isFollowing: true,
          ),
        ],
      );
    }
    return const FollowConnectionsPage(
      items: [
        FollowMember(
          id: 'maya-id',
          name: 'Maya',
          verified: false,
          followers: 245000,
          isFollowing: false,
        ),
      ],
    );
  }

  @override
  Future<void> setFollowing(FollowMember member, bool isFollowing) async {
    this.isFollowing = isFollowing;
  }
}

class _GoldenFollowRepository implements FollowRepository {
  @override
  Future<FollowConnectionsPage> fetchConnections({
    required bool following,
    String? cursor,
  }) async => FollowConnectionsPage(
    items: [
      const FollowMember(
        id: 'koffi',
        name: 'Koffi_Style',
        verified: true,
        followers: 1200,
        isFollowing: true,
      ),
      const FollowMember(
        id: 'lina',
        name: 'Lina_Off',
        verified: false,
        followers: 892,
        isFollowing: false,
      ),
      const FollowMember(
        id: 'zenith',
        name: 'Zenith_Officiel',
        verified: true,
        followers: 765,
        isFollowing: false,
      ),
      const FollowMember(
        id: 'aicha',
        name: 'Aicha_Danse',
        verified: false,
        followers: 654,
        isFollowing: false,
      ),
      const FollowMember(
        id: 'solo',
        name: 'Solo_Talent',
        verified: false,
        followers: 521,
        isFollowing: false,
      ),
    ],
  );

  @override
  Future<void> setFollowing(FollowMember member, bool isFollowing) async {}
}

class _TestNotificationApiService implements NotificationApiService {
  @override
  Future<NotificationPageResponse> loadInbox({
    String? cursor,
    int limit = 20,
    String filter = 'all',
  }) async => NotificationPageResponse(
    items: [
      _notification(
        id: 'verdict',
        category: NotificationResponseCategoryEnum.duelVerdict,
        title: 'L’Heure du Verdict commence à 21 h',
        body: 'Les résultats seront révélés ce soir.',
      ),
      _notification(
        id: 'decisive',
        category: NotificationResponseCategoryEnum.decisiveVote,
        title: 'Ta voix a été décisive dans le duel de Maya',
        body: 'Merci d’avoir voté.',
        readAt: DateTime.now(),
      ),
      _notification(
        id: 'badge',
        category: NotificationResponseCategoryEnum.badge,
        title: 'Tu as gagné le badge Première victoire',
        body: 'Cette distinction rejoint ton profil.',
        readAt: DateTime.now(),
      ),
      _notification(
        id: 'challenge',
        category: NotificationResponseCategoryEnum.challenge,
        title: 'Un nouveau défi t’attend dans ta communauté',
        body: 'Découvre le défi du jour.',
      ),
      _notification(
        id: 'follow',
        category: NotificationResponseCategoryEnum.follow,
        title: 'Zenith_Officiel a commencé à te suivre',
        body: 'Un nouveau membre te suit.',
        readAt: DateTime.now(),
      ),
      _notification(
        id: 'comment',
        category: NotificationResponseCategoryEnum.comment,
        title: 'Lina a commenté ta publication',
        body: 'Une nouvelle réponse est disponible.',
        readAt: DateTime.now(),
      ),
      _notification(
        id: 'live',
        category: NotificationResponseCategoryEnum.live,
        title: 'Le duel de ce soir est en ligne',
        body: 'La publication est prête à être regardée.',
        readAt: DateTime.now(),
      ),
    ],
    nextCursor: cursor == null ? 'next' : null,
  );

  @override
  Future<int> loadUnreadCount() async => 2;

  @override
  Future<void> markRead(String id) async {}

  @override
  Future<void> markAllRead() async {}

  @override
  Future<List<NotificationPushPreference>> loadPreferences() async => const [
    NotificationPushPreference(category: 'duel_verdict', pushEnabled: true),
    NotificationPushPreference(category: 'decisive_vote', pushEnabled: true),
    NotificationPushPreference(category: 'badge', pushEnabled: true),
    NotificationPushPreference(category: 'challenge', pushEnabled: true),
    NotificationPushPreference(category: 'follow', pushEnabled: true),
    NotificationPushPreference(category: 'comment', pushEnabled: true),
    NotificationPushPreference(category: 'live', pushEnabled: true),
    NotificationPushPreference(category: 'moderation', pushEnabled: true),
  ];

  @override
  Future<void> setPreference({
    required String category,
    required bool pushEnabled,
  }) async {}

  NotificationResponse _notification({
    required String id,
    required NotificationResponseCategoryEnum category,
    required String title,
    required String body,
    DateTime? readAt,
  }) => NotificationResponse(
    id: id,
    category: category,
    title: title,
    body: body,
    routeType: 'duel',
    routeId: id,
    createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    readAt: readAt,
    sourceUserName: null,
    sourceAvatarUrl: null,
  );
}

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  CommunityRepository? communityRepository,
  FollowRepository? followRepository,
  ThemeData? theme,
}) async {
  await _setViewport(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        _notificationServiceOverride,
        communityRepositoryProvider.overrideWithValue(
          communityRepository ?? _TestCommunityRepository(),
        ),
        followRepositoryProvider.overrideWithValue(
          followRepository ?? _TestFollowRepository(),
        ),
        giftSoundsPreferenceStoreProvider.overrideWithValue(
          _MemoryGiftSoundsPreferenceStore(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme ?? areneTheme(),
        home: page,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _MemoryGiftSoundsPreferenceStore implements GiftSoundsPreferenceStore {
  bool? enabled = true;

  @override
  Future<bool?> readEnabled() async => enabled;

  @override
  Future<void> writeEnabled(bool value) async {
    enabled = value;
  }
}

Future<void> _setViewport(WidgetTester tester) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}
