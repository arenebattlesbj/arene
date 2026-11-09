import '../../../core/format/nombres.dart';
import '../../../core/design/arene_palette.dart';

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/arene_text.dart';
import '../../../core/design/tokens.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/network/my_profile_avatar_provider.dart';
import '../../../core/state/home_refresh.dart';
import '../../../core/widgets/arene_logo.dart';
import '../../../core/widgets/neon_button.dart';
import '../../../core/widgets/toujours_nuit.dart';
import '../data/post_repository.dart';
import '../domain/post.dart';
import 'post_providers.dart';

class StoriesStrip extends ConsumerStatefulWidget {
  const StoriesStrip({super.key, this.pickMedia, this.followingOnly = false});

  final Future<XFile?> Function()? pickMedia;
  final bool followingOnly;

  @override
  ConsumerState<StoriesStrip> createState() => _StoriesStripState();
}

class _StoriesStripState extends ConsumerState<StoriesStrip> {
  var _loading = true;
  var _publishing = false;
  var _uploadProgress = 0.0;
  String? _pendingMediaId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStories();
  }

  @override
  void didUpdateWidget(covariant StoriesStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.followingOnly != widget.followingOnly) {
      _loadStories();
    }
  }

  Future<void> _loadStories() async {
    try {
      await ref
          .read(postRepositoryProvider)
          .loadStories(followingOnly: widget.followingOnly);
      if (context.mounted) {
        setState(() {
          _loading = false;
          _error = null;
        });
      }
    } on PostRepositoryException catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = areneErrorMessage(error.message);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(storiesRefreshRequestProvider, (previous, next) {
      if (previous != null && previous != next) unawaited(_loadStories());
    });
    final myAvatar = ref.watch(myProfileAvatarProvider).asData?.value;
    final allStories = ref.watch(postRepositoryProvider).stories;
    final stories = allStories
        .where((story) => !story.isMine)
        .toList(growable: false);
    final myStory = allStories.where((story) => story.isMine).firstOrNull;
    if (_loading) {
      return const SizedBox(
        height: 192,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return SizedBox(
        height: 192,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Impossible de charger les stories. Réessaie.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              TextButton(
                onPressed: _loadStories,
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      );
    }
    return SizedBox(
      height: _publishing ? 222 : 192,
      child: Column(
        children: [
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space8,
              ),
              scrollDirection: Axis.horizontal,
              itemCount: stories.length + 1,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: AreneTokens.space8),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _StoryTile(
                    id: 'my-story',
                    name: 'Mon story',
                    initial:
                        myAvatar?.initial ??
                        ref
                            .read(postRepositoryProvider)
                            .stories
                            .where((story) => story.isMine)
                            .firstOrNull
                            ?.initial ??
                        '?',
                    avatarUrl:
                        myAvatar?.url ??
                        ref.read(postRepositoryProvider).myAvatarUrl,
                    isMine: true,
                    // A coloured border tells me my story is live.
                    isViewed: myStory == null,
                    hasLiveStory: myStory != null,
                    coverUrl: _storyCoverUrl(myStory),
                    onTap: _publishing
                        ? () {}
                        : myStory == null
                        ? _createStory
                        : () => _myStoryChoices(myStory.id),
                  );
                }
                final story = stories[index - 1];
                return _StoryTile(
                  id: story.id,
                  name: story.creatorName,
                  initial: story.initial,
                  avatarUrl: story.avatarUrl,
                  isMine: false,
                  isViewed: story.isViewed,
                  coverUrl: _storyCoverUrl(story),
                  onTap: () async {
                    await context.push('/stories/${story.id}');
                    if (mounted) await _loadStories();
                  },
                );
              },
            ),
          ),
          if (_publishing)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space16,
              ),
              child: Column(
                children: [
                  Text(
                    'Envoi de ta story',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const SizedBox(height: AreneTokens.space4),
                  LinearProgressIndicator(value: _uploadProgress),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// Like the big networks: my own story can be watched again, or a new one added.
  Future<void> _myStoryChoices(String storyId) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const ValueKey('voir-ma-story'),
              leading: const Icon(Icons.play_circle_outline),
              title: const Text('Voir ma story'),
              onTap: () => Navigator.of(context).pop('voir'),
            ),
            ListTile(
              key: const ValueKey('ajouter-une-story'),
              leading: const Icon(Icons.add_circle_outline),
              title: const Text('Ajouter une story'),
              onTap: () => Navigator.of(context).pop('ajouter'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (choice == 'voir') {
      await context.push('/stories/$storyId');
      if (mounted) await _loadStories();
    } else if (choice == 'ajouter') {
      await _createStory();
    }
  }

  Future<void> _createStory() async {
    if (_publishing) return;
    try {
      final repository = ref.read(postRepositoryProvider);
      if (_pendingMediaId == null) {
        final file = widget.pickMedia == null
            ? await ImagePicker().pickMedia()
            : await widget.pickMedia!();
        if (file == null || !mounted) return;
        setState(() {
          _publishing = true;
          _uploadProgress = 0;
        });
        final uploaded = await repository.uploadMedia(
          file,
          onProgress: (sent, total) {
            if (!mounted || total <= 0) return;
            setState(() {
              _uploadProgress = (sent / total).clamp(0, 1).toDouble();
            });
          },
        );
        _pendingMediaId = uploaded.id;
      } else {
        setState(() {
          _publishing = true;
          _uploadProgress = 1;
        });
      }
      if (!mounted) return;
      final mediaId = _pendingMediaId!;
      final uploaded = await _attendreMediaPret(repository, mediaId);
      if (!mounted) return;
      if (uploaded.status != 'ready') {
        if (uploaded.status == 'failed' ||
            uploaded.status == 'rejected' ||
            uploaded.status == 'expired') {
          _pendingMediaId = null;
        }
        _showMessage(context, _storyMediaStatusMessage(uploaded));
        return;
      }
      final story = await repository.createStory(
        mediaIds: [mediaId],
        visibility: PostVisibility.everyone,
      );
      _pendingMediaId = null;
      if (!mounted) return;
      _showMessage(
        context,
        story.status == 'published'
            ? 'Story publiée.'
            : 'Ta story est encore en préparation. Réessaie dans un instant.',
      );
      await _loadStories();
    } on PostRepositoryException catch (error) {
      if (mounted) {
        _showMessage(context, areneErrorMessage(error.message));
      }
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage(
          context,
          error.code == 'camera_access_denied' ||
                  error.code == 'photo_access_denied'
              ? 'Autorise l’accès à tes photos et vidéos pour publier une story.'
              : 'Impossible d’ouvrir tes photos et vidéos. Réessaie.',
        );
      }
    } on FileSystemException {
      if (mounted) {
        _showMessage(context, 'Impossible de lire ce média. Réessaie.');
      }
    } finally {
      if (mounted) {
        setState(() {
          _publishing = false;
          _uploadProgress = 0;
        });
      }
    }
  }
}

/// How long the app waits for the server to prepare a video before giving up.
/// Tests set it to zero to check the messages without waiting.
@visibleForTesting
Duration attenteMediaMax = const Duration(minutes: 2);

/// A video takes 30 to 60 s to prepare on the server. Instead of sending the
/// person back with « réessaie », wait for it like the big apps do.
Future<UploadedMedia> _attendreMediaPret(
  PostRepository repository,
  String mediaId,
) async {
  final deadline = DateTime.now().add(attenteMediaMax);
  var media = await repository.refreshMedia(mediaId);
  while ((media.status == 'queued' ||
          media.status == 'processing' ||
          media.status == 'uploading') &&
      DateTime.now().isBefore(deadline)) {
    await Future<void>.delayed(const Duration(seconds: 2));
    media = await repository.refreshMedia(mediaId);
  }
  return media;
}

String? _storyCoverUrl(CreatorStory? story) {
  final media = story?.mediaAssets.firstOrNull;
  return media?.thumbnailUrl ?? media?.imageUrl;
}

String _storyMediaStatusMessage(UploadedMedia media) => switch (media.status) {
  'pending_moderation' =>
    'Ton média est encore en préparation. Réessaie dans un instant.',
  'queued' || 'processing' => 'Ton média est en préparation. Reviens dans un instant pour publier ta story.',
  'rejected' => 'Ce média n’a pas été accepté. Choisis-en un autre.',
  'failed' || 'expired' =>
    'Ce média n’a pas pu être préparé. Vérifie le fichier et réessaie.',
  _ => 'Ton média n’est pas encore prêt. Réessaie dans un instant.',
};

class _StoryTile extends StatelessWidget {
  const _StoryTile({
    required this.id,
    required this.name,
    required this.initial,
    required this.isMine,
    required this.isViewed,
    required this.onTap,
    this.avatarUrl,
    this.coverUrl,
    this.hasLiveStory = false,
  });

  final String id;
  final String name;
  final String initial;
  final bool isMine;
  final bool isViewed;
  final VoidCallback onTap;
  final String? avatarUrl;

  /// The story's own picture, shown as the card background.
  final String? coverUrl;

  /// For my own card: a story of mine is live (else the card invites to create).
  final bool hasLiveStory;

  static const double width = 104;
  static const double height = 172;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final fresh = !isViewed || (isMine && hasLiveStory);
    final background = isMine && !hasLiveStory
        ? avatarUrl
        : coverUrl ?? avatarUrl;
    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: palette.cardRelief,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: fresh ? AreneColors.action : palette.line,
            width: fresh ? 2 : 1,
          ),
        ),
        child: InkWell(
          key: ValueKey('story-$id'),
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (isMine && !hasLiveStory)
                Column(
                  children: [
                    Expanded(
                      flex: 3,
                      child: _StoryCover(url: background, initial: initial),
                    ),
                    Expanded(
                      flex: 2,
                      child: Container(
                        color: palette.card,
                        alignment: Alignment.bottomCenter,
                        padding: const EdgeInsets.only(
                          bottom: AreneTokens.space8,
                        ),
                        child: Text(
                          'Créer une story',
                          textAlign: TextAlign.center,
                          style: textTheme.labelMedium?.copyWith(
                            color: palette.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else ...[
                _StoryCover(url: background, initial: initial),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x55020C18),
                        Color(0x00020C18),
                        Color(0xCC020C18),
                      ],
                      stops: [0, .45, 1],
                    ),
                  ),
                ),
                Positioned(
                  left: AreneTokens.space8,
                  top: AreneTokens.space8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fresh ? AreneColors.action : palette.secondaryText,
                      boxShadow: fresh
                          ? [
                              BoxShadow(
                                color: AreneColors.action.withValues(alpha: .5),
                                blurRadius: AreneTokens.space8,
                              ),
                            ]
                          : null,
                    ),
                    child: CircleAvatar(
                      radius: 17,
                      backgroundColor: palette.cardRelief,
                      foregroundImage: avatarUrl == null
                          ? null
                          : NetworkImage(avatarUrl!),
                      // Bad network: fall back to the initial, never an error.
                      onForegroundImageError: avatarUrl == null
                          ? null
                          : (error, stackTrace) {},
                      child: Text(
                        initial,
                        style: textTheme.labelLarge?.copyWith(
                          color: palette.text,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: AreneTokens.space8,
                  right: AreneTokens.space8,
                  bottom: AreneTokens.space8,
                  child: Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: AreneColors.ivory,
                      fontWeight: FontWeight.w700,
                      shadows: const [
                        Shadow(color: Color(0x99000000), blurRadius: 4),
                      ],
                    ),
                  ),
                ),
              ],
              if (isMine)
                Positioned(
                  left: 0,
                  right: 0,
                  top: hasLiveStory ? null : height * 3 / 5 - 18,
                  bottom: hasLiveStory ? 34 : null,
                  child: Center(
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AreneColors.action,
                        border: Border.all(color: palette.card, width: 3),
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 20,
                        color: AreneColors.ivory,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoryCover extends StatelessWidget {
  const _StoryCover({required this.url, required this.initial});

  final String? url;
  final String initial;

  @override
  Widget build(BuildContext context) {
    final fallback = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [context.palette.cardRelief, context.palette.card],
        ),
      ),
      child: Center(
        child: Text(
          initial,
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(color: context.palette.secondaryText),
        ),
      ),
    );
    if (url == null) return fallback;
    return Image.network(
      url!,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}

class PublicationCard extends ConsumerStatefulWidget {
  const PublicationCard({
    super.key,
    required this.post,
    this.mediaBuilder,
    this.onPostDeleted,
  });

  final Post post;
  final Widget Function(Post post)? mediaBuilder;
  final VoidCallback? onPostDeleted;

  @override
  ConsumerState<PublicationCard> createState() => _PublicationCardState();
}

class _PublicationCardState extends ConsumerState<PublicationCard> {
  var _busy = false;

  @override
  void initState() {
    super.initState();
    ref.read(postRepositoryProvider).ensurePost(widget.post);
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } on PostRepositoryException catch (error) {
      if (mounted) {
        _showMessage(context, areneErrorMessage(error.message));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openCreator(Post post) {
    if (post.isMine) {
      context.push('/profil');
    } else {
      context.push('/createur/${post.creatorId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.watch(postRepositoryProvider);
    final post = repository.findPost(widget.post.id) ?? widget.post;
    return Container(
      decoration: BoxDecoration(
        color: context.palette.card,
        borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
        border: Border.all(color: context.palette.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AreneTokens.space12),
            child: Row(
              children: [
                InkWell(
                  onTap: () => _openCreator(post),
                  borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                  child: _PostAvatar(
                    initial: post.initial,
                    imageUrl: post.ownerAvatarUrl,
                    size: 42,
                    backgroundColor: AreneColors.action,
                    foregroundColor: context.palette.campForeground,
                  ),
                ),
                const SizedBox(width: AreneTokens.space8),
                Expanded(
                  child: InkWell(
                    onTap: () => _openCreator(post),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                post.creatorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                            ),
                            if (post.creatorVerified) ...[
                              const SizedBox(width: AreneTokens.space4),
                              const Icon(
                                Icons.verified,
                                size: AreneTokens.iconSize,
                                color: AreneColors.campB,
                              ),
                            ],
                          ],
                        ),
                        if (_postKindDescription(post.kind) case final label?)
                          Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: context.palette.secondaryText,
                                ),
                          ),
                        Text(
                          _timeAgo(post.createdAt),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: context.palette.secondaryText),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!post.isMine)
                  post.isFollowing
                      ? OutlinedButton(
                          onPressed: _busy
                              ? null
                              : () => _toggleFollow(repository, post),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: context.palette.text,
                            side: BorderSide(color: context.palette.line),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AreneTokens.space12,
                            ),
                          ),
                          child: const Text('Suivi'),
                        )
                      : FilledButton(
                          onPressed: _busy
                              ? null
                              : () => _toggleFollow(repository, post),
                          style: FilledButton.styleFrom(
                            backgroundColor:
                                context.palette.followButtonBackground,
                            foregroundColor:
                                context.palette.followButtonForeground,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AreneTokens.space12,
                            ),
                          ),
                          child: const Text('Suivre'),
                        ),
                PopupMenuButton<String>(
                  tooltip: 'Plus d’actions',
                  onSelected: (action) =>
                      _handlePostAction(context, repository, post, action),
                  itemBuilder: (context) => [
                    if (post.isMine)
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Supprimer'),
                      )
                    else ...[
                      PopupMenuItem(
                        value: 'save',
                        child: Text(
                          post.isSaved
                              ? 'Retirer des enregistrements'
                              : 'Enregistrer',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'report',
                        child: Text('Signaler'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          if (post.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space12,
              ),
              // Toucher le texte ouvre la publication (détail et commentaires).
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () =>
                    context.push('/publication/${post.id}', extra: post),
                child: _PostBodyText(text: post.description),
              ),
            ),
          if (post.mediaCount > 0) ...[
            const SizedBox(height: AreneTokens.space8),
            widget.mediaBuilder?.call(post) ??
                _PostGallery(
                  post: post,
                  onTapPhoto: (index) =>
                      _openPostPhotoViewer(context, post, index),
                ),
          ],
          Padding(
            padding: const EdgeInsets.all(AreneTokens.space8),
            child: Row(
              children: [
                Expanded(
                  child: _PostAction(
                    icon: post.isLiked ? Icons.favorite : Icons.favorite_border,
                    label: _compact(post.likeCount),
                    color: post.isLiked
                        ? AreneColors.error
                        : context.palette.secondaryText,
                    onPressed: _busy
                        ? null
                        : () => _perform(() async {
                            await repository.toggleLike(post.id);
                          }),
                  ),
                ),
                Expanded(
                  child: _PostAction(
                    icon: Icons.mode_comment_outlined,
                    label: _compact(post.commentCount),
                    onPressed: () =>
                        context.push('/publication/${post.id}', extra: post),
                  ),
                ),
                Expanded(
                  child: _PostAction(
                    icon: Icons.share_outlined,
                    label: 'Partager',
                    onPressed: () => _showShare(context, post),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handlePostAction(
    BuildContext context,
    PostRepository repository,
    Post post,
    String action,
  ) async {
    if (action == 'report') {
      await _reportContent(context, ref, targetType: 'post', targetId: post.id);
    } else if (action == 'save') {
      await _perform(() async {
        await repository.toggleSaved(post.id);
      });
    } else if (action == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Supprimer cette publication ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Supprimer'),
            ),
          ],
        ),
      );
      if (confirmed != true || !context.mounted) return;
      try {
        await repository.deletePost(post.id);
        widget.onPostDeleted?.call();
        if (context.mounted) {
          _showMessage(context, 'Publication supprimée.');
        }
      } on PostRepositoryException catch (error) {
        if (context.mounted) {
          _showMessage(context, areneErrorMessage(error.message));
        }
      }
    }
  }

  Future<void> _toggleFollow(PostRepository repository, Post post) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await repository.toggleFollow(post.id);
    } on PostRepositoryException {
      if (mounted) {
        _showMessage(context, 'Impossible de suivre pour l’instant. Réessaie.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class PostDetailPage extends ConsumerStatefulWidget {
  const PostDetailPage({super.key, required this.postId, this.initialPost});

  final String postId;
  final Post? initialPost;

  @override
  ConsumerState<PostDetailPage> createState() => _PostDetailPageState();
}

class _PostDetailPageState extends ConsumerState<PostDetailPage> {
  final _commentController = TextEditingController();
  final _commentFocusNode = FocusNode();
  late Post? _post = widget.initialPost;
  var _mediaIndex = 0;
  var _loading = true;
  var _commentsLoading = true;
  var _busy = false;
  String? _replyParentId;
  String? _replyAuthor;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (_post case final post?) {
      ref.read(postRepositoryProvider).ensurePost(post);
      _loading = false;
    } else {
      _loadPost();
    }
    _loadComments();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  void _refresh() {
    setState(() {
      _post = ref.read(postRepositoryProvider).findPost(widget.postId);
    });
  }

  Future<void> _loadPost() async {
    try {
      final post = await ref
          .read(postRepositoryProvider)
          .loadPost(widget.postId);
      if (mounted) {
        setState(() {
          _post = post;
          _loading = false;
          _error = null;
        });
      }
    } on PostRepositoryException catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = areneErrorMessage(error.message);
        });
      }
    }
  }

  Future<void> _loadComments() async {
    try {
      await ref.read(postRepositoryProvider).loadComments(widget.postId);
    } on PostRepositoryException catch (error) {
      if (mounted) {
        setState(() => _error = areneErrorMessage(error.message));
      }
    } finally {
      if (mounted) setState(() => _commentsLoading = false);
    }
  }

  Future<void> _perform(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      _refresh();
    } on PostRepositoryException catch (error) {
      if (mounted) _showMessage(context, areneErrorMessage(error.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handlePostAction(Post post, String action) async {
    final repository = ref.read(postRepositoryProvider);
    if (action == 'save') {
      await _perform(() async {
        await repository.toggleSaved(post.id);
      });
    } else if (action == 'report') {
      await _reportContent(context, ref, targetType: 'post', targetId: post.id);
    } else if (action == 'delete') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Supprimer cette publication ?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Supprimer'),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      try {
        await repository.deletePost(post.id);
        if (mounted) context.pop();
      } on PostRepositoryException catch (error) {
        if (mounted) {
          _showMessage(context, areneErrorMessage(error.message));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final post =
        ref.watch(postRepositoryProvider).findPost(widget.postId) ?? _post;
    if (post == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Publication')),
        body: Center(
          child: _loading
              ? const CircularProgressIndicator()
              : Text(
                  areneErrorMessage(
                    _error ?? 'Cette publication est introuvable.',
                  ),
                ),
        ),
      );
    }
    final repository = ref.watch(postRepositoryProvider);
    final comments = repository.commentsFor(post.id);
    final myAvatar = ref.watch(myProfileAvatarProvider).asData?.value;
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Retour',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const AreneLogo(),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Plus d’actions',
            onSelected: (action) => unawaited(_handlePostAction(post, action)),
            itemBuilder: (context) => [
              if (post.isMine)
                const PopupMenuItem(value: 'delete', child: Text('Supprimer'))
              else ...[
                PopupMenuItem(
                  value: 'save',
                  child: Text(
                    post.isSaved
                        ? 'Retirer des enregistrements'
                        : 'Enregistrer',
                  ),
                ),
                const PopupMenuItem(value: 'report', child: Text('Signaler')),
              ],
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                if (post.mediaCount > 0)
                  Stack(
                    children: [
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final ratio = post.mediaAssets.isEmpty
                              ? 1.55
                              : post.mediaAssets.first.displayAspectRatio;
                          final height = constraints.maxWidth / ratio;
                          return AspectRatio(
                            aspectRatio: ratio,
                            child: PageView.builder(
                              itemCount: post.mediaCount,
                              onPageChanged: (index) =>
                                  setState(() => _mediaIndex = index),
                              itemBuilder: (context, index) {
                                final asset = post.mediaAssets.isEmpty
                                    ? null
                                    : post.mediaAssets[index];
                                final media = _PostMedia(
                                  initial: post.media.isEmpty
                                      ? post.initial
                                      : post.media[index],
                                  height: height,
                                  squareCorners: true,
                                  asset: asset,
                                );
                                if (asset?.kind != PostMediaKind.photo ||
                                    asset?.imageUrl == null) {
                                  return media;
                                }
                                return GestureDetector(
                                  key: ValueKey('detail-photo-${asset!.id}'),
                                  onTap: () => _openPostPhotoViewer(
                                    context,
                                    post,
                                    index,
                                  ),
                                  child: media,
                                );
                              },
                            ),
                          );
                        },
                      ),
                      if (post.mediaCount > 1)
                        Positioned(
                          right: AreneTokens.space12,
                          top: AreneTokens.space12,
                          child: _Pill(
                            label: '${_mediaIndex + 1}/${post.mediaCount}',
                          ),
                        ),
                    ],
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AreneTokens.space16,
                    vertical: AreneTokens.space8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _PostAvatar(
                            initial: post.initial,
                            size: 36,
                            imageUrl: post.ownerAvatarUrl,
                            backgroundColor:
                                context.palette.followButtonBackground,
                            foregroundColor:
                                context.palette.followButtonForeground,
                          ),
                          const SizedBox(width: AreneTokens.space8),
                          Text(
                            post.creatorName,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          if (post.creatorVerified) ...[
                            const SizedBox(width: AreneTokens.space4),
                            const Icon(
                              Icons.verified,
                              size: AreneTokens.iconSize,
                              color: AreneColors.campB,
                            ),
                          ],
                          const SizedBox(width: AreneTokens.space6),
                          Text(
                            _timeAgo(post.createdAt),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: context.palette.secondaryText,
                                ),
                          ),
                        ],
                      ),
                      if (_postKindDescription(post.kind) case final label?)
                        Padding(
                          padding: const EdgeInsets.only(
                            left: AreneTokens.space16,
                          ),
                          child: Text(
                            label,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: context.palette.secondaryText,
                                ),
                          ),
                        ),
                      const SizedBox(height: AreneTokens.space8),
                      _PostBodyText(text: post.description),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AreneTokens.space8,
                    vertical: AreneTokens.space4,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _PostAction(
                          icon: post.isLiked
                              ? Icons.favorite
                              : Icons.favorite_border,
                          label: _compact(post.likeCount),
                          color: post.isLiked
                              ? AreneColors.error
                              : context.palette.secondaryText,
                          onPressed: _busy
                              ? null
                              : () => _perform(() async {
                                  await repository.toggleLike(post.id);
                                }),
                        ),
                      ),
                      Expanded(
                        child: _PostAction(
                          icon: Icons.mode_comment_outlined,
                          label: _compact(post.commentCount),
                          onPressed: () => _focusComment(context),
                        ),
                      ),
                      Expanded(
                        child: _PostAction(
                          icon: Icons.share_outlined,
                          label: 'Partager',
                          onPressed: () => _showShare(context, post),
                        ),
                      ),
                      IconButton(
                        tooltip: post.isSaved
                            ? 'Retirer des enregistrements'
                            : 'Enregistrer',
                        onPressed: _busy
                            ? null
                            : () => _perform(() async {
                                await repository.toggleSaved(post.id);
                              }),
                        icon: Icon(
                          post.isSaved ? Icons.bookmark : Icons.bookmark_border,
                          color: post.isSaved
                              ? AreneColors.action
                              : context.palette.icon,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AreneTokens.space16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Divider(height: AreneTokens.space24),
                      Text(
                        'Commentaires (${post.commentCount})',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AreneTokens.space8),
                      if (_error != null)
                        Text(
                          areneErrorMessage(_error!),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AreneColors.error),
                        ),
                      if (_commentsLoading)
                        const Center(child: CircularProgressIndicator())
                      else if (comments.isEmpty)
                        const Text('Aucun commentaire publié pour le moment.')
                      else
                        for (final comment in comments)
                          _CommentTile(
                            key: ValueKey(comment.id),
                            postId: post.id,
                            comment: comment,
                            canDelete: post.isMine,
                            postAuthorName: post.creatorName,
                            onReply: _replyToComment,
                          ),
                      if (!_commentsLoading &&
                          repository.hasMoreComments(post.id))
                        Center(
                          child: TextButton(
                            onPressed: () async {
                              try {
                                await repository.loadMoreComments(post.id);
                              } on PostRepositoryException catch (error) {
                                if (mounted) {
                                  setState(
                                    () => _error = areneErrorMessage(
                                      error.message,
                                    ),
                                  );
                                }
                              }
                            },
                            child: const Text('Voir les commentaires suivants'),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AreneTokens.space8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_replyAuthor != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: AreneTokens.space4,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Réponse à $_replyAuthor',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: context.palette.secondaryText),
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      _PostAvatar(
                        initial: myAvatar?.initial ?? '?',
                        size: 36,
                        imageUrl: myAvatar?.url,
                      ),
                      const SizedBox(width: AreneTokens.space8),
                      Expanded(
                        child: TextField(
                          key: const ValueKey('post-comment-input'),
                          controller: _commentController,
                          focusNode: _commentFocusNode,
                          enabled: !_busy,
                          decoration: InputDecoration(
                            hintText: _replyAuthor == null
                                ? 'Écrire un commentaire…'
                                : 'Écrire une réponse…',
                          ),
                          onSubmitted: (_) => _addComment(post),
                        ),
                      ),
                      IconButton.filled(
                        tooltip: 'Envoyer le commentaire',
                        onPressed: _busy ? null : () => _addComment(post),
                        style: IconButton.styleFrom(
                          backgroundColor: AreneColors.action,
                        ),
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addComment(Post post) async {
    final text = _commentController.text;
    if (text.trim().isEmpty) return;
    await _perform(() async {
      await ref
          .read(postRepositoryProvider)
          .addComment(post.id, text, parentId: _replyParentId);
      _commentController.clear();
      _replyParentId = null;
      _replyAuthor = null;
    });
  }

  void _replyToComment(PostComment comment) {
    final rootId = comment.parentId ?? comment.id;
    setState(() {
      _replyParentId = rootId;
      _replyAuthor = comment.author;
      _commentController.text = '@${comment.author} ';
      _commentController.selection = TextSelection.collapsed(
        offset: _commentController.text.length,
      );
    });
    _commentFocusNode.requestFocus();
  }

  void _focusComment(BuildContext context) {
    _commentFocusNode.requestFocus();
  }
}

class StoryViewerPage extends ConsumerStatefulWidget {
  const StoryViewerPage({super.key, required this.storyId});

  final String storyId;

  @override
  ConsumerState<StoryViewerPage> createState() => _StoryViewerPageState();
}

class _StoryViewerPageState extends ConsumerState<StoryViewerPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  )..addStatusListener(_onProgressStatus);
  List<CreatorStory> _stories = const [];
  var _storyIndex = 0;
  var _frameIndex = 0;
  var _paused = false;
  var _loading = true;

  CreatorStory get _story => _stories[_storyIndex];

  @override
  void initState() {
    super.initState();
    _loadStory();
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ToujoursNuit(child: Builder(builder: _buildPage));

  Widget _buildPage(BuildContext context) {
    if (_loading || _stories.isEmpty) {
      return Scaffold(
        backgroundColor: ArenePalette.nuit.background,
        body: Center(
          child: _loading
              ? const CircularProgressIndicator()
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Cette story n’a pas pu être chargée. Réessaie.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    TextButton(
                      onPressed: _retryLoadStory,
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
        ),
      );
    }
    final frame = _story.frames[_frameIndex];
    final asset = _story.mediaAssets.isEmpty
        ? null
        : _story.mediaAssets[_frameIndex];
    return Scaffold(
      backgroundColor: ArenePalette.nuit.background,
      body: GestureDetector(
        key: const ValueKey('story-viewer-gestures'),
        onTapUp: (details) {
          if (details.localPosition.dx > MediaQuery.sizeOf(context).width / 2) {
            _nextFrame();
          } else {
            _previousFrame();
          }
        },
        onLongPressStart: (_) {
          setState(() => _paused = true);
          _progress.stop();
        },
        onLongPressEnd: (_) {
          setState(() => _paused = false);
          _progress.forward();
        },
        onVerticalDragEnd: (details) {
          if ((details.primaryVelocity ?? 0) > 0) context.pop();
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            _PostMedia(
              initial: frame,
              height: double.infinity,
              asset: asset,
              squareCorners: true,
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xAA01070F),
                    Colors.transparent,
                    Color(0xDD01070F),
                  ],
                  stops: [0, .35, 1],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AreneTokens.space12),
                    child: Row(
                      children: [
                        for (
                          var index = 0;
                          index < _story.frames.length;
                          index++
                        )
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: AnimatedBuilder(
                                  animation: _progress,
                                  builder: (context, child) =>
                                      LinearProgressIndicator(
                                        minHeight: 3,
                                        value: index < _frameIndex
                                            ? 1
                                            : index == _frameIndex
                                            ? _progress.value
                                            : 0,
                                        backgroundColor:
                                            context.palette.secondaryText,
                                        valueColor:
                                            const AlwaysStoppedAnimation(
                                              AreneColors.ivory,
                                            ),
                                      ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  ListTile(
                    leading: _PostAvatar(initial: _story.initial, size: 38),
                    title: Text(_story.creatorName),
                    trailing: IconButton(
                      tooltip: 'Fermer',
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ),
                  const Spacer(),
                  if (_paused)
                    const Icon(Icons.pause, color: AreneColors.ivory, size: 48),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.all(AreneTokens.space24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        for (final (label, icon, color) in const [
                          ('J’aime', Icons.favorite, AreneColors.error),
                          ('Applaudir', Icons.front_hand, AreneColors.gold),
                          (
                            'Encourager',
                            Icons.local_fire_department,
                            AreneColors.action,
                          ),
                        ])
                          IconButton(
                            tooltip: label,
                            onPressed: () => _sendReaction(
                              label == 'J’aime'
                                  ? '❤️'
                                  : label == 'Applaudir'
                                  ? '👏'
                                  : '🔥',
                            ),
                            icon: Icon(icon, color: color, size: 28),
                          ),
                      ],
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

  void _onProgressStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _nextFrame();
  }

  Future<void> _loadStory() async {
    if (mounted) {
      setState(() {
        _loading = true;
      });
    }
    try {
      final repository = ref.read(postRepositoryProvider);
      await repository.loadStories();
      var stories = repository.stories
          .where((story) => !story.isMine)
          .toList(growable: false);
      if (!stories.any((story) => story.id == widget.storyId)) {
        await repository.loadStory(widget.storyId);
        stories = repository.stories
            .where((story) => !story.isMine)
            .toList(growable: false);
      }

      final index = stories.indexWhere((story) => story.id == widget.storyId);
      if (index < 0) {
        throw const PostRepositoryException(
          'Cette story est introuvable ou expirée.',
        );
      }
      if (mounted) {
        setState(() {
          _stories = stories;
          _storyIndex = index;
          _loading = false;
        });
      }
      await _markViewed();
      if (mounted) _progress.forward();
    } on PostRepositoryException {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _retryLoadStory() async {
    if (!mounted) return;
    await _loadStory();
  }

  Future<void> _markViewed() async {
    try {
      await ref.read(postRepositoryProvider).markStoryViewed(_story.id);
    } on PostRepositoryException catch (error) {
      if (mounted) _showMessage(context, areneErrorMessage(error.message));
    }
  }

  Future<void> _sendReaction(String reaction) async {
    try {
      await ref.read(postRepositoryProvider).reactToStory(_story.id, reaction);
      if (mounted) _showMessage(context, 'Réaction enregistrée.');
    } on PostRepositoryException catch (error) {
      if (mounted) _showMessage(context, areneErrorMessage(error.message));
    }
  }

  void _nextFrame() {
    if (_frameIndex + 1 < _story.frames.length) {
      setState(() => _frameIndex++);
      _progress
        ..reset()
        ..forward();
      return;
    }
    if (_storyIndex + 1 < _stories.length) {
      setState(() {
        _storyIndex++;
        _frameIndex = 0;
      });
      _markViewed();
      _progress
        ..reset()
        ..forward();
    } else {
      context.pop();
    }
  }

  void _previousFrame() {
    if (_frameIndex > 0) {
      setState(() => _frameIndex--);
    } else if (_storyIndex > 0) {
      setState(() {
        _storyIndex--;
        _frameIndex = _story.frames.length - 1;
      });
    } else {
      return;
    }
    _markViewed();
    _progress
      ..reset()
      ..forward();
  }
}

class SavedPostsPage extends ConsumerStatefulWidget {
  const SavedPostsPage({super.key});

  @override
  ConsumerState<SavedPostsPage> createState() => _SavedPostsPageState();
}

class _SavedPostsPageState extends ConsumerState<SavedPostsPage> {
  var _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      await ref.read(postRepositoryProvider).loadSavedPosts();
      if (mounted) {
        setState(() {
          _loading = false;
          _error = null;
        });
      }
    } on PostRepositoryException catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = areneErrorMessage(error.message);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final posts = ref.watch(postRepositoryProvider).savedPosts;
    return Scaffold(
      appBar: AppBar(title: const Text('Mes enregistrements')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(areneErrorMessage(_error!)),
                  TextButton(onPressed: _load, child: const Text('Réessayer')),
                ],
              ),
            )
          : posts.isEmpty
          ? const Center(child: Text('Aucune publication enregistrée.'))
          : ListView.separated(
              padding: const EdgeInsets.all(AreneTokens.space12),
              itemCount: posts.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AreneTokens.space12),
              itemBuilder: (context, index) =>
                  PublicationCard(post: posts[index]),
            ),
    );
  }
}

class PostComposerPage extends ConsumerStatefulWidget {
  const PostComposerPage({
    super.key,
    this.initialMedia = const [],
    this.initialMediaKind = PostMediaKind.photo,
    this.initialDescription = '',
  });

  final List<XFile> initialMedia;
  final PostMediaKind initialMediaKind;
  final String initialDescription;

  @override
  ConsumerState<PostComposerPage> createState() => _PostComposerPageState();
}

class _PostComposerPageState extends ConsumerState<PostComposerPage> {
  final _description = TextEditingController();
  final _picker = ImagePicker();
  final _selectedFiles = <XFile>[];
  final _uploadedIds = <String>[];
  final _previewBytes = <Uint8List?>[];
  var _kind = PostMediaKind.photo;
  var _visibility = PostVisibility.everyone;
  var _multiple = false;
  var _publishing = false;
  var _uploadProgress = 0.0;
  var _uploadingIndex = 0;
  var _checkingMedia = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _kind = widget.initialMediaKind;
    _multiple = widget.initialMedia.length > 1;
    _selectedFiles.addAll(widget.initialMedia.take(10));
    _description.text = widget.initialDescription;
    unawaited(_loadPreviews());
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasMedia = _selectedFiles.isNotEmpty;
    final canPublish = _description.text.trim().isNotEmpty || hasMedia;
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Fermer',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.close),
        ),
        title: const Text(
          'Créer une publication',
          style: TextStyle(fontFamily: AreneText.family),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space12,
                vertical: AreneTokens.space8,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _MediaModeChip(
                      label: 'Photo',
                      selected: !_multiple && _kind == PostMediaKind.photo,
                      onSelected: () => _selectMode(PostMediaKind.photo),
                    ),
                  ),
                  const SizedBox(width: AreneTokens.space6),
                  Expanded(
                    child: _MediaModeChip(
                      label: 'Vidéo',
                      selected: !_multiple && _kind == PostMediaKind.video,
                      onSelected: () => _selectMode(PostMediaKind.video),
                    ),
                  ),
                  const SizedBox(width: AreneTokens.space6),
                  Expanded(
                    child: _MediaModeChip(
                      label: 'Plusieurs',
                      selected: _multiple,
                      onSelected: _selectMultiple,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AreneTokens.space16,
                  AreneTokens.space4,
                  AreneTokens.space16,
                  AreneTokens.space12,
                ),
                children: [
                  Container(
                    padding: const EdgeInsets.all(AreneTokens.space12),
                    decoration: BoxDecoration(
                      color: context.palette.card,
                      borderRadius: BorderRadius.circular(
                        AreneTokens.radiusSmall,
                      ),
                      border: Border.all(color: context.palette.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          key: const ValueKey('post-composer-text'),
                          controller: _description,
                          maxLength: 500,
                          minLines: 3,
                          maxLines: 4,
                          onChanged: (_) => setState(() {}),
                          buildCounter:
                              (
                                context, {
                                required currentLength,
                                required isFocused,
                                required maxLength,
                              }) => Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  '$currentLength/$maxLength',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: context.palette.secondaryText,
                                      ),
                                ),
                              ),
                          decoration: const InputDecoration(
                            hintText: 'Qu’est-ce que tu veux partager ?',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        if (hasMedia)
                          _ComposerMediaList(
                            files: _selectedFiles,
                            previews: _previewBytes,
                            multiple: _multiple,
                            onRemove: _removeMedia,
                            onAdd: _multiple ? _pickMedia : null,
                            onReplace: _multiple ? null : _pickMedia,
                          )
                        else
                          Align(
                            alignment: Alignment.centerLeft,
                            child: OutlinedButton.icon(
                              onPressed: _publishing ? null : _pickMedia,
                              icon: const Icon(
                                Icons.add_photo_alternate_outlined,
                              ),
                              label: Text(
                                _multiple
                                    ? 'Ajouter des photos'
                                    : _kind == PostMediaKind.photo
                                    ? 'Ajouter une photo'
                                    : 'Ajouter une vidéo',
                              ),
                            ),
                          ),
                        if (_hashtags.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: AreneTokens.space8,
                            ),
                            child: Wrap(
                              spacing: AreneTokens.space8,
                              runSpacing: AreneTokens.space4,
                              children: [
                                for (final hashtag in _hashtags)
                                  Chip(
                                    label: Text(hashtag),
                                    visualDensity: VisualDensity.compact,
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space16),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: AreneTokens.space12,
                      ),
                      child: Text(
                        areneErrorMessage(_error!),
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AreneColors.error),
                      ),
                    ),
                  Container(
                    padding: const EdgeInsets.all(AreneTokens.space12),
                    decoration: BoxDecoration(
                      color: context.palette.card,
                      borderRadius: BorderRadius.circular(
                        AreneTokens.radiusSmall,
                      ),
                      border: Border.all(color: context.palette.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Qui peut voir cette publication ?',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: AreneTokens.space4),
                        Row(
                          children: [
                            Icon(
                              _visibility == PostVisibility.everyone
                                  ? Icons.public
                                  : Icons.people_outline,
                              color: context.palette.secondaryText,
                              size: AreneTokens.iconSize,
                            ),
                            const SizedBox(width: AreneTokens.space8),
                            Expanded(
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<PostVisibility>(
                                  key: const ValueKey(
                                    'post-composer-visibility',
                                  ),
                                  value: _visibility,
                                  isExpanded: true,
                                  items: const [
                                    DropdownMenuItem(
                                      value: PostVisibility.everyone,
                                      child: Text('Tout le monde'),
                                    ),
                                    DropdownMenuItem(
                                      value: PostVisibility.followers,
                                      child: Text('Mes abonnés'),
                                    ),
                                  ],
                                  onChanged: _publishing
                                      ? null
                                      : (value) {
                                          if (value != null) {
                                            setState(() => _visibility = value);
                                          }
                                        },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AreneTokens.space16,
                AreneTokens.space8,
                AreneTokens.space16,
                AreneTokens.space16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_publishing) ...[
                    Text(
                      _checkingMedia
                          ? 'Préparation de ton média ${_uploadingIndex + 1}/${_selectedFiles.length}…'
                          : 'Envoi du média ${_uploadingIndex + 1}/${_selectedFiles.length}',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: context.palette.secondaryText),
                    ),
                    const SizedBox(height: AreneTokens.space4),
                    LinearProgressIndicator(value: _uploadProgress),
                    const SizedBox(height: AreneTokens.space8),
                  ],
                  NeonButton(
                    label: _publishing ? 'Envoi en cours…' : 'Publier',
                    onPressed: canPublish && !_publishing ? _publish : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickMedia() async {
    try {
      final selected = _multiple
          ? await _picker.pickMultiImage(limit: 10)
          : <XFile?>[
              if (_kind == PostMediaKind.photo)
                await _picker.pickImage(source: ImageSource.gallery)
              else
                await _picker.pickVideo(source: ImageSource.gallery),
            ].whereType<XFile>().toList(growable: false);
      if (selected.isEmpty || !mounted) return;
      final limited = selected.take(_multiple ? 10 : 1).toList();
      final previews = await _readPreviews(limited);
      if (!mounted) return;
      setState(() {
        _selectedFiles
          ..clear()
          ..addAll(limited);
        _previewBytes
          ..clear()
          ..addAll(previews);
        _uploadedIds.clear();
        _error = null;
      });
    } on PlatformException catch (error) {
      if (mounted) {
        setState(
          () => _error = areneErrorMessage(
            error.message ?? 'Impossible d’ouvrir les médias.',
          ),
        );
      }
    } on FileSystemException {
      if (mounted) {
        setState(() => _error = 'Impossible de lire ce média. Réessaie.');
      }
    }
  }

  Future<void> _loadPreviews() async {
    if (_selectedFiles.isEmpty) return;
    try {
      final previews = await _readPreviews(_selectedFiles);
      if (mounted) {
        setState(() {
          _previewBytes
            ..clear()
            ..addAll(previews);
        });
      }
    } on FileSystemException {
      if (mounted) {
        setState(() => _error = 'Impossible de lire ce média. Réessaie.');
      }
    }
  }

  Future<List<Uint8List?>> _readPreviews(List<XFile> files) async =>
      Future.wait(
        files.map(
          (file) => _kind == PostMediaKind.photo
              ? file.readAsBytes()
              : Future<Uint8List?>.value(null),
        ),
      );

  List<String> get _hashtags => RegExp(
    r'#[\p{L}\p{N}_]+',
    unicode: true,
  ).allMatches(_description.text).map((match) => match.group(0)!).toList();

  void _selectMode(PostMediaKind kind) {
    setState(() {
      _kind = kind;
      _multiple = false;
      _selectedFiles.clear();
      _previewBytes.clear();
      _uploadedIds.clear();
      _error = null;
    });
  }

  void _selectMultiple() {
    setState(() {
      _kind = PostMediaKind.photo;
      _multiple = true;
      _selectedFiles.clear();
      _previewBytes.clear();
      _uploadedIds.clear();
      _error = null;
    });
  }

  void _removeMedia(int index) {
    setState(() {
      _selectedFiles.removeAt(index);
      if (index < _previewBytes.length) _previewBytes.removeAt(index);
      _uploadedIds.clear();
    });
  }

  Future<void> _publish() async {
    if (_description.text.trim().isEmpty && _selectedFiles.isEmpty) return;
    setState(() {
      _publishing = true;
      _error = null;
    });
    try {
      final repository = ref.read(postRepositoryProvider);
      while (_uploadedIds.length < _selectedFiles.length) {
        _uploadingIndex = _uploadedIds.length;
        _checkingMedia = false;
        _uploadProgress = 0;
        if (mounted) setState(() {});
        final uploaded = await repository.uploadMedia(
          _selectedFiles[_uploadedIds.length],
          onProgress: (sent, total) {
            if (!mounted || total <= 0) return;
            setState(() {
              _uploadProgress =
                  ((_uploadingIndex + sent / total) / _selectedFiles.length)
                      .clamp(0, 1);
            });
          },
        );
        _uploadedIds.add(uploaded.id);
      }
      for (var index = 0; index < _uploadedIds.length; index++) {
        final mediaId = _uploadedIds[index];
        _uploadingIndex = index;
        _checkingMedia = true;
        _uploadProgress = (index + 1) / _selectedFiles.length;
        if (mounted) setState(() {});
        final uploaded = await _attendreMediaPret(repository, mediaId);
        if (uploaded.status != 'ready') {
          throw PostRepositoryException(
            _mediaStatusMessage(
              uploaded,
              _selectedFiles[index],
              multiple: _multiple,
            ),
          );
        }
      }
      final post = await repository.publish(
        description: _description.text,
        visibility: _visibility,
        mediaIds: List.unmodifiable(_uploadedIds),
      );
      if (!mounted) return;
      _showMessage(
        context,
        post.status == 'published'
            ? 'Ta publication est en ligne.'
            : 'Ton texte est en attente de vérification avant sa publication.',
      );
      context.pop();
    } on PostRepositoryException catch (error) {
      if (mounted) setState(() => _error = areneErrorMessage(error.message));
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  String _mediaStatusMessage(
    UploadedMedia media,
    XFile file, {
    required bool multiple,
  }) {
    if (media.status == 'rejected') {
      return 'Ce média n’a pas été accepté${media.rejectionReason == null ? '.' : ' : ${media.rejectionReason}'}';
    }
    if (media.status == 'pending_moderation') {
      return 'Ton média est encore en préparation. Réessaie dans un instant.';
    }
    if (media.status == 'queued' || media.status == 'processing') {
      return 'Ton média est en cours de préparation. Réessaie dans un instant.';
    }
    if (media.status == 'failed' && !multiple && _isVideoFile(file)) {
      return 'Cette vidéo n’a pas pu être traitée. Vérifie qu’elle dure 60 secondes maximum et que son format est MP4 ou MOV.';
    }
    if (media.status == 'failed') {
      return 'Ce média n’a pas pu être traité. Vérifie son format et réessaie.';
    }
    return 'Le média n’est pas encore prêt. Réessaie dans un instant.';
  }
}

class _MediaModeChip extends StatelessWidget {
  const _MediaModeChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) => ChoiceChip(
    key: ValueKey('post-composer-mode-$label'),
    label: Center(child: Text(label)),
    selected: selected,
    onSelected: (_) => onSelected(),
    selectedColor: context.palette.activeTabBackground,
    backgroundColor: context.palette.card,
    labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
      color: selected
          ? context.palette.activeTabForeground
          : context.palette.secondaryText,
    ),
    side: BorderSide(
      color: selected
          ? context.palette.activeTabBackground
          : context.palette.line,
    ),
    showCheckmark: false,
  );
}

class _ComposerMediaList extends StatelessWidget {
  const _ComposerMediaList({
    required this.files,
    required this.previews,
    required this.multiple,
    required this.onRemove,
    this.onAdd,
    this.onReplace,
  });

  final List<XFile> files;
  final List<Uint8List?> previews;
  final bool multiple;
  final ValueChanged<int> onRemove;
  final VoidCallback? onAdd;
  final VoidCallback? onReplace;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AreneTokens.space8),
    child: SizedBox(
      height: multiple ? 132 : 156,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: files.length + (onAdd == null ? 0 : 1),
        separatorBuilder: (_, _) => const SizedBox(width: AreneTokens.space8),
        itemBuilder: (context, index) {
          if (index == files.length) {
            return SizedBox(
              width: 76,
              child: OutlinedButton(
                key: const ValueKey('post-composer-add-media'),
                onPressed: onAdd,
                child: const Icon(Icons.add),
              ),
            );
          }
          return _ComposerMediaPreview(
            key: ValueKey('post-composer-media-$index'),
            file: files[index],
            preview: index < previews.length ? previews[index] : null,
            isVideo: !multiple && _isVideoFile(files[index]),
            width: multiple ? 116 : 156,
            removeKey: ValueKey('post-composer-remove-media-$index'),
            onTap: onReplace,
            onRemove: () => onRemove(index),
          );
        },
      ),
    ),
  );
}

class _ComposerMediaPreview extends StatelessWidget {
  const _ComposerMediaPreview({
    super.key,
    required this.file,
    required this.preview,
    required this.isVideo,
    required this.width,
    required this.removeKey,
    required this.onTap,
    required this.onRemove,
  });

  final XFile file;
  final Uint8List? preview;
  final bool isVideo;
  final double width;
  final Key removeKey;
  final VoidCallback? onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: Stack(
      fit: StackFit.expand,
      children: [
        Material(
          color: context.palette.cardRelief,
          borderRadius: BorderRadius.circular(AreneTokens.radiusSmall),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: isVideo
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.play_circle_outline,
                        size: 44,
                        color: context.palette.text,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AreneTokens.space8),
                        child: Text(
                          file.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                    ],
                  )
                : preview == null
                ? Center(
                    child: Icon(
                      Icons.image_outlined,
                      color: context.palette.secondaryText,
                    ),
                  )
                : Image.memory(
                    preview!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        color: context.palette.secondaryText,
                      ),
                    ),
                  ),
          ),
        ),
        Positioned(
          top: AreneTokens.space4,
          right: AreneTokens.space4,
          child: IconButton.filledTonal(
            key: removeKey,
            tooltip: 'Retirer ${file.name}',
            onPressed: onRemove,
            icon: const Icon(Icons.close, size: AreneTokens.iconSize),
            visualDensity: VisualDensity.compact,
          ),
        ),
      ],
    ),
  );
}

bool _isVideoFile(XFile file) {
  final name = file.name.toLowerCase();
  return const ['.mp4', '.mov', '.m4v', '.webm'].any(name.endsWith);
}

class _CommentTile extends ConsumerStatefulWidget {
  const _CommentTile({
    super.key,
    required this.postId,
    required this.comment,
    required this.canDelete,
    required this.postAuthorName,
    required this.onReply,
  });

  final String postId;
  final PostComment comment;
  final bool canDelete;
  final String postAuthorName;
  final ValueChanged<PostComment> onReply;

  @override
  ConsumerState<_CommentTile> createState() => _CommentTileState();
}

class _CommentTileState extends ConsumerState<_CommentTile> {
  var _expanded = false;
  var _loadingReplies = false;
  var _loadingMore = false;
  String? _replyError;

  Future<void> _toggleReplies() async {
    if (_expanded) {
      setState(() => _expanded = false);
      return;
    }
    final repository = ref.read(postRepositoryProvider);
    setState(() {
      _expanded = true;
      _replyError = null;
    });
    if (repository.hasLoadedReplies(widget.postId, widget.comment.id)) return;
    setState(() => _loadingReplies = true);
    try {
      await repository.loadReplies(widget.postId, widget.comment.id);
    } on PostRepositoryException catch (error) {
      if (mounted) setState(() => _replyError = error.message);
    } finally {
      if (mounted) setState(() => _loadingReplies = false);
    }
  }

  Future<void> _loadMoreReplies() async {
    setState(() {
      _loadingMore = true;
      _replyError = null;
    });
    try {
      await ref
          .read(postRepositoryProvider)
          .loadMoreReplies(widget.postId, widget.comment.id);
    } on PostRepositoryException catch (error) {
      if (mounted) setState(() => _replyError = error.message);
    } finally {
      if (mounted) setState(() => _loadingMore = false);
    }
  }

  Future<void> _retryReplies() async {
    setState(() {
      _loadingReplies = true;
      _replyError = null;
    });
    try {
      await ref
          .read(postRepositoryProvider)
          .loadReplies(widget.postId, widget.comment.id);
    } on PostRepositoryException catch (error) {
      if (mounted) setState(() => _replyError = error.message);
    } finally {
      if (mounted) setState(() => _loadingReplies = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.watch(postRepositoryProvider);
    final replies = repository.repliesFor(widget.postId, widget.comment.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: AreneTokens.space8),
      child: Container(
        padding: const EdgeInsets.all(AreneTokens.space8),
        decoration: BoxDecoration(
          color: context.palette.card,
          borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
          border: Border.all(color: context.palette.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _commentContent(context, widget.comment, isReply: false),
            if (_expanded) ...[
              const Divider(height: AreneTokens.space20),
              if (_loadingReplies)
                const Center(child: CircularProgressIndicator())
              else if (_replyError != null)
                TextButton(
                  onPressed: _retryReplies,
                  child: Text('Impossible de charger les réponses. Réessayer.'),
                )
              else ...[
                for (final reply in replies)
                  Padding(
                    padding: const EdgeInsets.only(
                      left: AreneTokens.space16,
                      bottom: AreneTokens.space8,
                    ),
                    child: _commentContent(context, reply, isReply: true),
                  ),
                if (repository.hasMoreReplies(widget.postId, widget.comment.id))
                  TextButton(
                    onPressed: _loadingMore ? null : _loadMoreReplies,
                    child: Text(
                      _loadingMore
                          ? 'Chargement…'
                          : 'Voir les réponses suivantes',
                    ),
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _commentContent(
    BuildContext context,
    PostComment comment, {
    required bool isReply,
  }) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _PostAvatar(
        initial: comment.initial,
        size: isReply ? 30 : 36,
        imageUrl: comment.avatarUrl,
      ),
      const SizedBox(width: AreneTokens.space8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          comment.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                      const SizedBox(width: AreneTokens.space8),
                      Text(
                        comment.createdAt,
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: context.palette.secondaryText),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 32,
                  height: 22,
                  child: PopupMenuButton<String>(
                    key: ValueKey('comment-actions-${comment.id}'),
                    padding: EdgeInsets.zero,
                    iconSize: 18,
                    icon: Icon(
                      Icons.more_vert,
                      size: 18,
                      color: context.palette.secondaryText,
                    ),
                    tooltip: 'Actions sur le commentaire',
                    onSelected: (value) => _handleCommentAction(
                      context,
                      comment,
                      value,
                      isReply: isReply,
                    ),
                    itemBuilder: (context) => [
                      if (widget.canDelete && !isReply)
                        PopupMenuItem(
                          value: comment.pinned ? 'unpin' : 'pin',
                          child: Text(
                            comment.pinned ? 'Désépingler' : 'Épingler',
                          ),
                        ),
                      if (comment.isMine || widget.canDelete)
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Supprimer'),
                        ),
                      if (!comment.isMine)
                        const PopupMenuItem(
                          value: 'report',
                          child: Text('Signaler'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            Text(comment.text),
            if (comment.pinned)
              Text(
                'Épinglé',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: context.palette.goldText),
              ),
            if (comment.likedByPostAuthor)
              Semantics(
                key: ValueKey('comment-liked-by-author-${comment.id}'),
                label: '❤ par ${widget.postAuthorName}',
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.favorite,
                      color: AreneColors.error,
                      size: 12,
                    ),
                    const SizedBox(width: AreneTokens.space4),
                    Text(
                      'par ${widget.postAuthorName}',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: context.palette.secondaryText),
                    ),
                  ],
                ),
              ),
            if (comment.status == 'pending_moderation')
              Text(
                'En attente de validation',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: context.palette.secondaryText),
              ),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AreneTokens.space8,
              children: [
                TextButton.icon(
                  key: ValueKey('comment-like-${comment.id}'),
                  onPressed: comment.status == 'published'
                      ? () => _toggleLike(context, comment)
                      : null,
                  style: TextButton.styleFrom(
                    foregroundColor: context.palette.secondaryText,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  icon: Icon(
                    comment.likedByMe ? Icons.favorite : Icons.favorite_border,
                    color: comment.likedByMe
                        ? AreneColors.error
                        : context.palette.secondaryText,
                    size: 18,
                  ),
                  // Pas de « 0 » : seulement le cœur tant que personne n'a aimé.
                  label: Text(
                    comment.likeCount > 0
                        ? formatCompact(comment.likeCount)
                        : '',
                  ),
                ),
                TextButton(
                  key: ValueKey('comment-reply-${comment.id}'),
                  onPressed: comment.status == 'published'
                      ? () => widget.onReply(comment)
                      : null,
                  style: TextButton.styleFrom(
                    foregroundColor: context.palette.secondaryText,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  child: const Text('Répondre'),
                ),
                if (!isReply && comment.replyCount > 0)
                  TextButton(
                    key: ValueKey('comment-replies-${comment.id}'),
                    onPressed: _toggleReplies,
                    style: TextButton.styleFrom(
                      foregroundColor: context.palette.secondaryText,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 32),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    child: Text(
                      _expanded
                          ? 'Masquer les réponses'
                          : 'Voir ${comment.replyCount} réponses',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ],
  );

  Future<void> _toggleLike(BuildContext context, PostComment comment) async {
    try {
      await ref
          .read(postRepositoryProvider)
          .toggleCommentLike(widget.postId, comment.id);
    } on PostRepositoryException catch (error) {
      if (context.mounted) {
        _showMessage(context, areneErrorMessage(error.message));
      }
    }
  }

  Future<void> _handleCommentAction(
    BuildContext context,
    PostComment comment,
    String action, {
    required bool isReply,
  }) async {
    if (action == 'report') {
      await _reportContent(
        context,
        ref,
        targetType: 'comment',
        targetId: comment.id,
      );
      if (!context.mounted) return;
      return;
    }
    try {
      final repository = ref.read(postRepositoryProvider);
      if (action == 'delete') {
        await repository.deleteComment(widget.postId, comment.id);
      } else if (!isReply && (action == 'pin' || action == 'unpin')) {
        await repository.pinComment(widget.postId, comment.id, action == 'pin');
      }
    } on PostRepositoryException catch (error) {
      if (context.mounted) {
        _showMessage(context, areneErrorMessage(error.message));
      }
    }
  }
}

class _PostMedia extends StatelessWidget {
  const _PostMedia({
    required this.initial,
    required this.height,
    this.squareCorners = false,
    this.asset,
  });

  final String initial;
  final double height;
  final bool squareCorners;
  final PostMedia? asset;

  @override
  Widget build(BuildContext context) {
    final borderRadius = squareCorners
        ? BorderRadius.zero
        : BorderRadius.circular(AreneTokens.radiusSmall);
    if (asset?.kind == PostMediaKind.photo && asset?.imageUrl != null) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: Image.network(
          asset!.imageUrl!,
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.4),
          errorBuilder: (_, _, _) => _UnavailablePostMedia(
            message: 'Image indisponible.',
            height: height,
          ),
        ),
      );
    }
    if (asset?.kind == PostMediaKind.video && asset?.videoUrl != null) {
      return _PostNetworkVideo(
        url: asset!.videoUrl!,
        height: height,
        borderRadius: borderRadius,
        previewUrl: asset!.thumbnailUrl,
      );
    }
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: initial == 'N'
              ? const [AreneColors.campB, AreneColors.abyss]
              : const [AreneColors.campA, AreneColors.abyss],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: Theme.of(context).textTheme.displayLarge?.copyWith(
          color: AreneColors.ivory,
          shadows: const [Shadow(color: AreneColors.abyss, blurRadius: 16)],
        ),
      ),
    );
  }
}

class _PostGallery extends StatefulWidget {
  const _PostGallery({required this.post, required this.onTapPhoto});

  final Post post;
  final ValueChanged<int> onTapPhoto;

  @override
  State<_PostGallery> createState() => _PostGalleryState();
}

class _PostGalleryState extends State<_PostGallery> {
  var _index = 0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final post = widget.post;
      final firstMedia = post.mediaAssets.firstOrNull;
      final ratio =
          firstMedia?.displayAspectRatio ??
          (constraints.maxWidth / 236).clamp(4 / 5, 1.91).toDouble();
      final height = constraints.maxWidth / ratio;
      return Stack(
        children: [
          AspectRatio(
            aspectRatio: ratio,
            child: PageView.builder(
              itemCount: post.mediaCount,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (context, index) {
                final asset = post.mediaAssets.isEmpty
                    ? null
                    : post.mediaAssets[index];
                final media = _PostMedia(
                  initial: post.media.isEmpty
                      ? post.initial
                      : post.media[index],
                  height: height,
                  asset: asset,
                );
                if (asset?.kind != PostMediaKind.photo ||
                    asset?.imageUrl == null) {
                  return media;
                }
                return GestureDetector(
                  key: ValueKey('feed-photo-${asset!.id}'),
                  onTap: () => widget.onTapPhoto(index),
                  child: media,
                );
              },
            ),
          ),
          if (post.mediaCount > 1)
            Positioned(
              top: AreneTokens.space8,
              right: AreneTokens.space8,
              child: _Pill(label: '${_index + 1}/${post.mediaCount}'),
            ),
        ],
      );
    },
  );
}

void _openPostPhotoViewer(BuildContext context, Post post, int mediaIndex) {
  if (mediaIndex >= post.mediaAssets.length) return;
  final selected = post.mediaAssets[mediaIndex];
  if (selected.kind != PostMediaKind.photo || selected.imageUrl == null) {
    return;
  }
  final photos = post.mediaAssets
      .where(
        (asset) => asset.kind == PostMediaKind.photo && asset.imageUrl != null,
      )
      .toList(growable: false);
  final initialIndex = photos.indexWhere((asset) => asset.id == selected.id);
  if (initialIndex < 0) return;
  Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) =>
          PostPhotoViewerPage(photos: photos, initialIndex: initialIndex),
    ),
  );
}

class PostPhotoViewerPage extends StatefulWidget {
  const PostPhotoViewerPage({
    super.key,
    required this.photos,
    required this.initialIndex,
  });

  final List<PostMedia> photos;
  final int initialIndex;

  @override
  State<PostPhotoViewerPage> createState() => _PostPhotoViewerPageState();
}

class _PostPhotoViewerPageState extends State<PostPhotoViewerPage> {
  late final _pageController = PageController(initialPage: widget.initialIndex);
  late var _index = widget.initialIndex;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ToujoursNuit(
    child: Scaffold(
      backgroundColor: ArenePalette.nuit.background,
      appBar: AppBar(
        backgroundColor: ArenePalette.nuit.background,
        leading: IconButton(
          tooltip: 'Fermer la photo',
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
        title: Text('${_index + 1}/${widget.photos.length}'),
      ),
      body: PageView.builder(
        key: const ValueKey('post-photo-viewer-pages'),
        controller: _pageController,
        itemCount: widget.photos.length,
        onPageChanged: (index) => setState(() => _index = index),
        itemBuilder: (context, index) => Center(
          child: InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Image.network(
              widget.photos[index].imageUrl!,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => const Text(
                'Impossible de charger cette photo.',
                style: TextStyle(color: AreneColors.ivory),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _PostBodyText extends StatelessWidget {
  const _PostBodyText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    final pattern = RegExp(r'#[\p{L}\p{N}_]+', unicode: true);
    final spans = <TextSpan>[];
    var offset = 0;
    for (final match in pattern.allMatches(text)) {
      if (match.start > offset) {
        spans.add(TextSpan(text: text.substring(offset, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(0),
          style: const TextStyle(color: AreneColors.action),
        ),
      );
      offset = match.end;
    }
    if (offset < text.length) {
      spans.add(TextSpan(text: text.substring(offset)));
    }
    return RichText(
      text: TextSpan(style: style, children: spans),
    );
  }
}

class _PostNetworkVideo extends StatefulWidget {
  const _PostNetworkVideo({
    required this.url,
    required this.height,
    required this.borderRadius,
    required this.previewUrl,
  });

  final String url;
  final double height;
  final BorderRadius borderRadius;
  final String? previewUrl;

  @override
  State<_PostNetworkVideo> createState() => _PostNetworkVideoState();
}

class _PostNetworkVideoState extends State<_PostNetworkVideo> {
  VideoPlayerController? _controller;
  var _loading = false;
  String? _error;

  @override
  void didUpdateWidget(covariant _PostNetworkVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _disposeController();
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  Future<void> _togglePlayback() async {
    final controller = _controller;
    if (controller != null && controller.value.isInitialized) {
      if (controller.value.isPlaying) {
        await controller.pause();
      } else {
        await controller.play();
      }
      if (mounted) setState(() {});
      return;
    }
    final uri = Uri.tryParse(widget.url);
    if (uri == null || uri.scheme != 'https' || !uri.hasAuthority) {
      setState(() => _error = 'Vidéo indisponible : adresse non sécurisée.');
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    final next = VideoPlayerController.networkUrl(uri);
    _controller = next;
    try {
      await next.initialize();
      await next.play();
      if (mounted) setState(() => _loading = false);
    } on PlatformException {
      await next.dispose();
      if (identical(_controller, next)) _controller = null;
      if (mounted) {
        setState(() {
          _loading = false;
          _error = 'Impossible de lire cette vidéo.';
        });
      }
    }
  }

  void _disposeController() {
    final controller = _controller;
    _controller = null;
    if (controller != null) unawaited(controller.dispose());
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    final previewUri = Uri.tryParse(widget.previewUrl ?? '');
    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (controller?.value.isInitialized == true)
              SizedBox.expand(
                child: FittedBox(
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, -0.4),
                  child: SizedBox(
                    width: controller!.value.size.width,
                    height: controller.value.size.height,
                    child: VideoPlayer(controller),
                  ),
                ),
              )
            else if (previewUri != null &&
                previewUri.scheme == 'https' &&
                previewUri.hasAuthority)
              Image.network(
                previewUri.toString(),
                height: widget.height,
                width: double.infinity,
                fit: BoxFit.cover,
                alignment: const Alignment(0, -0.4),
                errorBuilder: (_, _, _) =>
                    ColoredBox(color: context.palette.cardRelief),
              )
            else
              ColoredBox(color: context.palette.cardRelief),
            if (_error != null)
              _UnavailablePostMedia(
                message: areneErrorMessage(_error!),
                height: widget.height,
              )
            else if (_loading)
              const CircularProgressIndicator()
            else
              IconButton.filled(
                tooltip: controller?.value.isPlaying == true
                    ? 'Mettre en pause'
                    : 'Lire la vidéo',
                onPressed: _togglePlayback,
                icon: Icon(
                  controller?.value.isPlaying == true
                      ? Icons.pause
                      : Icons.play_arrow,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PostAvatar extends StatelessWidget {
  const _PostAvatar({
    required this.initial,
    required this.size,
    this.imageUrl,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String initial;
  final double size;
  final String? imageUrl;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: backgroundColor ?? context.palette.cardRelief,
    child: imageUrl == null
        ? Text(
            initial,
            style: TextStyle(color: foregroundColor ?? context.palette.text),
          )
        : ClipOval(
            child: Image.network(
              imageUrl!,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Center(
                child: Text(
                  initial,
                  style: TextStyle(
                    color: foregroundColor ?? context.palette.text,
                  ),
                ),
              ),
            ),
          ),
  );
}

class _UnavailablePostMedia extends StatelessWidget {
  const _UnavailablePostMedia({required this.message, this.height = 156});

  final String message;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    width: double.infinity,
    alignment: Alignment.center,
    padding: const EdgeInsets.all(AreneTokens.space12),
    color: context.palette.cardRelief,
    child: Text(
      areneErrorMessage(message),
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: context.palette.secondaryText),
    ),
  );
}

class _PostAction extends StatelessWidget {
  const _PostAction({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: color ?? context.palette.secondaryText,
      padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space4),
    ),
    icon: Icon(icon, size: AreneTokens.iconSize),
    label: Text(
      label,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelSmall,
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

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
      // Toujours posée sur une photo : texte blanc dans les deux thèmes.
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: Colors.white),
      ),
    ),
  );
}

Future<void> _reportContent(
  BuildContext context,
  WidgetRef ref, {
  required String targetType,
  required String targetId,
}) async {
  final category = await showDialog<String>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Motif du signalement'),
      children: [
        for (final (value, label) in const [
          ('harassment', 'Harcèlement'),
          ('violence_danger', 'Contenu choquant'),
          ('spam_scam', 'Arnaque'),
          ('harassment', 'Se moque du physique'),
          ('hate_discrimination', 'Pays, ethnie ou religion'),
          ('other', 'Autre'),
        ])
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, value),
            child: Text(label),
          ),
      ],
    ),
  );
  if (category == null || !context.mounted) return;
  try {
    await ref
        .read(postRepositoryProvider)
        .reportContent(
          targetType: targetType,
          targetId: targetId,
          category: category,
        );
    if (context.mounted) {
      _showMessage(context, 'Merci, notre équipe va regarder.');
    }
  } on PostRepositoryException catch (error) {
    if (context.mounted) {
      _showMessage(context, areneErrorMessage(error.message));
    }
  }
}

Future<void> _showShare(BuildContext context, Post post) async {
  try {
    await SharePlus.instance.share(ShareParams(text: buildPostShareText(post)));
  } on PlatformException {
    if (context.mounted) {
      _showMessage(context, 'Impossible d’ouvrir le partage. Réessaie.');
    }
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(areneErrorMessage(message))));
}

String _timeAgo(DateTime value) {
  final difference = DateTime.now().difference(value);
  if (difference.isNegative || difference.inMinutes == 0) {
    return 'à l’instant';
  }
  if (difference.inMinutes < 60) {
    return 'il y a ${difference.inMinutes} min';
  }
  if (difference.inHours < 24) {
    return 'il y a ${difference.inHours} h';
  }
  if (difference.inDays == 1) return 'hier';
  const months = [
    'janv',
    'févr',
    'mars',
    'avr',
    'mai',
    'juin',
    'juil',
    'août',
    'sept',
    'oct',
    'nov',
    'déc',
  ];
  return '${value.day} ${months[value.month - 1]}.';
}

// Nombres abrégés à la française (« 2,4 k ») : une seule règle pour toute l'application.
String _compact(int value) => formatCompact(value);

String? _postKindDescription(PostKind kind) => switch (kind) {
  PostKind.normal => null,
  PostKind.avatarUpdate => 'a changé sa photo de profil',
  PostKind.coverUpdate => 'a changé sa photo de couverture',
};

String buildPostShareText(Post post) {
  final body = post.description.trim();
  if (body.isEmpty) return '${post.creatorName} sur Arène';
  final excerpt = body.characters.take(100).toString();
  final suffix = body.characters.length > 100 ? '…' : '';
  return '${post.creatorName} sur Arène : « $excerpt$suffix »';
}
