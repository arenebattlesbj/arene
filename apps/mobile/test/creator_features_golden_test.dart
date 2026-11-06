import 'package:arene_mobile/core/design/arene_palette.dart';
import 'package:arene_mobile/core/design/arene_theme.dart';
import 'package:arene_mobile/core/moderation/moderation_repository.dart';
import 'package:arene_mobile/core/widgets/moderation_actions_menu.dart';
import 'package:arene_mobile/features/communities/data/community_repository.dart';
import 'package:arene_mobile/features/communities/presentation/community_pages.dart';
import 'package:arene_mobile/features/profile/data/creator_features_repository.dart';
import 'package:arene_mobile/features/profile/domain/profile.dart';
import 'package:arene_mobile/features/profile/presentation/blocked_accounts_page.dart';
import 'package:arene_mobile/features/profile/presentation/creator_feature_pages.dart';
import 'package:arene_mobile/features/profile/presentation/creator_profile_page.dart';
import 'package:arene_mobile/features/profile/presentation/profile_page.dart';
import 'package:arene_mobile/features/profile/presentation/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/polices.dart';

void main() {
  setUpAll(chargerPolicesArene);

  for (final (themeName, palette) in [
    ('nuit', ArenePalette.nuit),
    ('clair', ArenePalette.clair),
  ]) {
    testWidgets('goldens créateur et communautés en $themeName', (tester) async {
      await _pump(
        tester,
        CreatorApplicationPage(),
        palette,
        [
          creatorApplicationProvider.overrideWith(
            (ref) async => const CreatorApplicationState(status: 'none'),
          ),
        ],
      );
      await _expectGolden(tester, 'devenir-createur-$themeName.png');

      await _pump(
        tester,
        CreatorProfilePage(creatorId: 'creator-1'),
        palette,
        [
          creatorProfileProvider.overrideWith(
            (ref, id) async => _creatorProfile(),
          ),
          myProfileProvider.overrideWith((ref) async => _myProfile()),
        ],
      );
      expect(find.text('Défier'), findsOneWidget);
      await _expectGolden(tester, 'profil-createur-defier-$themeName.png');

      await _pump(
        tester,
        const CreatorChallengesPage(),
        palette,
        [
          creatorChallengesProvider.overrideWith(
            (ref) async => [
              CreatorChallengeItem(
                id: 'challenge-1',
                challengerId: 'creator-1',
                challengerName: 'Nova',
                challengedId: 'member-1',
                challengedName: 'Afi',
                question: 'Meilleure danse sur Gbê',
                status: 'pending',
                expiresAt: DateTime.utc(2026, 11, 6),
              ),
            ],
          ),
          myProfileProvider.overrideWith((ref) async => _myProfile()),
        ],
      );
      expect(find.text('Accepter'), findsOneWidget);
      await _expectGolden(tester, 'defi-recu-$themeName.png');

      await _pump(
        tester,
        const ProfilePage(),
        palette,
        [
          myProfileProvider.overrideWith((ref) async => _myProfile()),
        ],
      );
      await tester.tap(find.byTooltip('Personnaliser mon camp'));
      await tester.pumpAndSettle();
      await _expectGolden(tester, 'personnaliser-camp-$themeName.png');

      await _pump(
        tester,
        const CommunitiesPage(),
        palette,
        [
          creatorCommunitiesProvider.overrideWith(
            (ref) async => (
              joined: [
                _community(isMember: true),
              ],
              discover: [
                _community(
                  creatorId: 'creator-2',
                  creatorName: 'Maya',
                  name: 'Tribu Maya',
                ),
              ],
            ),
          ),
          weeklyCampProvider.overrideWith(
            (ref) async => _weeklyCamp(),
          ),
        ],
      );
      await _expectGolden(tester, 'communautes-$themeName.png');

      await _pump(
        tester,
        const CreatorTribeScreen(creatorId: 'creator-1'),
        palette,
        [
          creatorTribeProvider.overrideWith(
            (ref, id) async => const CreatorTribePage(
              creatorId: 'creator-1',
              creatorName: 'Nova',
              memberCount: 128,
              isMember: true,
              upcomingDuels: ['Meilleure danse sur Gbê'],
              recentPosts: ['Nouvelle chorégraphie'],
            ),
          ),
        ],
      );
      await _expectGolden(tester, 'tribu-$themeName.png');

      await _pump(
        tester,
        Scaffold(
          appBar: AppBar(
            title: const Text('Signalement'),
            actions: const [
              ModerationActionsMenu(
                targetType: 'duel',
                targetId: 'duel-1',
              ),
            ],
          ),
          body: const Center(child: Text('Contenu du duel')),
        ),
        palette,
      );
      await tester.tap(find.byTooltip('Plus d’actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Signaler'));
      await tester.pumpAndSettle();
      await _expectGolden(tester, 'signaler-$themeName.png');

      await _pump(
        tester,
        const BlockedAccountsPage(),
        palette,
        [
          blockedAccountsProvider.overrideWith(
            (ref) async => const [
              BlockedAccount(userId: 'blocked-1', name: 'Votant_Essai'),
            ],
          ),
        ],
      );
      await _expectGolden(tester, 'comptes-bloques-$themeName.png');
    });
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget home,
  ArenePalette palette, [
  List<Override> overrides = const [],
]) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: overrides,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: areneTheme(palette),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _expectGolden(WidgetTester tester, String fileName) async {
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$fileName'),
  );
}

UserProfile _myProfile() => const UserProfile(
  id: 'member-1',
  name: 'Afi',
  initial: 'A',
  title: EarnedTitle(name: 'Champion', isSeasonChampion: true),
  earnedTitles: [],
  followers: 42,
  following: 12,
  trophies: [],
  badges: [],
  votes: [],
  verified: true,
  campName: 'Les Lions',
  campColorId: 'lagoon',
  isServerData: true,
);

CreatorProfile _creatorProfile() => const CreatorProfile(
  id: 'creator-1',
  name: 'Nova',
  initial: 'N',
  category: 'Danse',
  followers: '12 450',
  publicationCount: 12,
  likes: '',
  presentation: 'Je partage mes danses et mes créations.',
  publications: [],
  verified: true,
  tribeName: 'Tribu Nova',
  tribeMemberCount: 128,
  isTribeMember: false,
  campName: 'Les Étoiles',
  campColorId: 'violet',
  isServerData: true,
);

CreatorCommunity _community({
  String creatorId = 'creator-1',
  String creatorName = 'Nova',
  String name = 'Tribu Nova',
  bool isMember = false,
}) => CreatorCommunity(
  creatorId: creatorId,
  creatorName: creatorName,
  name: name,
  memberCount: 128,
  isMember: isMember,
);

WeeklyCamp _weeklyCamp() => WeeklyCamp(
  weekStart: '2026-11-02',
  nameA: 'Team Afrobeats',
  nameB: 'Team Zinli',
  membersA: 1200,
  membersB: 980,
  selectedSide: 'A',
  startsAt: DateTime.utc(2026, 11, 2),
  endsAt: DateTime.utc(2026, 11, 8),
);
