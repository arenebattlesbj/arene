import '../../../core/design/arene_palette.dart';
import '../../../core/format/nombres.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:arene_api_client/arene_api_client.dart'
    show PublicLiveBattleResponse, PublicLiveCampResponse, PublicUpcomingBattleResponse;

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/camp_palette.dart';
import '../../../core/design/tokens.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/state/home_refresh.dart';
import '../../../core/widgets/arene_logo.dart';
import '../../../core/widgets/arene_crown_refresh.dart';
import '../../../core/widgets/arene_card.dart';
import '../../../core/widgets/glow_image.dart';
import '../../duels/data/feed_repository.dart';
import '../../duels/duels.dart';
import '../../duels/presentation/feed_controller.dart';
import '../../posts/posts.dart';
import '../../notifications/notifications_provider.dart';
import '../../live/presentation/live_providers.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scrollController = ScrollController();
  final _videoPlaybackGroup = _FeedVideoPlaybackGroup();
  final Map<String, GlobalKey> _viewKeys = {};
  final Map<String, Timer> _viewTimers = {};
  final Set<String> _pendingViews = {};
  Timer? _viewFlushTimer;
  var _didRefreshAfterImageError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(feedControllerProvider).initialize();
    });
  }

  Future<void> _scrollToTopAndRefresh() async {
    if (_scrollController.hasClients) {
      await _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
    await _refreshHome();
  }

  Future<void> _refreshHome({bool afterExpiredMedia = false}) async {
    if (!afterExpiredMedia) _didRefreshAfterImageError = false;
    ref.invalidate(liveAnnouncementsProvider);
    await ref.read(feedControllerProvider).refresh();
    ref.read(storiesRefreshRequestProvider.notifier).state++;
  }

  Future<void> _remindForBattle(String battleId) async {
    try {
      await ref.read(liveRepositoryProvider).remindMe(battleId);
      ref.invalidate(liveAnnouncementsProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rappel activé pour ce direct.')),
      );
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’activer le rappel. Réessaie.'),
        ),
      );
    }
  }

  void _refreshExpiredMedia() {
    if (_didRefreshAfterImageError) return;
    _didRefreshAfterImageError = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_refreshHome(afterExpiredMedia: true));
    });
  }

  @override
  void dispose() {
    _viewFlushTimer?.cancel();
    for (final timer in _viewTimers.values) {
      timer.cancel();
    }
    _scrollController.dispose();
    _videoPlaybackGroup.dispose();
    super.dispose();
  }

  GlobalKey _viewKey(String id) =>
      _viewKeys.putIfAbsent(id, () => GlobalKey(debugLabel: 'feed-$id'));

  void _scheduleVisiblePostCheck(List<FeedEntry> items) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _checkVisiblePosts(items);
    });
  }

  void _checkVisiblePosts(List<FeedEntry> items) {
    final visibleIds = <String>{};
    final screenHeight = MediaQuery.sizeOf(context).height;
    for (final item in items) {
      if (item.type != FeedItemType.publication) continue;
      final renderObject = _viewKeys[item.id]?.currentContext
          ?.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.hasSize) continue;
      final top = renderObject.localToGlobal(Offset.zero).dy;
      final bottom = top + renderObject.size.height;
      if (bottom > 0 && top < screenHeight) visibleIds.add(item.id);
    }
    for (final id in visibleIds) {
      if (_viewTimers.containsKey(id) || _pendingViews.contains(id)) continue;
      _viewTimers[id] = Timer(const Duration(seconds: 1), () {
        _viewTimers.remove(id);
        if (!mounted) return;
        _pendingViews.add(id);
        if (_pendingViews.length >= 5) {
          unawaited(_flushViewedPosts());
        } else {
          _viewFlushTimer ??= Timer(
            const Duration(seconds: 3),
            () => unawaited(_flushViewedPosts()),
          );
        }
      });
    }
    for (final id in _viewTimers.keys.toList()) {
      if (visibleIds.contains(id)) continue;
      _viewTimers.remove(id)?.cancel();
    }
  }

  Future<void> _flushViewedPosts() async {
    _viewFlushTimer?.cancel();
    _viewFlushTimer = null;
    if (_pendingViews.isEmpty) return;
    final ids = _pendingViews.take(50).toList(growable: false);
    _pendingViews.removeAll(ids);
    await ref.read(feedControllerProvider).recordViewed(ids);
    if (_pendingViews.isNotEmpty) unawaited(_flushViewedPosts());
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(feedControllerProvider);
    final state = controller.state;
    ref.listen<int>(homeRefreshRequestProvider, (previous, next) {
      if (previous != null && previous != next) {
        unawaited(_scrollToTopAndRefresh());
      }
    });
    final visibleItems = state.items
        .where(_hasDisplayableFeedContent)
        .toList(growable: false);
    _scheduleVisiblePostCheck(visibleItems);
    final unreadNotifications =
        ref.watch(notificationUnreadCountProvider).asData?.value ?? 0;
    final liveAnnouncements = ref.watch(liveAnnouncementsProvider);
    return Scaffold(
      backgroundColor: context.palette.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  RefreshIndicator(
                    color: Colors.transparent,
                    backgroundColor: Colors.transparent,
                    onRefresh: _refreshHome,
                    child: NotificationListener<ScrollNotification>(
                      onNotification: (_) {
                        _scheduleVisiblePostCheck(visibleItems);
                        return false;
                      },
                      child: ListView.builder(
                        key: const ValueKey('home-feed'),
                        controller: _scrollController,
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          AreneTokens.space12,
                          AreneTokens.space8,
                          AreneTokens.space12,
                          AreneTokens.space24,
                        ),
                        itemCount:
                            2 +
                            visibleItems.length +
                            (state.mode == FeedMode.forYou &&
                                    state.suggestedCreators.isNotEmpty
                                ? 1
                                : 0),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Column(
                              children: [
                                _HomeHeader(unreadCount: unreadNotifications),
                                liveAnnouncements.when(
                                  data: (announcements) =>
                                      announcements.live.isNotEmpty
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                            top: AreneTokens.space8,
                                          ),
                                          child: _DirectAnnouncementBanner(
                                            live: announcements.live.first,
                                            onJoin: () => context.push(
                                              '/direct/${announcements.live.first.id}',
                                            ),
                                          ),
                                        )
                                      : announcements.upcoming.isNotEmpty
                                      ? Padding(
                                          padding: const EdgeInsets.only(
                                            top: AreneTokens.space8,
                                          ),
                                          child: _DirectAnnouncementBanner(
                                            upcoming: announcements.upcoming.first,
                                            onReminder: () => _remindForBattle(
                                              announcements.upcoming.first.id,
                                            ),
                                          ),
                                        )
                                      : const SizedBox.shrink(),
                                  loading: () => const SizedBox.shrink(),
                                  error: (error, stackTrace) => Padding(
                                    padding: const EdgeInsets.only(
                                      top: AreneTokens.space8,
                                    ),
                                    child: TextButton(
                                      onPressed: () => ref.invalidate(
                                        liveAnnouncementsProvider,
                                      ),
                                      child: const Text(
                                        'Annonce de direct indisponible · Réessayer',
                                      ),
                                    ),
                                  ),
                                ),
                                if (state.mode != FeedMode.trends) ...[
                                  const SizedBox(height: AreneTokens.space8),
                                  _VerdictBanner(
                                    available: state.verdictsAvailable,
                                  ),
                                ],
                                if (state.mode == FeedMode.forYou &&
                                    state.remainingDuelsToVote > 0) ...[
                                  const SizedBox(height: AreneTokens.space8),
                                  _VoteReminder(
                                    count: state.remainingDuelsToVote,
                                  ),
                                ],
                                if (state.newItemsCount > 0) ...[
                                  const SizedBox(height: AreneTokens.space8),
                                  Semantics(
                                    button: true,
                                    label: '${state.newItemsCount} nouveautés',
                                    child: GestureDetector(
                                      key: const ValueKey(
                                        'home-new-items-pill',
                                      ),
                                      onTap: _scrollToTopAndRefresh,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: AreneTokens.space12,
                                          vertical: AreneTokens.space8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AreneColors.action,
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                        child: Text(
                                          '↑ ${state.newItemsCount > 9 ? '9+' : state.newItemsCount} nouveautés',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                color: context
                                                    .palette
                                                    .campForeground,
                                                fontWeight: FontWeight.w800,
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: AreneTokens.space12),
                                _HomeTabs(
                                  selected: state.mode,
                                  onSelected: (mode) =>
                                      unawaited(controller.refresh(mode: mode)),
                                ),
                                if (state.mode != FeedMode.trends) ...[
                                  const SizedBox(height: AreneTokens.space8),
                                  StoriesStrip(
                                    followingOnly:
                                        state.mode == FeedMode.following,
                                  ),
                                ],
                                if (state.mode == FeedMode.trends) ...[
                                  const SizedBox(height: AreneTokens.space16),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                'Ça buzz',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .titleLarge,
                                              ),
                                            ),
                                            const SizedBox(
                                              width: AreneTokens.space4,
                                            ),
                                            Icon(
                                              Icons.local_fire_department,
                                              color: AreneColors.action,
                                              size: 22,
                                            ),
                                          ],
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () =>
                                            context.push('/recherche'),
                                        child: const Text('Voir tout ›'),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            );
                          }
                          final feedIndex = index - 1;
                          if (feedIndex < visibleItems.length) {
                            if (visibleItems.length - feedIndex <= 3 &&
                                state.hasMore &&
                                !state.isLoading &&
                                state.error == null) {
                              WidgetsBinding.instance.addPostFrameCallback((_) {
                                if (mounted) {
                                  unawaited(
                                    ref.read(feedControllerProvider).loadNext(),
                                  );
                                }
                              });
                            }
                            final entry = visibleItems[feedIndex];
                            return KeyedSubtree(
                              key: _viewKey(entry.id),
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  top: AreneTokens.space12,
                                ),
                                child: Column(
                                  children: [
                                    _HomeFeedCard(
                                      key: ValueKey('feed-entry-${entry.id}'),
                                      entry: entry,
                                      videoPlaybackGroup: _videoPlaybackGroup,
                                      onExpiredMedia: _refreshExpiredMedia,
                                    ),
                                    if (state.mode == FeedMode.trends &&
                                        feedIndex == 0) ...[
                                      const SizedBox(
                                        height: AreneTokens.space16,
                                      ),
                                      _TrendingHighlights(
                                        creators: state.trendingCreators,
                                        hashtags: state.trendingHashtags,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          }
                          if (state.mode == FeedMode.forYou &&
                              state.suggestedCreators.isNotEmpty &&
                              feedIndex == visibleItems.length) {
                            return _SuggestedCreatorsStrip(
                              creators: state.suggestedCreators,
                            );
                          }
                          if (state.error != null) {
                            return _FeedRetryCard(
                              message: visibleItems.isEmpty
                                  ? 'Impossible de charger le fil.'
                                  : 'Impossible de charger la suite.',
                              onRetry: state.items.isEmpty
                                  ? controller.initialize
                                  : controller.loadNext,
                            );
                          }
                          if (visibleItems.isEmpty &&
                              state.hasMore &&
                              !state.isLoading) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) {
                                unawaited(
                                  ref.read(feedControllerProvider).loadNext(),
                                );
                              }
                            });
                          }
                          return state.isLoading
                              ? const Padding(
                                  padding: EdgeInsets.all(AreneTokens.space16),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              : visibleItems.isEmpty
                              ? state.mode == FeedMode.trends
                                    ? Column(
                                        children: [
                                          _TrendingHighlights(
                                            creators: state.trendingCreators,
                                            hashtags: state.trendingHashtags,
                                          ),
                                          const SizedBox(
                                            height: AreneTokens.space12,
                                          ),
                                          const Text(
                                            'Aucun contenu tendance pour l’instant.',
                                          ),
                                        ],
                                      )
                                    : state.mode == FeedMode.following
                                    ? _EmptyFollowingFeed(
                                        creators: state.suggestedCreators,
                                        onDiscover: () =>
                                            context.push('/recherche'),
                                      )
                                    : _EmptyFeed(
                                        onPublish: () =>
                                            context.push('/publier'),
                                      )
                              : const Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: AreneTokens.space24,
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Tu as tout vu. Reviens plus tard !',
                                    ),
                                  ),
                                );
                        },
                      ),
                    ),
                  ),
                  if (state.isRefreshing)
                    Positioned(
                      top: AreneTokens.space8,
                      left: 0,
                      right: 0,
                      child: Center(
                        child: const AreneCrownRefresh(compact: false),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeFeedCard extends ConsumerWidget {
  const _HomeFeedCard({
    super.key,
    required this.entry,
    required this.videoPlaybackGroup,
    required this.onExpiredMedia,
  });

  final FeedEntry entry;
  final _FeedVideoPlaybackGroup videoPlaybackGroup;
  final VoidCallback onExpiredMedia;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (entry.type) {
    FeedItemType.duel => _duelCard(sponsored: false),
    FeedItemType.sponsorise => _duelCard(sponsored: true),
    FeedItemType.publication => _publicationCard(context, ref),
    FeedItemType.pronostic => _pronosticCard(),
    FeedItemType.defiFlash => _SimpleFeedCard(
      icon: Icons.bolt,
      title: 'Défi flash',
      description: entry.title ?? 'Relève le défi du moment.',
      action: 'Participer',
    ),
    FeedItemType.choisisTonCamp => _SimpleFeedCard(
      icon: Icons.groups_outlined,
      title: 'Choisis ton camp',
      description: entry.title ?? 'Ta participation compte pour ton camp.',
      action: 'Choisir',
    ),
    FeedItemType.createursADecouvrir => _CreatorCarousel(
      creators: entry.creatorNames,
    ),
    FeedItemType.ceremony || FeedItemType.live => const SizedBox.shrink(),
  };

  Widget _publicationCard(BuildContext context, WidgetRef ref) {
    final serverContent = entry.serverContent;
    if (serverContent == null) {
      return const SizedBox.shrink();
    }
    final media = serverContent['media'];
    if (media is! List<Object?>) {
      return _FeedRetryCard(
        message: 'Cette publication ne peut pas être affichée.',
        onRetry: ref.read(feedControllerProvider).refresh,
      );
    }
    try {
      final repository = ref.read(postRepositoryProvider);
      // Le dépôt remplace sa copie quand le fil a été rechargé (photo de profil
      // à jour) et la garde entre deux affichages (« j'aime » en cours).
      final post = repository.cacheFeedPost(serverContent);
      return PublicationCard(
        post: post,
        onPostDeleted: () =>
            ref.read(feedControllerProvider).removeItem(entry.id),
        mediaBuilder: media.isEmpty
            ? null
            : (_) => _FeedPublicationGallery(
                entryId: entry.id,
                media: media,
                playbackGroup: videoPlaybackGroup,
                onExpiredMedia: onExpiredMedia,
              ),
      );
    } on PostRepositoryException catch (error) {
      return _FeedRetryCard(
        message: areneErrorMessage(error.message),
        onRetry: ref.read(feedControllerProvider).refresh,
      );
    }
  }

  Widget _duelCard({required bool sponsored}) {
    final duel = entry.duel;
    if (duel == null) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sponsored) _SponsorLabel(brandName: entry.sponsorBrandName),
        DuelCard(duel: duel, compact: true),
      ],
    );
  }

  Widget _pronosticCard() {
    final duel = entry.duel;
    if (duel == null) {
      return const SizedBox.shrink();
    }
    return PronosticCard(duel: duel);
  }
}

