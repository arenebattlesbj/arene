import '../../../core/design/arene_palette.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../../../core/design/arene_colors.dart';
import '../../../core/design/tokens.dart';
import '../../../core/network/api_failure.dart';
import '../../../core/widgets/creator_emblem.dart';
import '../../../core/widgets/neon_button.dart';
import '../data/post_repository.dart';
import '../domain/post.dart';
import 'post_providers.dart';

class StoriesStrip extends ConsumerStatefulWidget {
  const StoriesStrip({super.key});

  @override
  ConsumerState<StoriesStrip> createState() => _StoriesStripState();
}

class _StoriesStripState extends ConsumerState<StoriesStrip> {
  var _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadStories();
  }

  Future<void> _loadStories() async {
    try {
      await ref.read(postRepositoryProvider).loadStories();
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
    final stories = ref
        .watch(postRepositoryProvider)
        .stories
        .where((story) => !story.isMine)
        .toList(growable: false);
    if (_loading) {
      return const SizedBox(
        height: 110,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null) {
      return _UnavailablePostMedia(message: 'Stories indisponibles : $_error');
    }
    return SizedBox(
      height: 110,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AreneTokens.space8),
        scrollDirection: Axis.horizontal,
        itemCount: stories.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: AreneTokens.space8),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _StoryTile(
              id: 'my-story',
              name: 'Mon story',
              initial: '+',
              isMine: true,
              isViewed: true,
              onTap: _createStory,
            );
          }
          final story = stories[index - 1];
          return SizedBox(
            child: _StoryTile(
              id: story.id,
              name: story.creatorName,
              initial: story.initial,
              isMine: false,
              isViewed: story.isViewed,
              media: story.mediaAssets.isEmpty ? null : story.mediaAssets.first,
              onTap: () async {
                await context.push('/stories/${story.id}');
                if (mounted) await _loadStories();
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _createStory() async {
    try {
      final file = await ImagePicker().pickMedia();
      if (file == null || !mounted) return;
      final repository = ref.read(postRepositoryProvider);
      final uploaded = await repository.uploadMedia(file);
      if (!mounted) return;
      if (uploaded.status != 'ready') {
        _showMessage(
          context,
          'Média envoyé au traitement (${uploaded.status}). La story n’a pas encore été publiée.',
        );
        return;
      }
      final story = await repository.createStory(
        mediaIds: [uploaded.id],
        visibility: PostVisibility.everyone,
      );
      if (!mounted) return;
      _showMessage(
        context,
        story.status == 'published'
            ? 'Story publiée.'
            : 'Story envoyée à la modération.',
      );
      await _loadStories();
    } on PostRepositoryException catch (error) {
      if (mounted) _showMessage(context, areneErrorMessage(error.message));
    } on PlatformException catch (error) {
      if (mounted) {
        _showMessage(
          context,
          areneErrorMessage(error.message ?? 'Impossible d’ouvrir les médias.'),
        );
      }
    }
  }
}

class _StoryTile extends StatelessWidget {
  const _StoryTile({
    required this.id,
    required this.name,
    required this.initial,
    required this.isMine,
    required this.isViewed,
    required this.onTap,
    this.media,
  });

  final String id;
  final String name;
  final String initial;
  final bool isMine;
  final bool isViewed;
  final VoidCallback onTap;
  final PostMedia? media;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 68,
    child: InkWell(
      key: ValueKey('story-$id'),
      borderRadius: BorderRadius.circular(AreneTokens.radiusCard),
      onTap: onTap,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isViewed && !isMine
                      ? context.palette.secondaryText
                      : AreneColors.action,
                  boxShadow: isViewed
                      ? null
                      : [
                          BoxShadow(
                            color: AreneColors.action.withValues(alpha: .35),
                            blurRadius: AreneTokens.space8,
                          ),
                        ],
                ),
                child: CircleAvatar(
                  radius: 27,
                  backgroundColor: context.palette.cardRelief,
                  backgroundImage: media?.imageUrl == null
                      ? null
                      : NetworkImage(media!.imageUrl!),
                  child: media?.imageUrl == null
                      ? Text(
                          initial,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: context.palette.text),
                        )
                      : null,
                ),
              ),
              if (isMine)
                const Positioned(
                  right: 0,
                  bottom: 0,
                  child: CircleAvatar(
                    radius: 10,
                    backgroundColor: AreneColors.action,
                    child: Icon(Icons.add, size: 15),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AreneTokens.space4),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    ),
  );
}

