import '../domain/post.dart';
import 'post_repository.dart';

import 'package:image_picker/image_picker.dart';

class FakePostRepository extends PostRepository {
  FakePostRepository({this.myAvatarUrlOverride});

  final String? myAvatarUrlOverride;

  final Map<String, Post> _posts = {
    'maya-1': Post(
      id: 'maya-1',
      creatorId: 'maya',
      creatorName: 'MayaStyle',
      initial: 'M',
      description: 'J’adore ce look ! Qu’en pensez-vous ?',
      media: const ['M', 'A', 'S'],
      likeCount: 2418,
      commentCount: 312,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      creatorVerified: true,
      isFollowing: false,
    ),
    'nova-1': Post(
      id: 'nova-1',
      creatorId: 'nova',
      creatorName: 'Nova',
      initial: 'N',
      description: 'Ce n’est pas encore fini, on prépare du lourd !',
      media: const ['N'],
      likeCount: 128,
      commentCount: 24,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      creatorVerified: false,
      isFollowing: true,
    ),
    'user-1': Post(
      id: 'user-1',
      creatorId: 'you',
      creatorName: 'Toi',
      initial: 'T',
      description: 'Une belle journée à Cotonou.',
      media: const ['T'],
      likeCount: 16,
      commentCount: 3,
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      isMine: true,
    ),
  };

  final Map<String, List<PostComment>> _comments = {
    'user-1': [
      const PostComment(
        id: 'comment-user-1',
        author: 'Koffi_Style',
        initial: 'K',
        text: 'Belle publication !',
        createdAt: '10 min',
        replyCount: 2,
        likeCount: 12,
        likedByPostAuthor: true,
        pinned: true,
      ),
      const PostComment(
        id: 'comment-user-2',
        author: 'Yasmine',
        initial: 'Y',
        text: 'Très belle journée !',
        createdAt: '6 min',
        likeCount: 3,
      ),
    ],
    'maya-1': [
      const PostComment(
        id: 'comment-1',
        author: 'Lina_Off',
        initial: 'L',
        text: 'Trop belle ! Tu inspires vraiment',
        createdAt: '1 h',
        replyCount: 2,
        likeCount: 28,
      ),
      const PostComment(
        id: 'comment-2',
        author: 'Koffi_Style',
        initial: 'K',
        text: 'J’adore ce look ! Le style africain est unique.',
        createdAt: '50 min',
        likeCount: 17,
      ),
      const PostComment(
        id: 'comment-3',
        author: 'Aïcha_Danse',
        initial: 'A',
        text: 'Tu es incroyable ! Continue comme ça',
        createdAt: '32 min',
        likeCount: 12,
        likedByMe: true,
      ),
    ],
  };

  final Map<String, CreatorStory> _stories = {
    'mine': CreatorStory(
      id: 'mine',
      creatorName: 'Mon story',
      initial: 'M',
      frames: const ['M'],
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
      isViewed: true,
      isMine: true,
    ),
    'maya-story': CreatorStory(
      id: 'maya-story',
      creatorName: 'MayaStyle',
      initial: 'M',
      frames: const ['M', 'A', 'Y'],
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
    ),
    'yasmine-story': CreatorStory(
      id: 'yasmine-story',
      creatorName: 'Yasmine',
      initial: 'Y',
      frames: const ['Y'],
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
    ),
    'sarah-story': CreatorStory(
      id: 'sarah-story',
      creatorName: 'Sarah',
      initial: 'S',
      frames: const ['S', 'A'],
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
      isViewed: true,
    ),
    'tribu-story': CreatorStory(
      id: 'tribu-story',
      creatorName: 'Tribu Zenith',
      initial: 'Z',
      frames: const ['Z'],
      expiresAt: DateTime.now().add(const Duration(hours: 24)),
    ),
  };

  @override
  List<Post> get posts => List.unmodifiable(_posts.values);

  @override
  List<CreatorStory> get stories => List.unmodifiable(
    _stories.values.where((story) => story.expiresAt.isAfter(DateTime.now())),
  );

  @override
  String? get myAvatarUrl => myAvatarUrlOverride ?? _stories['mine']?.avatarUrl;