class _FeedPublicationGallery extends StatefulWidget {
  const _FeedPublicationGallery({
    required this.entryId,
    required this.media,
    required this.playbackGroup,
    required this.onExpiredMedia,
  });

  final String entryId;
  final List<Object?> media;
  final _FeedVideoPlaybackGroup playbackGroup;
  final VoidCallback onExpiredMedia;

  @override
  State<_FeedPublicationGallery> createState() =>
      _FeedPublicationGalleryState();
}

class _FeedPublicationGalleryState extends State<_FeedPublicationGallery> {
  var _index = 0;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // Le format réel de la première photo, borné comme Instagram (4:5 à 1,91:1).
      AspectRatio(
        aspectRatio: _feedMediaRatio(widget.media),
        child: PageView.builder(
          itemCount: widget.media.length,
          onPageChanged: (index) => setState(() => _index = index),
          // Toucher une photo ouvre la publication, où elle s'affiche en grand.
          itemBuilder: (context, index) => GestureDetector(
            onTap: () => context.push('/publication/${widget.entryId}'),
            child: _FeedPostMedia(
              key: ValueKey(
                'feed-post-media-${widget.entryId}-${_postMediaId(widget.media[index])}',
              ),
              media: widget.media[index],
              playbackGroup: widget.playbackGroup,
              onExpiredMedia: widget.onExpiredMedia,
            ),
          ),
        ),
      ),
      if (widget.media.length > 1)
        Positioned(
          top: AreneTokens.space8,
          right: AreneTokens.space8,
          child: _MediaCounter(label: '${_index + 1}/${widget.media.length}'),
        ),
    ],
  );
}