class PublicationCard extends ConsumerStatefulWidget {
  const PublicationCard({super.key, required this.post});

  final Post post;

  @override
  ConsumerState<PublicationCard> createState() => _PublicationCardState();
}

class _PublicationCardState extends ConsumerState<PublicationCard> {
  late Post _post;
  var _busy = false;

  @override
  void initState() {
    super.initState();
    _post = widget.post;
    ref.read(postRepositoryProvider).ensurePost(_post);
  }

  void _refresh() {
    final post = ref.read(postRepositoryProvider).findPost(_post.id);
    if (post != null && mounted) setState(() => _post = post);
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

  void _openCreator() {
    if (_post.creatorId == 'you') {
      context.push('/profil');
    } else {
      context.push('/createur/${_post.creatorId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.read(postRepositoryProvider);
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
                  onTap: _openCreator,
                  borderRadius: BorderRadius.circular(AreneTokens.radiusPill),
                  child: _PostAvatar(initial: _post.initial, size: 42),
                ),
                const SizedBox(width: AreneTokens.space8),
                Expanded(
                  child: InkWell(
                    onTap: _openCreator,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                _post.creatorName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                            ),
                            if (_post.creatorVerified) ...[
                              const SizedBox(width: AreneTokens.space4),
                              const CreatorEmblem(rank: CreatorRank.creator),
                            ],
                          ],
                        ),
                        Text(
                          _timeAgo(_post.createdAt),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(color: context.palette.secondaryText),
                        ),
                      ],
                    ),
                  ),
                ),
                if (!_post.isFollowing)
                  Text(
                    'Suivi indisponible',
                    style: TextStyle(color: context.palette.secondaryText),
                  ),
                PopupMenuButton<String>(
                  tooltip: 'Plus d’actions',
                  onSelected: (action) => _postAction(
                    context,
                    action,
                    targetId: _post.id,
                    ref: ref,
                  ),
                  itemBuilder: (context) => [
                    if (_post.isCreator)
                      const PopupMenuItem(
                        value: 'challenge',
                        child: Text('Défier'),
                      ),
                    const PopupMenuItem(
                      value: 'report',
                      child: Text('Signaler'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (_post.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space12,
              ),
              child: Text(
                _post.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          const SizedBox(height: AreneTokens.space8),
          InkWell(
            onTap: () => context.push('/publication/${_post.id}', extra: _post),
            child: _PostMedia(
              initial: _post.initial,
              height: 236,
              asset: _post.mediaAssets.isEmpty ? null : _post.mediaAssets.first,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AreneTokens.space8),
            child: Row(
              children: [
                Expanded(
                  child: _PostAction(
                    icon: _post.isLiked
                        ? Icons.favorite
                        : Icons.favorite_border,
                    label: _compact(_post.likeCount),
                    color: _post.isLiked
                        ? AreneColors.error
                        : context.palette.secondaryText,
                    onPressed: _busy
                        ? null
                        : () => _perform(() async {
                            await repository.toggleLike(_post.id);
                          }),
                  ),
                ),
                Expanded(
                  child: _PostAction(
                    icon: Icons.mode_comment_outlined,
                    label: _compact(_post.commentCount),
                    onPressed: () =>
                        context.push('/publication/${_post.id}', extra: _post),
                  ),
                ),
                Expanded(
                  child: _PostAction(
                    icon: Icons.share_outlined,
                    label: 'Partager',
                    onPressed: () => _showShare(context),
                  ),
                ),
              ],
            ),
          ),
          if (_post.isCreator)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AreneTokens.space12,
                0,
                AreneTokens.space12,
                AreneTokens.space12,
              ),
              child: OutlineNeonButton(
                label: 'Rejoindre sa tribu',
                onPressed: () => _showMessage(
                  context,
                  'Rejoindre une tribu n’est pas encore disponible.',
                ),
              ),
            ),
        ],
      ),
    );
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
    final repository = ref.read(postRepositoryProvider);
    final comments = repository.commentsFor(post.id);
    return Scaffold(
      backgroundColor: context.palette.background,
      appBar: AppBar(
        title: const Text('Publication'),
        leading: IconButton(
          tooltip: 'Retour',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back),
        ),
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
                      SizedBox(
                        height: 330,
                        child: PageView.builder(
                          itemCount: post.mediaCount,
                          onPageChanged: (index) =>
                              setState(() => _mediaIndex = index),
                          itemBuilder: (context, index) => _PostMedia(
                            initial: post.media.isEmpty
                                ? post.initial
                                : post.media[index],
                            height: 330,
                            squareCorners: true,
                            asset: post.mediaAssets.isEmpty
                                ? null
                                : post.mediaAssets[index],
                          ),
                        ),
                      ),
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
                          onPressed: () => _showShare(context),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _PostAvatar(initial: post.initial, size: 36),
                          const SizedBox(width: AreneTokens.space8),
                          Text(
                            post.creatorName,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          if (post.creatorVerified) ...[
                            const SizedBox(width: AreneTokens.space4),
                            const CreatorEmblem(rank: CreatorRank.creator),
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
                      const SizedBox(height: AreneTokens.space8),
                      Text(post.description),
                      const SizedBox(height: AreneTokens.space4),
                      Text(
                        post.tags.map((tag) => '#$tag').join(' '),
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AreneColors.action),
                      ),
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
                            comment: comment,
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
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('post-comment-input'),
                      controller: _commentController,
                      focusNode: _commentFocusNode,
                      enabled: !_busy,
                      decoration: const InputDecoration(
                        hintText: 'Écrire un commentaire…',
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
      await ref.read(postRepositoryProvider).addComment(post.id, text);
      _commentController.clear();
      await ref.read(postRepositoryProvider).loadComments(post.id);
    });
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
  String? _error;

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
  Widget build(BuildContext context) {
    if (_loading || _stories.isEmpty) {
      return Scaffold(
        backgroundColor: context.palette.background,
        body: Center(
          child: _loading
              ? const CircularProgressIndicator()
              : Text(
                  areneErrorMessage(
                    _error ?? 'Cette story est introuvable ou expirée.',
                  ),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
        ),
      );
    }
    final frame = _story.frames[_frameIndex];
    final asset = _story.mediaAssets.isEmpty
        ? null
        : _story.mediaAssets[_frameIndex];
    return Scaffold(
      backgroundColor: context.palette.background,
      body: GestureDetector(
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
    } on PostRepositoryException catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = areneErrorMessage(error.message);
        });
      }
    }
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
  const PostComposerPage({super.key});

  @override
  ConsumerState<PostComposerPage> createState() => _PostComposerPageState();
}

