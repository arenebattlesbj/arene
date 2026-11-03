import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_images.dart';
import '../../../core/design/tokens.dart';
import '../../../core/widgets/arene_logo.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(feedControllerProvider).initialize();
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
    return Scaffold(
      backgroundColor: AreneColors.night,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                color: AreneColors.action,
                backgroundColor: AreneColors.surface,
                onRefresh: controller.refresh,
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
                      (1 +
                              state.items.length +
                              (state.error != null || state.hasMore ? 1 : 0))
                          .toInt(),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                        children: [
                          _HomeHeader(),
                          const SizedBox(height: AreneTokens.space8),
                          const _VerdictBanner(),
                          const SizedBox(height: AreneTokens.space12),
                          const _HomeTabs(),
                          const Padding(
                            padding: EdgeInsets.only(top: AreneTokens.space4),
                            child: Text(
                              'Tendances et Suivis ne sont pas encore disponibles.',
                            ),
                          ),
                          const SizedBox(height: AreneTokens.space8),
                          const StoriesStrip(),
                          // Le bandeau du grand direct reviendra quand le serveur
                          // annoncera ses directs (F-045) ; pas d'erreur affichée en attendant.
                        ],
                      );
                    }

                    final feedIndex = index - 1;
                    if (feedIndex < state.items.length) {
                      if (state.items.length - feedIndex <= 3 &&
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
                            'feed-entry-${state.items[feedIndex].id}',
                          ),
                          entry: state.items[feedIndex],
                          videoPlaybackGroup: _videoPlaybackGroup,
                        ),
                      );
                    }
                    if (state.error != null) {
                      return _FeedRetryCard(
                        message: 'Impossible de charger la suite',
                        onRetry: state.items.isEmpty
                            ? controller.initialize
                            : controller.loadNext,
                      );
                    }
                    return state.isLoading
                        ? const Padding(
                            padding: EdgeInsets.all(AreneTokens.space16),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        : const SizedBox.shrink();
                  },
                ),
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
  });

  final FeedEntry entry;
  final _FeedVideoPlaybackGroup videoPlaybackGroup;

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (entry.type) {
    FeedItemType.duel => _duelCard(sponsored: false),
    FeedItemType.sponsorise => _duelCard(sponsored: true),
    FeedItemType.publication => _publicationCard(context),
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
    FeedItemType.live => const _LiveBanner(),
    FeedItemType.ceremony => const _MissingFeedContent(
      message: 'Cérémonie indisponible : aucune donnée serveur disponible.',
    ),
  };

  Widget _publicationCard(BuildContext context) {
    final serverContent = entry.serverContent;
    if (serverContent == null) {
      return const _MissingFeedContent(
        message: 'Publication indisponible : contenu du serveur absent.',
      );
    }

    final body = serverContent['body'];
    final mediaValue = serverContent['media'];
    final visibility = serverContent['visibility'];
    if ((body != null && body is! String) ||
        mediaValue is! List<Object?> ||
        !const {'public', 'followers'}.contains(visibility)) {
      return const _MissingFeedContent(
        message: 'Publication indisponible : contenu du serveur invalide.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(AreneTokens.space12),
      decoration: BoxDecoration(
        color: AreneColors.surface,
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        border: Border.all(color: AreneColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Publication', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: AreneTokens.space4),
          Text(
            visibility == 'public' ? 'Publique' : 'Abonnés',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AreneColors.muted),
          ),
          if (body is String && body.trim().isNotEmpty) ...[
            const SizedBox(height: AreneTokens.space8),
            Text(body, style: Theme.of(context).textTheme.bodyMedium),
          ],
          for (final media in mediaValue) ...[
            const SizedBox(height: AreneTokens.space8),
            _FeedPostMedia(
              key: ValueKey(
                'feed-post-media-${entry.id}-${_postMediaId(media)}',
              ),
              media: media,
              playbackGroup: videoPlaybackGroup,
            ),
          ],
        ],
      ),
    );
  }

  Widget _duelCard({required bool sponsored}) {
    final duel = entry.duel;
    if (duel == null) {
      return const _MissingFeedContent(message: 'Duel indisponible.');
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
      return const _MissingFeedContent(message: 'Pronostic indisponible.');
    }
    return PronosticCard(duel: duel);
  }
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
      color: AreneColors.surface,
      borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
      border: Border.all(color: AreneColors.line),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.campaign_outlined,
          size: AreneTokens.iconSize,
          color: AreneColors.muted,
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
              ?.copyWith(color: AreneColors.muted),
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
      color: AreneColors.surface,
      borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
      border: Border.all(color: AreneColors.line),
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
                    ?.copyWith(color: AreneColors.muted),
              ),
            ],
          ),
        ),
        Text(
          action,
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: AreneColors.action),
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
      color: AreneColors.surface,
      borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
      border: Border.all(color: AreneColors.line),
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
                          ?.copyWith(color: AreneColors.muted),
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
      color: AreneColors.surface,
      borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
      border: Border.all(color: AreneColors.line),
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