class _SponsorLabel extends StatelessWidget {
  const _SponsorLabel({required this.brandName});

  final String? brandName;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: AreneTokens.space6),
    padding: const EdgeInsets.symmetric(
      horizontal: AreneTokens.space8,
      vertical: AreneTokens.space6,
    ),
    decoration: BoxDecoration(
      color: context.palette.card,
      borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
    ),
    child: Row(
      children: [
        Icon(
          Icons.campaign_outlined,
          size: AreneTokens.iconSize,
          color: context.palette.secondaryText,
        ),
        const SizedBox(width: AreneTokens.space6),
        Expanded(
          child: Text(
            brandName == null
                ? 'Défi présenté par un partenaire'
                : 'Défi présenté par $brandName',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
        Text(
          'Sponsorisé',
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: context.palette.secondaryText),
        ),
      ],
    ),
  );
}

class _SimpleFeedCard extends StatelessWidget {
  const _SimpleFeedCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.action,
  });

  final IconData icon;
  final String title;
  final String description;
  final String action;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AreneTokens.space12),
    decoration: BoxDecoration(
      color: context.palette.card,
      borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
    ),
    child: Row(
      children: [
        Icon(icon, color: AreneColors.action, size: AreneTokens.iconSize),
        const SizedBox(width: AreneTokens.space8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              Text(
                description,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: context.palette.secondaryText),
              ),
            ],
          ),
        ),
        Text(
          action,
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: context.palette.actionText),
        ),
      ],
    ),
  );
}