class _PostComposerPageState extends ConsumerState<PostComposerPage> {
  final _description = TextEditingController();
  final _picker = ImagePicker();
  final _selectedFiles = <XFile>[];
  final _uploadedIds = <String>[];
  var _kind = PostMediaKind.photo;
  var _visibility = PostVisibility.everyone;
  var _multiple = false;
  var _publishing = false;
  String? _error;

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
        title: const Text('Créer une publication'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AreneTokens.space8,
                vertical: AreneTokens.space4,
              ),
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Publication'),
                    selected: true,
                    onSelected: (_) {},
                    selectedColor: context.palette.activeTabBackground,
                    backgroundColor: context.palette.card,
                    labelStyle: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: context.palette.activeTabForeground),
                    side: BorderSide(
                      color: context.palette.activeTabBackground,
                    ),
                  ),
                  const SizedBox(width: AreneTokens.space6),
                  ChoiceChip(
                    label: const Text('Duel'),
                    selected: false,
                    onSelected: (_) => context.go('/duels'),
                    selectedColor: context.palette.activeTabBackground,
                    backgroundColor: context.palette.card,
                    labelStyle: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: context.palette.secondaryText),
                    side: BorderSide(color: context.palette.line),
                  ),
                  const SizedBox(width: AreneTokens.space6),
                  ChoiceChip(
                    label: const Text('Répondre à un défi'),
                    selected: false,
                    onSelected: (_) => context.go('/defis'),
                    selectedColor: context.palette.activeTabBackground,
                    backgroundColor: context.palette.card,
                    labelStyle: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: context.palette.secondaryText),
                    side: BorderSide(color: context.palette.line),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AreneTokens.space12),
              child: Row(
                children: [
                  for (final kind in PostMediaKind.values)
                    Expanded(
                      child: ChoiceChip(
                        label: Text(_mediaKindLabel(kind)),
                        selected: _kind == kind,
                        selectedColor: context.palette.activeTabBackground,
                        backgroundColor: context.palette.card,
                        labelStyle: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: _kind == kind
                                  ? context.palette.activeTabForeground
                                  : context.palette.secondaryText,
                            ),
                        side: BorderSide(
                          color: _kind == kind
                              ? context.palette.activeTabBackground
                              : context.palette.line,
                        ),
                        onSelected: (_) => setState(() {
                          _kind = kind;
                          _multiple = false;
                          _selectedFiles.clear();
                          _uploadedIds.clear();
                        }),
                      ),
                    ),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Plusieurs'),
                      selected: _multiple,
                      selectedColor: context.palette.activeTabBackground,
                      backgroundColor: context.palette.card,
                      labelStyle: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(
                            color: _multiple
                                ? context.palette.activeTabForeground
                                : context.palette.secondaryText,
                          ),
                      side: BorderSide(
                        color: _multiple
                            ? context.palette.activeTabBackground
                            : context.palette.line,
                      ),
                      onSelected: (_) => setState(() {
                        _kind = PostMediaKind.photo;
                        _multiple = true;
                        _selectedFiles.clear();
                        _uploadedIds.clear();
                      }),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AreneTokens.space16,
                ),
                children: [
                  TextField(
                    key: const ValueKey('post-composer-text'),
                    controller: _description,
                    maxLength: 500,
                    maxLines: 4,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Qu’est-ce que tu veux partager ?',
                    ),
                  ),
                  if (hasMedia)
                    Padding(
                      padding: const EdgeInsets.only(
                        top: AreneTokens.space8,
                        bottom: AreneTokens.space8,
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AreneTokens.space12),
                        decoration: BoxDecoration(
                          color: context.palette.card,
                          borderRadius: BorderRadius.circular(
                            AreneTokens.radiusSmall,
                          ),
                          border: Border.all(color: context.palette.line),
                        ),
                        child: Text(
                          '${_selectedFiles.length} média${_selectedFiles.length > 1 ? 's' : ''} sélectionné${_selectedFiles.length > 1 ? 's' : ''}',
                        ),
                      ),
                    ),
                  OutlinedButton.icon(
                    onPressed: _publishing ? null : _pickMedia,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(
                      hasMedia ? 'Changer le média' : 'Choisir un média',
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'L’ajout de position n’est pas encore disponible.',
                      style: TextStyle(color: context.palette.secondaryText),
                    ),
                  ),
                  const SizedBox(height: AreneTokens.space12),
                  if (_error != null)
                    Text(
                      areneErrorMessage(_error!),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AreneColors.error),
                    ),
                  Text(
                    'Qui peut voir cette publication ?',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  DropdownButtonFormField<PostVisibility>(
                    initialValue: _visibility,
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
                    onChanged: (value) {
                      if (value != null) setState(() => _visibility = value);
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AreneTokens.space16),
              child: NeonButton(
                label: _publishing ? 'Envoi en cours…' : 'Publier',
                onPressed: canPublish && !_publishing ? _publish : null,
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
      setState(() {
        _selectedFiles
          ..clear()
          ..addAll(selected.take(10));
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
    }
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
        final uploaded = await repository.uploadMedia(
          _selectedFiles[_uploadedIds.length],
        );
        _uploadedIds.add(uploaded.id);
        if (uploaded.status != 'ready') {
          throw PostRepositoryException(
            'Média transmis au traitement (${uploaded.status}). La publication n’a pas été envoyée. Réessaie pour vérifier son état.',
          );
        }
      }
      for (final mediaId in _uploadedIds) {
        final uploaded = await repository.refreshMedia(mediaId);
        if (uploaded.status != 'ready') {
          final reason = uploaded.rejectionReason;
          throw PostRepositoryException(
            uploaded.status == 'rejected'
                ? 'Média refusé${reason == null ? '.' : ' : $reason'}'
                : 'Média en cours de traitement (${uploaded.status}). La publication n’a pas été envoyée.',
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
            ? 'Publication publiée.'
            : 'Publication reçue et en attente de modération.',
      );
      context.pop();
    } on PostRepositoryException catch (error) {
      if (mounted) setState(() => _error = areneErrorMessage(error.message));
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }
}

class _CommentTile extends ConsumerWidget {
  const _CommentTile({super.key, required this.comment});

  final PostComment comment;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.only(bottom: AreneTokens.space12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _PostAvatar(initial: comment.initial, size: 36),
        const SizedBox(width: AreneTokens.space8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    comment.author,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(width: AreneTokens.space8),
                  Text(
                    comment.createdAt,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: context.palette.secondaryText),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    tooltip: 'Actions sur le commentaire',
                    onSelected: (value) => _reportContent(
                      context,
                      ref,
                      targetType: 'comment',
                      targetId: comment.id,
                    ),
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'report', child: Text('Signaler')),
                    ],
                  ),
                ],
              ),
              Text(comment.text),
              Row(
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 16,
                    color: context.palette.secondaryText,
                  ),
                  const SizedBox(width: AreneTokens.space4),
                  Text('${comment.likes}'),
                  TextButton(
                    onPressed: () => _showMessage(
                      context,
                      'La réponse libre sera bientôt disponible.',
                    ),
                    child: const Text('Répondre'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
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

class _PostNetworkVideo extends StatefulWidget {
  const _PostNetworkVideo({
    required this.url,
    required this.height,
    required this.borderRadius,
  });

  final String url;
  final double height;
  final BorderRadius borderRadius;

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
                  child: SizedBox(
                    width: controller!.value.size.width,
                    height: controller.value.size.height,
                    child: VideoPlayer(controller),
                  ),
                ),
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
  const _PostAvatar({required this.initial, required this.size});

  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: size / 2,
    backgroundColor: context.palette.cardRelief,
    child: Text(initial),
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
      child: Text(label),
    ),
  );
}

