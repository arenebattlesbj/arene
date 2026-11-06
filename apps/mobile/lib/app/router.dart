import 'package:go_router/go_router.dart';

import '../core/widgets/toujours_nuit.dart';
import '../features/challenges/presentation/challenges_page.dart';
import '../features/challenges/presentation/challenge_flow_pages.dart';
import '../features/duels/presentation/duels_page.dart';
import '../features/duels/presentation/duel_card.dart';
import '../features/duels/presentation/pronostic_card.dart';
import '../features/home/presentation/home_page.dart';
import '../features/live/presentation/live_page.dart';
import '../features/seasons/presentation/seasons_page.dart';
import '../features/auth/presentation/launch_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/password_recovery_screen.dart';
import '../features/auth/presentation/email_verification_screen.dart';
import '../features/auth/presentation/login_challenge_screen.dart';
import '../features/auth/presentation/signup_screen.dart';
import '../features/auth/domain/auth_session.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/profile/domain/profile.dart';
import '../features/profile/presentation/creator_profile_page.dart';
import '../features/profile/presentation/creator_feature_pages.dart';
import '../features/profile/presentation/blocked_accounts_page.dart';
import '../features/posts/posts.dart';
import '../features/shop/shop.dart';
import '../features/publishing/presentation/publishing_page.dart';
import '../features/communities/presentation/community_pages.dart';
import '../features/help/presentation/help_page.dart';
import '../features/notifications/presentation/notifications_page.dart';
import '../features/notifications/presentation/moderation_rejection_page.dart';
import '../features/notifications/presentation/notification_destination.dart';
import '../features/search/presentation/search_page.dart';
import '../features/settings/presentation/settings_pages.dart';
import '../features/settings/presentation/security_pages.dart';
import '../features/settings/presentation/account_preferences_page.dart';
import '../features/verdict/presentation/ceremony_page.dart';
import '../features/verdict/presentation/verdict_hour_page.dart';
import '../features/verdict/presentation/decisive_voice_page.dart';
import 'app_shell.dart';