class _CreatorCarousel extends StatelessWidget {
  const _CreatorCarousel({required this.creators});

  final List<String> creators;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AreneTokens.space12),
    decoration: BoxDecoration(
      color: context.palette.card,
      borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Créateurs à découvrir',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AreneTokens.space8),
        SizedBox(
          height: 112,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: creators.length,
            separatorBuilder: (_, _) =>
                const SizedBox(width: AreneTokens.space8),
            itemBuilder: (context, index) {
              final creator = creators[index];
              return SizedBox(
                width: 76,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: AreneTokens.space32,
                      backgroundColor: index.isEven
                          ? AreneColors.campA
                          : AreneColors.campB,
                      child: Text(creator.characters.first),
                    ),
                    const SizedBox(height: AreneTokens.space4),
                    Text(
                      creator,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    Text(
                      index < 3 ? 'À suivre' : 'Nouveau',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: context.palette.secondaryText),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

class _FeedRetryCard extends StatelessWidget {
  const _FeedRetryCard({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: AreneTokens.space12),
    padding: const EdgeInsets.all(AreneTokens.space12),
    decoration: BoxDecoration(
      color: context.palette.card,
      borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
    ),
    child: Column(
      children: [
        Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: AreneColors.error),
        ),
        TextButton(onPressed: onRetry, child: const Text('Réessayer')),
      ],
    ),
  );
}

class _EmptyFeed extends StatelessWidget {
  const _EmptyFeed({required this.onPublish});

  final VoidCallback onPublish;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AreneTokens.space24),
    child: Column(
      children: [
        Text(
          'Rien à voir pour l’instant. Suis des créateurs ou publie ta première photo.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: AreneTokens.space12),
        FilledButton(
          onPressed: onPublish,
          style: FilledButton.styleFrom(
            backgroundColor: context.palette.followButtonBackground,
            foregroundColor: context.palette.followButtonForeground,
          ),
          child: const Text('Publier'),
        ),
      ],
    ),
  );
}

class _EmptyFollowingFeed extends StatelessWidget {
  const _EmptyFollowingFeed({required this.creators, required this.onDiscover});

  final List<FeedCreator> creators;
  final VoidCallback onDiscover;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(AreneTokens.space24),
    child: Column(
      children: [
        Text(
          'Suis des créateurs pour voir leurs publications ici.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        if (creators.isNotEmpty) ...[
          const SizedBox(height: AreneTokens.space12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Créateurs à découvrir',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(height: AreneTokens.space8),
          for (final creator in creators.take(5))
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundImage: creator.avatarUrl == null
                    ? null
                    : NetworkImage(creator.avatarUrl!),
                child: creator.avatarUrl == null
                    ? Text(creator.name[0].toUpperCase())
                    : null,
              ),
              title: Text(creator.name),
              subtitle: Text('${formatCompact(creator.followers)} abonnés'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () =>
                  context.push('/createur/${Uri.encodeComponent(creator.id)}'),
            ),
        ],
        const SizedBox(height: AreneTokens.space12),
        FilledButton(
          onPressed: onDiscover,
          style: FilledButton.styleFrom(
            backgroundColor: context.palette.followButtonBackground,
            foregroundColor: context.palette.followButtonForeground,
          ),
          child: const Text('Découvrir des créateurs'),
        ),
      ],
    ),
  );
}