Future<void> _postAction(
  BuildContext context,
  String action, {
  required String targetId,
  required WidgetRef ref,
}) async {
  if (action == 'challenge') context.go('/duels');
  if (action == 'report') {
    await _reportContent(context, ref, targetType: 'post', targetId: targetId);
  }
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
          ('hate_discrimination', 'Haine ou discrimination'),
          ('violence_danger', 'Violence ou danger'),
          ('sexual_content', 'Contenu sexuel'),
          ('spam_scam', 'Spam ou fraude'),
          ('impersonation', 'Usurpation'),
          ('intellectual_property', 'Droits d’auteur'),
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
      _showMessage(context, 'Signalement envoyé à la modération.');
    }
  } on PostRepositoryException catch (error) {
    if (context.mounted) {
      _showMessage(context, areneErrorMessage(error.message));
    }
  }
}

Future<void> _showShare(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: context.palette.card,
  builder: (context) => SafeArea(
    child: Wrap(
      children: [
        ListTile(
          leading: const Icon(Icons.chat_outlined),
          title: const Text('Partager sur WhatsApp'),
          onTap: () {
            Navigator.pop(context);
            _showMessage(
              context,
              'Le partage WhatsApp sera bientôt disponible.',
            );
          },
        ),
        ListTile(
          leading: const Icon(Icons.link),
          title: const Text('Copier le lien'),
          onTap: () {
            Navigator.pop(context);
            _showMessage(
              context,
              'Partage indisponible : aucun lien n’a été copié.',
            );
          },
        ),
      ],
    ),
  ),
);

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(areneErrorMessage(message))));
}

String _mediaKindLabel(PostMediaKind kind) =>
    kind == PostMediaKind.photo ? 'Photo' : 'Vidéo';

String _timeAgo(DateTime value) => '2 h';

String _compact(int value) => value >= 1000
    ? '${(value / 1000).toStringAsFixed(value % 1000 == 0 ? 0 : 1)} K'
    : value.toString();