class _MissingFeedContent extends StatelessWidget {
  const _MissingFeedContent({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Text(
    message,
    style: Theme.of(context).textTheme.bodyMedium
        ?.copyWith(color: AreneColors.error),
  );
}

class _FeedPostMedia extends StatelessWidget {
  const _FeedPostMedia({
    super.key,
    required this.media,
    required this.playbackGroup,
  });

  final Object? media;
  final _FeedVideoPlaybackGroup playbackGroup;

  @override
  Widget build(BuildContext context) {
    final value = media;
    if (value is! Map) {
      return const _UnavailablePostMedia(message: 'Média indisponible.');
    }
    final mediaType = value['mediaType'];
    final variants = value['variants'];
    if (mediaType is! String || variants is! Map) {
      return const _UnavailablePostMedia(message: 'Média indisponible.');
    }
    if (mediaType == 'video') {
      return _FeedPostVideo(
        playbackGroup: playbackGroup,
        videoUrl: _preferredFeedVideoUrl(variants),
      );
    }
    if (mediaType != 'image') {
      return const _UnavailablePostMedia(
        message: 'Type de média indisponible.',
      );
    }
    final imageUrl = variants['image'];
    final uri = imageUrl is String ? Uri.tryParse(imageUrl) : null;
    if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) {
      return const _UnavailablePostMedia(
        message: 'Image indisponible : adresse sécurisée absente.',
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
      child: Image.network(
        uri.toString(),
        key: ValueKey('feed-post-image-${value['mediaId'] ?? ''}'),
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            const _UnavailablePostMedia(message: 'Image indisponible.'),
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
  const _FeedPostVideo({required this.playbackGroup, required this.videoUrl});

  final _FeedVideoPlaybackGroup playbackGroup;
  final String? videoUrl;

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
      if (hasError) _errorMessage = 'Lecture vidéo indisponible.';
    });
  }

  Future<void> _togglePlayback() async {
    final uri = _feedVideoUri(widget.videoUrl);
    if (uri == null) {
      setState(() => _errorMessage = 'Vidéo indisponible.');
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
              () => _errorMessage = 'Impossible de suspendre une autre vidéo.',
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
      setState(
        () => _errorMessage = 'Impossible de suspendre une autre vidéo.',
      );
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
      _errorMessage = 'Impossible de lire cette vidéo.';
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
    final controller = _controller;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 112),
        color: AreneColors.abyss,
        child: _errorMessage != null
            ? _UnavailablePostMedia(message: _errorMessage!)
            : uri == null
            ? const _UnavailablePostMedia(
                message: 'Vidéo indisponible : adresse sécurisée absente.',
              )
            : controller == null || !controller.value.isInitialized
            ? Center(
                child: FilledButton.icon(
                  key: const ValueKey('feed-post-video-play'),
                  onPressed: _isInitializing ? null : _togglePlayback,
                  style: FilledButton.styleFrom(
                    backgroundColor: AreneColors.raised,
                    foregroundColor: AreneColors.ivory,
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
            : Stack(
                alignment: Alignment.bottomRight,
                children: [
                  AspectRatio(
                    aspectRatio: controller.value.aspectRatio,
                    child: VideoPlayer(controller),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AreneTokens.space8),
                    child: IconButton.filled(
                      key: const ValueKey('feed-post-video-toggle'),
                      tooltip: _isPlaying
                          ? 'Mettre en pause'
                          : 'Reprendre la vidéo',
                      onPressed: _togglePlayback,
                      style: IconButton.styleFrom(
                        backgroundColor: AreneColors.raised,
                        foregroundColor: AreneColors.ivory,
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
  const _UnavailablePostMedia({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AreneTokens.space16),
    decoration: BoxDecoration(
      color: AreneColors.raised,
      borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
    ),
    child: Text(
      message,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: AreneColors.muted),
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
                onTap: null,
                child: AnimatedContainer(
                  duration: AreneTokens.motionFast,
                  padding: const EdgeInsets.symmetric(
                    vertical: AreneTokens.space8,
                  ),
                  decoration: BoxDecoration(
                    color: index == 0 ? AreneColors.action : Colors.transparent,
                    borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                  ),
                  child: Text(
                    labels[index],
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: index == 0 ? AreneColors.ivory : AreneColors.muted,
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
        gradient: const LinearGradient(
          colors: [
            AreneColors.actionDeep,
            AreneColors.action,
            AreneColors.abyss,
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
                    foregroundColor: AreneColors.ivory,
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

class _LiveBanner extends StatelessWidget {
  const _LiveBanner();

  @override
  Widget build(BuildContext context) => const _MissingFeedContent(
    message: 'Grand direct indisponible : aucune donnée serveur disponible.',
  );
}