  @override
  List<Post> get savedPosts =>
      List.unmodifiable(_posts.values.where((post) => post.isSaved));

  @override
  List<PostComment> commentsFor(String postId) =>
      List.unmodifiable(_comments[postId] ?? const []);

  final Map<String, List<PostComment>> _replies = {
    'maya-1:comment-1': [
      const PostComment(
        id: 'maya-reply-1',
        author: 'MayaStyle',
        initial: 'M',
        text: 'Merci beaucoup !',
        createdAt: '55 min',
        parentId: 'comment-1',
        likedByPostAuthor: true,
      ),
      const PostComment(
        id: 'maya-reply-2',
        author: 'Orion',
        initial: 'O',
        text: 'Cette tenue est magnifique.',
        createdAt: '52 min',
        parentId: 'comment-1',
      ),
    ],
    'user-1:comment-user-1': [
      const PostComment(
        id: 'reply-user-1',
        author: 'Toi',
        initial: 'T',
        text: 'Merci beaucoup !',
        createdAt: '8 min',
        parentId: 'comment-user-1',
      ),
      const PostComment(
        id: 'reply-user-2',
        author: 'Orion',
        initial: 'O',
        text: 'Elle est superbe.',
        createdAt: '5 min',
        parentId: 'comment-user-1',
      ),
    ],
  };
  final Set<String> _loadedReplies = {};

  String _replyKey(String postId, String commentId) => '$postId:$commentId';

  @override
  List<PostComment> repliesFor(String postId, String commentId) =>
      List.unmodifiable(_replies[_replyKey(postId, commentId)] ?? const []);

  @override
  bool hasLoadedReplies(String postId, String commentId) =>
      _loadedReplies.contains(_replyKey(postId, commentId));

  @override
  bool hasMoreReplies(String postId, String commentId) => false;

  @override
  bool hasMoreComments(String postId) => false;

  @override
  Post? findPost(String id) => _posts[id];

  @override
  Post cacheFeedPost(Map<String, Object?> data) {
    final id = data['id'];
    final existing = id is String ? _posts[id] : null;
    if (existing != null) return existing;
    final creatorId = data['ownerId'];
    final creatorName = data['ownerName'];
    final description = data['body'];
    final createdAt = data['createdAt'];
    final media = data['media'];
    final visibility = data['visibility'];
    if (id is! String ||
        creatorId is! String ||
        creatorName is! String ||
        creatorName.trim().isEmpty ||
        (description != null && description is! String) ||
        createdAt is! String ||
        DateTime.tryParse(createdAt) == null ||
        media is! List<Object?> ||
        data['ownerFollowed'] is! bool ||
        data['ownerVerified'] is! bool ||
        data['isMine'] is! bool ||
        data['liked'] is! bool ||
        data['saved'] is! bool ||
        data['likeCount'] is! int ||
        data['commentCount'] is! int ||
        !const {'public', 'followers'}.contains(visibility)) {
      throw const PostRepositoryException(
        'Cette publication ne peut pas être chargée.',
      );
    }
    final name = creatorName.trim();
    final post = Post(
      id: id,
      creatorId: creatorId,
      creatorName: name,
      initial: String.fromCharCode(name.runes.first).toUpperCase(),
      description: description as String? ?? '',
      media: List.filled(media.length, ''),
      likeCount: data['likeCount'] as int,
      commentCount: data['commentCount'] as int,
      createdAt: DateTime.parse(createdAt),
      creatorVerified: data['ownerVerified'] as bool,
      isMine: data['isMine'] as bool,
      isFollowing: data['ownerFollowed'] as bool,
      isLiked: data['liked'] as bool,
      isSaved: data['saved'] as bool,
      visibility: visibility == 'public'
          ? PostVisibility.everyone
          : PostVisibility.followers,
    );
    _posts[id] = post;
    return post;
  }

  @override
  Future<void> loadPosts() async {}

  @override
  Future<Post> loadPost(String id) async {
    final post = _posts[id];
    if (post == null) {
      throw const PostRepositoryException('Cette publication est introuvable.');
    }
    return post;
  }

  @override
  Future<void> loadSavedPosts() async {}

