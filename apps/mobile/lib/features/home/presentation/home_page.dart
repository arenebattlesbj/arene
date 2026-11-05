import '../../../core/design/arene_palette.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/tokens.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/state/home_refresh.dart';
import '../../../core/widgets/arene_logo.dart';
import '../../../core/widgets/arene_crown_refresh.dart';
import '../../../core/widgets/glow_image.dart';
import '../../duels/data/feed_repository.dart';
import '../../duels/duels.dart';
import '../../duels/presentation/feed_controller.dart';
import '../../posts/posts.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final _scrollController = ScrollController();
  final _videoPlaybackGroup = _FeedVideoPlaybackGroup();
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
    await ref.read(feedControllerProvider).refresh();
    ref.read(storiesRefreshRequestProvider.notifier).state++;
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
    _scrollController.dispose();
    _videoPlaybackGroup.dispose();
    super.dispose();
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
                      itemCount: 2 + visibleItems.length,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Column(
                            children: [
                              _HomeHeader(),
                              const SizedBox(height: AreneTokens.space8),
                              const _VerdictBanner(),
                              if (state.newItemsCount > 0) ...[
                                const SizedBox(height: AreneTokens.space8),
                                Semantics(
                                  button: true,
                                  label: '${state.newItemsCount} nouveautés',
                                  child: GestureDetector(
                                    key: const ValueKey('home-new-items-pill'),
                                    onTap: _scrollToTopAndRefresh,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AreneTokens.space12,
                                        vertical: AreneTokens.space8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AreneColors.action,
                                        borderRadius: BorderRadius.circular(18),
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
                              const _HomeTabs(),
                              const SizedBox(height: AreneTokens.space8),
                              const StoriesStrip(),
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
                          return Padding(
                            padding: const EdgeInsets.only(
                              top: AreneTokens.space12,
                            ),
                            child: _HomeFeedCard(
                              key: ValueKey(
                                'feed-entry-${visibleItems[feedIndex].id}',
                              ),
                              entry: visibleItems[feedIndex],
                              videoPlaybackGroup: _videoPlaybackGroup,
                              onExpiredMedia: _refreshExpiredMedia,
                            ),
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
                            ? _EmptyFeed(
                                onPublish: () => context.push('/publier'),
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

class _HomeHeader extends StatelessWidget {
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
          tooltip: 'Notifications',
          onPressed: () => context.push('/notifications'),
          icon: const Icon(Icons.notifications_none),
        ),
      ],
    );
  }
}

class _HomeTabs extends StatelessWidget {
  const _HomeTabs();

  @override
  Widget build(BuildContext context) {
    const labels = ['Pour toi', 'Tendances', 'Suivis'];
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
                onTap: index == 0
                    ? null
                    : () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Bientôt disponible')),
                      ),
                child: AnimatedContainer(
                  duration: AreneTokens.motionFast,
                  padding: const EdgeInsets.symmetric(
                    vertical: AreneTokens.space8,
                  ),
                  decoration: BoxDecoration(
                    color: index == 0
                        ? context.palette.activeTabBackground
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                  ),
                  child: Text(
                    labels[index],
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: index == 0
                          ? context.palette.activeTabForeground
                          : context.palette.secondaryText,
                      fontWeight: index == 0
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
  const _VerdictBanner();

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
                  'Résultats officiels à 21 h',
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