class _SuggestedCreatorsStrip extends StatelessWidget {
  const _SuggestedCreatorsStrip({required this.creators});

  final List<FeedCreator> creators;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AreneTokens.space16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Créateurs à découvrir',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        for (final creator in creators.take(3))
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              backgroundImage: creator.avatarUrl == null
                  ? null
                  : NetworkImage(creator.avatarUrl!),
              child: creator.avatarUrl == null
                  ? Text(creator.name[0].toUpperCase())
                  : null,
            ),
            title: Text(creator.name),
            subtitle: Text('${formatCompact(creator.followers)} abonnés'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                context.push('/createur/${Uri.encodeComponent(creator.id)}'),
          ),
      ],
    ),
  );
}

class _TrendingHighlights extends StatelessWidget {
  const _TrendingHighlights({required this.creators, required this.hashtags});

  final List<FeedCreator> creators;
  final List<FeedHashtag> hashtags;

  @override
  Widget build(BuildContext context) {
    if (creators.isEmpty && hashtags.isEmpty) {
      return Text(
        'Les tendances se préparent. Reviens bientôt.',
        style: Theme.of(context).textTheme.bodySmall,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hashtags.isNotEmpty) ...[
          Text(
            'Hashtags du moment',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AreneTokens.space4),
          Wrap(
            spacing: AreneTokens.space8,
            runSpacing: AreneTokens.space4,
            children: [
              for (final hashtag in hashtags)
                Chip(
                  label: Text(
                    '#${hashtag.tag} · ${formatCompact(hashtag.uses)}',
                  ),
                ),
            ],
          ),
        ],
        if (creators.isNotEmpty) ...[
          const SizedBox(height: AreneTokens.space12),
          Text(
            'Créateurs populaires',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: AreneTokens.space8),
          SizedBox(
            height: 180,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: creators.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: AreneTokens.space12),
              itemBuilder: (context, index) {
                final creator = creators[index];
                return SizedBox(
                  width: 142,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
                    onTap: () => context.push(
                      '/createur/${Uri.encodeComponent(creator.id)}',
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: context.palette.cardRelief,
                        borderRadius: BorderRadius.circular(
                          AreneTokens.radiusCard,
                        ),
                        image: creator.avatarUrl == null
                            ? null
                            : DecorationImage(
                                image: NetworkImage(creator.avatarUrl!),
                                fit: BoxFit.cover,
                              ),
                      ),
                      foregroundDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          AreneTokens.radiusCard,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            context.palette.background.withValues(alpha: .94),
                          ],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AreneTokens.space8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (creator.campName != null)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AreneTokens.space8,
                                    vertical: AreneTokens.space4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: CampPalette.colorFor(
                                      creator.campColorId,
                                      fallback: context.palette.cardRelief,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      AreneTokens.radiusPill,
                                    ),
                                  ),
                                  child: Text(
                                    creator.campName!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: context.palette.campForeground,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              ),
                            if (creator.avatarUrl == null) const Spacer(),
                            if (creator.avatarUrl == null)
                              Center(
                                child: Text(
                                  creator.name[0].toUpperCase(),
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall,
                                ),
                              ),
                            Text(
                              creator.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            Text(
                              '${formatCompact(creator.followers)} abonnés',
                              maxLines: 1,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _MediaCounter extends StatelessWidget {
  const _MediaCounter({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AreneColors.abyss.withValues(alpha: .8),
      borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AreneTokens.space8,
        vertical: AreneTokens.space4,
      ),
      child: Text(label),
    ),
  );
}

class _FeedPostMedia extends StatefulWidget {
  const _FeedPostMedia({
    super.key,
    required this.media,
    required this.playbackGroup,
    required this.onExpiredMedia,
  });

  final Object? media;
  final _FeedVideoPlaybackGroup playbackGroup;
  final VoidCallback onExpiredMedia;

  @override
  State<_FeedPostMedia> createState() => _FeedPostMediaState();
}

class _FeedPostMediaState extends State<_FeedPostMedia> {
  @override
  Widget build(BuildContext context) {
    final value = widget.media;
    if (value is! Map) {
      return const _UnavailablePostMedia();
    }
    final mediaType = value['mediaType'];
    final variants = value['variants'];
    if (mediaType is! String || variants is! Map) {
      return const _UnavailablePostMedia();
    }
    if (mediaType == 'video') {
      return _FeedPostVideo(
        playbackGroup: widget.playbackGroup,
        videoUrl: _preferredFeedVideoUrl(variants),
        previewUrl: variants['thumbnail'] is String
            ? variants['thumbnail'] as String
            : variants['preview'] is String
            ? variants['preview'] as String
            : null,
      );
    }
    if (mediaType != 'image') {
      return const _UnavailablePostMedia();
    }
    final imageUrl = variants['image'];
    final uri = imageUrl is String ? Uri.tryParse(imageUrl) : null;
    if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) {
      return const _UnavailablePostMedia();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
      child: Image.network(
        uri.toString(),
        key: ValueKey('feed-post-image-${value['mediaId'] ?? ''}'),
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        // Recadrage vers le haut : on ne coupe pas la tête.
        alignment: const Alignment(0, -0.4),
        errorBuilder: (context, error, stackTrace) {
          widget.onExpiredMedia();
          return const _UnavailablePostMedia();
        },
      ),
    );
  }
}

class _FeedVideoPlaybackGroup {
  final _activeId = ValueNotifier<Object?>(null);
  final _pauseCallbacks = <Object, Future<bool> Function()>{};

  bool isActive(Object id) => _activeId.value == id;

  void register(Object id, Future<bool> Function() pause) {
    _pauseCallbacks[id] = pause;
  }

  void unregister(Object id) {
    _pauseCallbacks.remove(id);
  }

  Future<bool> activate(Object id) async {
    _activeId.value = id;
    final results = await Future.wait([
      for (final entry in _pauseCallbacks.entries)
        if (entry.key != id) entry.value(),
    ]);
    return results.every((paused) => paused);
  }

  void dispose() {
    _activeId.value = null;
    for (final pause in _pauseCallbacks.values) {
      unawaited(pause());
    }
    _pauseCallbacks.clear();
    _activeId.dispose();
  }
}

class _FeedPostVideo extends StatefulWidget {
  const _FeedPostVideo({
    required this.playbackGroup,
    required this.videoUrl,
    required this.previewUrl,
  });

  final _FeedVideoPlaybackGroup playbackGroup;
  final String? videoUrl;
  final String? previewUrl;

  @override
  State<_FeedPostVideo> createState() => _FeedPostVideoState();
}

class _FeedPostVideoState extends State<_FeedPostVideo> {
  final _playbackId = Object();
  VideoPlayerController? _controller;
  bool _isInitializing = false;
  bool _isPlaying = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    widget.playbackGroup.register(_playbackId, _pauseForPlaybackSwitch);
  }

  @override
  void didUpdateWidget(covariant _FeedPostVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.playbackGroup != widget.playbackGroup) {
      oldWidget.playbackGroup.unregister(_playbackId);
      widget.playbackGroup.register(_playbackId, _pauseForPlaybackSwitch);
    }
    if (oldWidget.videoUrl != widget.videoUrl) {
      _releaseController();
      _errorMessage = null;
      _isPlaying = false;
    }
  }

  @override
  void dispose() {
    widget.playbackGroup.unregister(_playbackId);
    _releaseController();
    super.dispose();
  }

  Future<bool> _pauseForPlaybackSwitch() async {
    final controller = _controller;
    if (controller == null || !controller.value.isPlaying) return true;
    try {
      await controller.pause();
      return true;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    } on UnimplementedError {
      return false;
    }
  }

  void _onControllerChanged() {
    final controller = _controller;
    if (!mounted || controller == null) return;
    final playing = controller.value.isPlaying;
    final hasError = controller.value.hasError;
    if (playing == _isPlaying && !hasError) return;
    setState(() {
      _isPlaying = playing;
      if (hasError) _errorMessage = 'Une erreur est survenue. Réessaie.';
    });
  }

  Future<void> _togglePlayback() async {
    final uri = _feedVideoUri(widget.videoUrl);
    if (uri == null) {
      setState(() => _errorMessage = 'Une erreur est survenue. Réessaie.');
      return;
    }

    final current = _controller;
    if (current != null && current.value.isInitialized) {
      try {
        if (current.value.isPlaying) {
          await current.pause();
        } else {
          final paused = await widget.playbackGroup.activate(_playbackId);
          if (!paused) {
            setState(
              () => _errorMessage = 'Une erreur est survenue. Réessaie.',
            );
            return;
          }
          await current.play();
        }
      } on PlatformException {
        _setPlaybackError(current);
      } on MissingPluginException {
        _setPlaybackError(current);
      } on UnimplementedError {
        _setPlaybackError(current);
      }
      return;
    }
    if (_isInitializing) return;

    final paused = await widget.playbackGroup.activate(_playbackId);
    if (!paused) {
      setState(() => _errorMessage = 'Une erreur est survenue. Réessaie.');
      return;
    }
    if (!mounted || !widget.playbackGroup.isActive(_playbackId)) return;

    final controller = VideoPlayerController.networkUrl(uri);
    controller.addListener(_onControllerChanged);
    setState(() {
      _controller = controller;
      _isInitializing = true;
      _errorMessage = null;
    });
    try {
      await controller.initialize();
      await controller.setLooping(true);
      if (!mounted ||
          _controller != controller ||
          !widget.playbackGroup.isActive(_playbackId)) {
        return;
      }
      await controller.play();
    } on PlatformException {
      _setPlaybackError(controller);
    } on MissingPluginException {
      _setPlaybackError(controller);
    } on UnimplementedError {
      _setPlaybackError(controller);
    } finally {
      if (mounted && _controller == controller) {
        setState(() => _isInitializing = false);
      }
    }
  }

  void _setPlaybackError(VideoPlayerController controller) {
    if (!mounted || _controller != controller) return;
    setState(() {
      _errorMessage = 'Une erreur est survenue. Réessaie.';
      _isInitializing = false;
      _isPlaying = false;
    });
  }

  void _releaseController() {
    final controller = _controller;
    if (controller == null) return;
    controller.removeListener(_onControllerChanged);
    _controller = null;
    unawaited(controller.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final uri = _feedVideoUri(widget.videoUrl);
    final previewUri = _feedVideoUri(widget.previewUrl);
    final controller = _controller;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
      child: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          alignment: Alignment.center,
          children: [
            if (controller?.value.isInitialized == true)
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: controller!.value.size.width,
                  height: controller.value.size.height,
                  child: VideoPlayer(controller),
                ),
              )
            else if (previewUri != null)
              Image.network(
                previewUri.toString(),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    ColoredBox(color: context.palette.cardRelief),
              )
            else
              ColoredBox(color: context.palette.cardRelief),
            if (_errorMessage != null || uri == null)
              const _UnavailablePostMedia()
            else if (controller?.value.isInitialized != true)
              Center(
                child: FilledButton.icon(
                  key: const ValueKey('feed-post-video-play'),
                  onPressed: _isInitializing ? null : _togglePlayback,
                  style: FilledButton.styleFrom(
                    backgroundColor: context.palette.cardRelief,
                    foregroundColor: context.palette.text,
                  ),
                  icon: _isInitializing
                      ? const SizedBox(
                          width: AreneTokens.iconSize,
                          height: AreneTokens.iconSize,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.play_arrow),
                  label: Text(
                    _isInitializing ? 'Chargement…' : 'Lire la vidéo',
                  ),
                ),
              )
            else
              Positioned(
                right: AreneTokens.space8,
                bottom: AreneTokens.space8,
                child: IconButton.filled(
                  key: const ValueKey('feed-post-video-toggle'),
                  tooltip: _isPlaying
                      ? 'Mettre en pause'
                      : 'Reprendre la vidéo',
                  onPressed: _togglePlayback,
                  style: IconButton.styleFrom(
                    backgroundColor: context.palette.cardRelief,
                    foregroundColor: context.palette.text,
                  ),
                  icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _UnavailablePostMedia extends StatelessWidget {
  const _UnavailablePostMedia();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AreneTokens.space16),
    decoration: BoxDecoration(
      color: context.palette.cardRelief,
      borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
    ),
    child: Text(
      'Une erreur est survenue. Réessaie.',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: context.palette.secondaryText),
    ),
  );
}

String? _preferredFeedVideoUrl(Map<dynamic, dynamic> variants) {
  final signedVariants = <MapEntry<int, String>>[];
  for (final entry in variants.entries) {
    final key = entry.key;
    final value = entry.value;
    if (key is! String || value is! String) continue;
    final match = RegExp(r'^(\d+)p$').firstMatch(key);
    final resolution = match == null ? null : int.tryParse(match.group(1)!);
    if (resolution == null) continue;
    signedVariants.add(MapEntry(resolution, value));
  }
  signedVariants.sort((left, right) => left.key.compareTo(right.key));
  return signedVariants.isEmpty ? null : signedVariants.first.value;
}

Uri? _feedVideoUri(String? url) {
  if (url == null) return null;
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) return null;
  return uri;
}

String _postMediaId(Object? media) {
  if (media is Map && media['mediaId'] is String) {
    return media['mediaId'] as String;
  }
  return 'unavailable';
}

class _DirectAnnouncementBanner extends StatelessWidget {
  const _DirectAnnouncementBanner({
    this.live,
    this.upcoming,
    this.onJoin,
    this.onReminder,
  }) : assert(live != null || upcoming != null);

  final PublicLiveBattleResponse? live;
  final PublicUpcomingBattleResponse? upcoming;
  final VoidCallback? onJoin;
  final VoidCallback? onReminder;

  @override
  Widget build(BuildContext context) {
    final active = live;
    final scheduled = upcoming;
    final title = active != null
        ? 'EN DIRECT'
        : 'À VENIR · ${TimeOfDay.fromDateTime(scheduled!.scheduledAt.toLocal()).format(context)}';
    return AreneCard(
      padding: const EdgeInsets.all(AreneTokens.space12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                active != null ? Icons.radio_button_checked : Icons.schedule,
                size: 18,
                color: AreneColors.action,
              ),
              const SizedBox(width: AreneTokens.space4),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AreneColors.action,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (active != null)
                Text(
                  '${active.viewers.round()} spectateurs',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: context.palette.secondaryText,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AreneTokens.space8),
          Row(
            children: [
              Expanded(child: _DirectCreatorTile(camp: active?.campA ?? scheduled!.campA)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space4),
                child: Text(
                  'VS',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AreneColors.gold,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Expanded(child: _DirectCreatorTile(camp: active?.campB ?? scheduled!.campB)),
            ],
          ),
          const SizedBox(height: AreneTokens.space8),
          if (active != null)
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: onJoin,
                child: const Text('Rejoindre'),
              ),
            )
          else
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: scheduled!.reminded ? null : onReminder,
                icon: Icon(
                  scheduled.reminded
                      ? Icons.notifications_active_outlined
                      : Icons.notifications_none,
                ),
                label: Text(
                  scheduled.reminded ? 'Rappel activé' : 'Me le rappeler',
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DirectCreatorTile extends StatelessWidget {
  const _DirectCreatorTile({required this.camp});

  final PublicLiveCampResponse camp;

  @override
  Widget build(BuildContext context) {
    final color = CampPalette.colorFor(
      camp.campColorId.value,
      fallback: AreneColors.action,
    );
    return Row(
      children: [
        ClipOval(
          child: SizedBox(
            width: 40,
            height: 40,
            child: camp.avatarUrl == null
                ? ColoredBox(
                    color: context.palette.cardRelief,
                    child: Center(
                      child: Text(
                        camp.creatorName.characters.firstOrNull ?? '?',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                  )
                : Image.network(
                    camp.avatarUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => ColoredBox(
                      color: context.palette.cardRelief,
                      child: Center(
                        child: Text(
                          camp.creatorName.characters.firstOrNull ?? '?',
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(width: AreneTokens.space6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                camp.creatorName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              Text(
                camp.campName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.unreadCount});

  final int unreadCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: AreneLogo(size: AreneTokens.logoSize)),
        IconButton(
          tooltip: 'Rechercher',
          onPressed: () => context.push('/recherche'),
          icon: const Icon(Icons.search),
        ),
        IconButton(
          tooltip: unreadCount == 0
              ? 'Notifications'
              : '$unreadCount notifications non lues',
          onPressed: () => context.push('/notifications'),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none),
              if (unreadCount > 0)
                Positioned(
                  top: -AreneTokens.space4,
                  right: -AreneTokens.space8,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AreneColors.action,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      unreadCount > 99 ? '99+' : '$unreadCount',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: context.palette.campForeground,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HomeTabs extends StatelessWidget {
  const _HomeTabs({required this.selected, required this.onSelected});

  final FeedMode selected;
  final ValueChanged<FeedMode> onSelected;

  @override
  Widget build(BuildContext context) {
    const labels = ['Pour toi', 'Tendances', 'Suivis'];
    const modes = [FeedMode.forYou, FeedMode.trends, FeedMode.following];
    return Row(
      children: [
        for (var index = 0; index < labels.length; index++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space2,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                onTap: modes[index] == selected
                    ? null
                    : () => onSelected(modes[index]),
                child: AnimatedContainer(
                  duration: AreneTokens.motionFast,
                  padding: const EdgeInsets.symmetric(
                    vertical: AreneTokens.space8,
                  ),
                  decoration: BoxDecoration(
                    color: modes[index] == selected
                        ? context.palette.activeTabBackground
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                  ),
                  child: Text(
                    labels[index],
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: modes[index] == selected
                          ? context.palette.activeTabForeground
                          : context.palette.secondaryText,
                      fontWeight: modes[index] == selected
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _VerdictBanner extends StatelessWidget {
  const _VerdictBanner({required this.available});

  final bool available;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AreneTokens.space12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AreneColors.actionDeep,
            AreneColors.action,
            context.palette.background,
          ],
        ),
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        border: Border.all(color: AreneColors.action.withValues(alpha: .64)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'L’Heure du Verdict',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  available
                      ? 'Les verdicts sont révélés'
                      : 'Résultats officiels à 21 h',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                TextButton(
                  onPressed: () => context.push('/verdict'),
                  style: TextButton.styleFrom(
                    foregroundColor: context.palette.followButtonForeground,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Voir les détails'),
                ),
              ],
            ),
          ),
          const SizedBox(width: AreneTokens.space8),
          GlowImage(
            image: AreneImages.coupes.heureDuVerdict,
            size: 88,
            glowColor: AreneColors.gold,
            intensite: .9,
            semanticLabel: 'Trophée de l’Heure du Verdict',
          ),
        ],
      ),
    );
  }
}

class _VoteReminder extends StatelessWidget {
  const _VoteReminder({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final duelLabel = count == 1 ? 'duel' : 'duels';
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AreneTokens.space12,
        vertical: AreneTokens.space8,
      ),
      decoration: BoxDecoration(
        color: context.palette.cardRelief,
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
      ),
      child: Row(
        children: [
          Icon(Icons.how_to_vote_outlined, color: AreneColors.action),
          const SizedBox(width: AreneTokens.space8),
          Expanded(
            child: Text(
              'Il te reste $count $duelLabel à voter',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}

bool _hasDisplayableFeedContent(FeedEntry entry) => switch (entry.type) {
  FeedItemType.duel ||
  FeedItemType.sponsorise ||
  FeedItemType.pronostic => entry.duel != null,
  FeedItemType.publication => _hasDisplayablePublication(entry.serverContent),
  FeedItemType.defiFlash || FeedItemType.choisisTonCamp => true,
  FeedItemType.createursADecouvrir => entry.creatorNames.isNotEmpty,
  FeedItemType.live || FeedItemType.ceremony => false,
};

bool _hasDisplayablePublication(Map<String, Object?>? content) {
  if (content == null) return false;
  final body = content['body'];
  final media = content['media'];
  final visibility = content['visibility'];
  if ((body != null && body is! String) ||
      media is! List<Object?> ||
      !const {'public', 'followers'}.contains(visibility)) {
    return false;
  }
  return (body is String && body.trim().isNotEmpty) || media.isNotEmpty;
}

/// Format du cadre des médias du fil : celui de la première photo ou vidéo,
/// borné entre 4:5 (portrait) et 1,91:1 (paysage). Carré si inconnu.
double _feedMediaRatio(List<Object?> media) {
  final first = media.isEmpty ? null : media.first;
  if (first is Map) {
    final width = first['width'];
    final height = first['height'];
    if (width is num && height is num && width > 0 && height > 0) {
      return (width / height).clamp(0.8, 1.91).toDouble();
    }
  }
  return 1;
}