  @override
  Future<void> loadStories({bool followingOnly = false}) async {}

  @override
  Future<CreatorStory> loadStory(String id) async {
    final story = _stories[id];
    if (story == null) {
      throw PostRepositoryException('Cette story est introuvable ou expirée.');
    }
    return story;
  }

  @override
  Future<void> loadComments(String postId) async {}

  @override
  Future<void> loadMoreComments(String postId) async {}

  @override
  Future<void> loadReplies(String postId, String commentId) async {
    _loadedReplies.add(_replyKey(postId, commentId));
    _replies.putIfAbsent(_replyKey(postId, commentId), () => []);
    notifyListeners();
  }

  @override
  Future<void> loadMoreReplies(String postId, String commentId) async {}

  @override
  void ensurePost(Post post) {
    _posts.putIfAbsent(post.id, () => post);
  }

  @override
  Future<bool> toggleLike(String id) async {
    final post = _requirePost(id);
    final liked = !post.isLiked;
    _posts[id] = post.copyWith(
      isLiked: liked,
      likeCount: post.likeCount + (liked ? 1 : -1),
    );
    notifyListeners();
    return liked;
  }

  @override
  Future<bool> toggleFollow(String id) async {
    final post = _requirePost(id);
    if (post.isMine) {
      throw const PostRepositoryException(
        'Tu ne peux pas suivre ton propre profil.',
      );
    }
    final following = !post.isFollowing;
    for (final item
        in _posts.values
            .where((item) => item.creatorId == post.creatorId)
            .toList(growable: false)) {
      _posts[item.id] = item.copyWith(isFollowing: following);
    }
    notifyListeners();
    return following;
  }

  @override
  Future<bool> toggleSaved(String id) async {
    final post = _requirePost(id);
    final saved = !post.isSaved;
    _posts[id] = post.copyWith(isSaved: saved);
    notifyListeners();
    return saved;
  }

  @override
  Future<void> deletePost(String id) async {
    _posts.remove(id);
    notifyListeners();
  }

  @override
  Future<void> deleteComment(String postId, String commentId) async {
    final comments = _comments[postId];
    if (comments == null) return;
    var wasPublished = false;
    final rootIndex = comments.indexWhere((comment) => comment.id == commentId);
    if (rootIndex != -1) {
      wasPublished = comments[rootIndex].status == 'published';
      comments.removeAt(rootIndex);
    } else {
      for (var index = 0; index < comments.length; index++) {
        final root = comments[index];
        final replies = [...repliesFor(postId, root.id)];
        final replyIndex = replies.indexWhere((reply) => reply.id == commentId);
        if (replyIndex == -1) continue;
        wasPublished = replies[replyIndex].status == 'published';
        replies.removeAt(replyIndex);
        _replies[_replyKey(postId, root.id)] = replies;
        if (wasPublished && root.replyCount > 0) {
          comments[index] = root.copyWith(replyCount: root.replyCount - 1);
        }
        break;
      }
    }
    final post = _requirePost(postId);
    if (rootIndex != -1 && wasPublished && post.commentCount > 0) {
      _posts[postId] = post.copyWith(commentCount: post.commentCount - 1);
    }
    notifyListeners();
  }

  @override
  Future<void> addComment(
    String postId,
    String text, {
    String? parentId,
  }) async {
    final content = text.trim();
    if (content.isEmpty) {
      throw ArgumentError.value(text, 'text', 'Le commentaire est vide.');
    }
    final post = _requirePost(postId);
    final comment = PostComment(
      id: 'comment-${DateTime.now().microsecondsSinceEpoch}',
      author: 'Toi',
      initial: 'T',
      text: content,
      createdAt: 'À l’instant',
      parentId: parentId,
    );
    if (parentId == null) {
      _comments[postId] = [comment, ...commentsFor(postId)];
      _posts[postId] = post.copyWith(commentCount: post.commentCount + 1);
    } else {
      _replies[_replyKey(postId, parentId)] = [
        comment,
        ...repliesFor(postId, parentId),
      ];
      final comments = [...commentsFor(postId)];
      final index = comments.indexWhere((item) => item.id == parentId);
      if (index != -1) {
        comments[index] = comments[index].copyWith(
          replyCount: comments[index].replyCount + 1,
        );
        _comments[postId] = comments;
      }
    }
    notifyListeners();
  }