GoRouter createAreneRouter({String initialLocation = '/lancement'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/lancement',
        builder: (context, state) => const ToujoursNuit(child: LaunchScreen()),
      ),
      GoRoute(
        path: '/connexion',
        builder: (context, state) => const ToujoursNuit(child: LoginScreen()),
      ),
      GoRoute(
        path: '/mot-de-passe-oublie',
        builder: (context, state) =>
            const ToujoursNuit(child: PasswordRecoveryScreen()),
      ),
      GoRoute(
        path: '/inscription',
        builder: (context, state) => ToujoursNuit(
          child: SignupScreen(
            initialDraft: state.extra is SignupDraft
                ? state.extra! as SignupDraft
                : null,
          ),
        ),
      ),
      GoRoute(
        path: '/verification-email',
        builder: (context, state) => ToujoursNuit(
          child: state.extra is SignupDraft
              ? EmailVerificationScreen(
                  signupDraft: state.extra! as SignupDraft,
                )
              : EmailVerificationScreen(
                  email: state.extra is String ? state.extra! as String : null,
                ),
        ),
      ),
      GoRoute(
        path: '/verification-connexion',
        builder: (context, state) => ToujoursNuit(
          child: LoginChallengeScreen(
            challenge: state.extra is PendingLoginChallenge
                ? state.extra! as PendingLoginChallenge
                : null,
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          final shell = AreneShell(navigationShell: navigationShell);
          return state.uri.path == '/verdict'
              ? ToujoursNuit(child: shell)
              : shell;
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/accueil',
                builder: (context, state) => const HomePage(),
              ),
              GoRoute(
                path: '/verdict',
                builder: (context, state) =>
                    const ToujoursNuit(child: VerdictHourPage()),
              ),
              GoRoute(
                path: '/voix-decisive/:duelId',
                builder: (context, state) => ToujoursNuit(
                  child: DecisiveVoicePage(
                    duelId: state.pathParameters['duelId']!,
                  ),
                ),
              ),
              GoRoute(
                path: '/communautes',
                builder: (context, state) => const CommunitiesPage(),
              ),
              GoRoute(
                path: '/notifications',
                builder: (context, state) => const NotificationsPage(),
              ),
              GoRoute(
                path: '/recherche',
                builder: (context, state) => const SearchPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/duels',
                // Les duels s'y affichent en plein écran : toujours sombre (D-042).
                builder: (context, state) =>
                    const ToujoursNuit(child: DuelsPage()),
              ),
              GoRoute(
                path: '/saison',
                builder: (context, state) => const SeasonPage(),
              ),
              GoRoute(
                path: '/classement',
                builder: (context, state) => const RankingPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/defis',
                builder: (context, state) => ChallengesPage(
                  shareToken: state.uri.queryParameters['partage'],
                ),
                routes: [
                  GoRoute(
                    path: 'relever/:challengeId',
                    builder: (context, state) => ChallengeSubmissionPage(
                      challengeId: state.pathParameters['challengeId']!,
                    ),
                  ),
                  GoRoute(
                    path: 'vote/:challengeId',
                    builder: (context, state) => ChallengeVotePage(
                      challengeId: state.pathParameters['challengeId']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profil',
                builder: (context, state) {
                  final initialTab =
                      state.uri.queryParameters['tab'] == 'badges'
                      ? ProfileTab.badges
                      : ProfileTab.showcase;
                  return ProfilePage(initialTab: initialTab);
                },
              ),
              GoRoute(
                path: '/profil/devenir-createur',
                builder: (context, state) => const CreatorApplicationPage(),
              ),
              GoRoute(
                path: '/defis-createurs',
                builder: (context, state) => const CreatorChallengesPage(),
              ),
              GoRoute(
                path: '/creator-challenges/:creatorId',
                builder: (context, state) => CreatorChallengeCreatePage(
                  creatorId: state.pathParameters['creatorId']!,
                  creatorName: state.extra is String
                      ? state.extra! as String
                      : 'ce créateur',
                ),
              ),
              GoRoute(
                path: '/tribu/:creatorId',
                builder: (context, state) => CreatorTribeScreen(
                  creatorId: state.pathParameters['creatorId']!,
                ),
              ),
              GoRoute(
                path: '/comptes-bloques',
                builder: (context, state) => const BlockedAccountsPage(),
              ),
              GoRoute(
                path: '/portefeuille',
                builder: (context, state) => const WalletPage(),
              ),
              GoRoute(
                path: '/boutique',
                builder: (context, state) => const ShopPage(),
              ),
              GoRoute(
                path: '/revenus-createur',
                builder: (context, state) => const CreatorEarningsPage(),
              ),
              GoRoute(
                path: '/abonnes',
                builder: (context, state) => const FollowersPage(),
              ),
              GoRoute(
                path: '/parametres',
                builder: (context, state) => const SettingsPage(),
              ),
              GoRoute(
                path: '/securite',
                builder: (context, state) => AccountSecurityPage(
                  hasPassword: state.extra is bool
                      ? state.extra! as bool
                      : true,
                ),
              ),
              GoRoute(
                path: '/confidentialite',
                builder: (context, state) => const AccountPreferencesPage(),
              ),
              GoRoute(
                path: '/economie-donnees',
                builder: (context, state) =>
                    const AccountPreferencesPage(dataSaverOnly: true),
              ),
              GoRoute(
                path: '/aide',
                builder: (context, state) => const HelpPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/publier',
        builder: (context, state) => const PublishingPage(),
      ),
      GoRoute(
        path: '/stories/:id',
        builder: (context, state) => ToujoursNuit(
          child: StoryViewerPage(storyId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/publication/:id',
        builder: (context, state) => PostDetailPage(
          postId: state.pathParameters['id']!,
          initialPost: state.extra is Post ? state.extra! as Post : null,
        ),
      ),
      GoRoute(
        path: '/publication-refusee/:id',
        builder: (context, state) => ModerationRejectionPage(
          reason: state.extra is ModerationRejectionNotice
              ? (state.extra! as ModerationRejectionNotice).reason
              : null,
        ),
      ),
      GoRoute(
        path: '/mes-enregistrements',
        builder: (context, state) => const SavedPostsPage(),
      ),
      GoRoute(
        path: '/direct/:id',
        builder: (context, state) => ToujoursNuit(
          child: LivePage(battleId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/duel/:id',
        builder: (context, state) =>
            ToujoursNuit(child: DuelPage(duelId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: '/pronostic/:id',
        builder: (context, state) => ToujoursNuit(
          child: PronosticPage(duelId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/generique/:saison',
        builder: (context, state) =>
            SeasonCreditsPage(seasonId: state.pathParameters['saison']!),
      ),
      GoRoute(
        path: '/jury-du-peuple/:battleId',
        builder: (context, state) =>
            PeopleJuryPage(battleId: state.pathParameters['battleId']!),
      ),
      GoRoute(
        path: '/createur/:id',
        builder: (context, state) =>
            CreatorProfilePage(creatorId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/verification-createur',
        builder: (context, state) => CreatorVerificationPage(
          initialStatus: state.extra is CreatorVerificationStatus
              ? state.extra! as CreatorVerificationStatus
              : CreatorVerificationStatus.notRequested,
          refusalReason: state.uri.queryParameters['reason'],
        ),
      ),
      GoRoute(
        path: '/ceremonie/:duelId',
        builder: (context, state) => ToujoursNuit(
          child: CeremonyPage(duelId: state.pathParameters['duelId']!),
        ),
      ),
    ],
  );
}