  @override
  Future<bool> toggleCommentLike(String postId, String commentId) async {
    final comment = _findComment(postId, commentId);
    _replaceComment(
      postId,
      commentId,
      comment.copyWith(
        likedByMe: !comment.likedByMe,
        likeCount: comment.likeCount + (comment.likedByMe ? -1 : 1),
      ),
    );
    notifyListeners();
    return !comment.likedByMe;
  }

  @override
  Future<void> pinComment(String postId, String commentId, bool pinned) async {
    final comments = commentsFor(postId)
        .map(
          (comment) =>
              comment.copyWith(pinned: pinned && comment.id == commentId),
        )
        .toList();
    comments.sort((a, b) => (b.pinned ? 1 : 0).compareTo(a.pinned ? 1 : 0));
    _comments[postId] = comments;
    notifyListeners();
  }

  PostComment _findComment(String postId, String commentId) {
    for (final comment in commentsFor(postId)) {
      if (comment.id == commentId) return comment;
      for (final reply in repliesFor(postId, comment.id)) {
        if (reply.id == commentId) return reply;
      }
    }
    throw const PostRepositoryException('Ce commentaire est introuvable.');
  }

  void _replaceComment(String postId, String commentId, PostComment value) {
    final comments = [...commentsFor(postId)];
    final index = comments.indexWhere((comment) => comment.id == commentId);
    if (index != -1) {
      comments[index] = value;
      _comments[postId] = comments;
      return;
    }
    for (final comment in comments) {
      final replies = [...repliesFor(postId, comment.id)];
      final replyIndex = replies.indexWhere((reply) => reply.id == commentId);
      if (replyIndex != -1) {
        replies[replyIndex] = value;
        _replies[_replyKey(postId, comment.id)] = replies;
        return;
      }
    }
  }

  @override
  Future<void> markStoryViewed(String storyId) async {
    final story = _stories[storyId];
    if (story == null) {
      throw ArgumentError.value(storyId, 'storyId', 'Story introuvable.');
    }
    _stories[storyId] = story.copyWith(isViewed: true);
    notifyListeners();
  }

  @override
  Future<void> reactToStory(String storyId, String reaction) async {}

  @override
  Future<Post> publish({
    required String description,
    required PostVisibility visibility,
    required List<String> mediaIds,
    PostKind kind = PostKind.normal,
  }) async {
    if (description.trim().isEmpty && mediaIds.isEmpty) {
      throw ArgumentError.value(
        description,
        'description',
        'Une publication doit contenir du texte ou un média.',
      );
    }
    final post = Post(
      id: 'post-${DateTime.now().microsecondsSinceEpoch}',
      creatorId: 'you',
      creatorName: 'Toi',
      initial: 'T',
      description: description.trim(),
      media: mediaIds,
      likeCount: 0,
      commentCount: 0,
      createdAt: DateTime.now(),
      isMine: true,
      visibility: visibility,
      kind: kind,
    );
    _posts[post.id] = post;
    notifyListeners();
    return post;
  }

  @override
  Future<CreatorStory> createStory({
    required List<String> mediaIds,
    required PostVisibility visibility,
  }) async {
    throw const PostRepositoryException(
      'Les stories API ne sont pas simulées.',
    );
  }

  @override
  Future<UploadedMedia> uploadMedia(
    XFile file, {
    MediaUploadProgress? onProgress,
  }) async {
    throw const PostRepositoryException(
      'Le téléversement média est indisponible dans ce dépôt de test.',
    );
  }

  @override
  Future<UploadedMedia> refreshMedia(String mediaId) async {
    throw const PostRepositoryException(
      'Le téléversement média est indisponible dans ce dépôt de test.',
    );
  }

  @override
  Future<void> reportContent({
    required String targetType,
    required String targetId,
    required String category,
  }) async {}

  Post _requirePost(String id) {
    final post = _posts[id];
    if (post == null) {
      throw ArgumentError.value(id, 'id', 'Publication introuvable.');
    }
    return post;
  }
}
