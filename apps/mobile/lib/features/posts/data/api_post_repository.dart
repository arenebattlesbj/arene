import 'dart:math';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_failure.dart';
import '../../../core/network/arene_network_client.dart';
import '../domain/post.dart';
import 'post_repository.dart';

class ApiPostRepository extends PostRepository {
  ApiPostRepository(this._clientFuture, {Dio? storageDio})
    : _storageDio = storageDio ?? Dio();

  final Future<AreneNetworkClient> _clientFuture;
  final Dio _storageDio;
  final Map<String, Post> _posts = {};
  final Map<String, CreatorStory> _stories = {};
  final Map<String, List<PostComment>> _comments = {};
  final Map<String, List<PostComment>> _replies = {};
  final Map<String, String?> _replyCursors = {};
  final Map<String, bool> _repliesLoaded = {};
  final Map<String, String> _replyKeys = {};
  final Map<String, String?> _commentCursorsByPost = {};
  String? _myAvatarUrl;
  List<Post> _savedPosts = const [];

  @override
  List<Post> get posts => List.unmodifiable(_posts.values);

  @override
  List<CreatorStory> get stories => List.unmodifiable(_stories.values);

  @override
  String? get myAvatarUrl => _myAvatarUrl;

  @override
  List<Post> get savedPosts => List.unmodifiable(_savedPosts);

  @override
  List<PostComment> commentsFor(String postId) =>
      List.unmodifiable(_comments[postId] ?? const []);

  String _replyKey(String postId, String commentId) =>
      _replyKeys.putIfAbsent(commentId, () => '$postId:$commentId');

  @override
  List<PostComment> repliesFor(String postId, String commentId) =>
      List.unmodifiable(_replies[_replyKey(postId, commentId)] ?? const []);

  @override
  bool hasLoadedReplies(String postId, String commentId) =>
      _repliesLoaded[_replyKey(postId, commentId)] ?? false;

  @override
  bool hasMoreReplies(String postId, String commentId) =>
      _replyCursors[_replyKey(postId, commentId)] != null;

  @override
  bool hasMoreComments(String postId) => _commentCursorsByPost[postId] != null;

  @override
  Post? findPost(String id) => _posts[id];

  /// Réponse du serveur déjà appliquée pour chaque publication du fil.
  final Map<String, Map<String, Object?>> _feedSnapshots = {};

  @override
  Post cacheFeedPost(Map<String, Object?> data) {
    final id = data['id'];
    final cached = id is String ? _posts[id] : null;
    // Même réponse du serveur : on garde la copie locale (un « j'aime » en cours).
    if (cached != null && identical(_feedSnapshots[id], data)) return cached;
    // Nouvelle réponse (fil rechargé) : elle remplace la copie, pour que la photo
    // de profil, les compteurs et les liens des médias soient à jour.
    final post = _post(data);
    _posts[post.id] = post;
    _feedSnapshots[post.id] = data;
    return post;
  }

  static String? _optionalImageUrl(Object? value, String label) {
    if (value == null) return null;
    if (value is! String || value.trim().isEmpty) {
      throw PostRepositoryException('$label est invalide.');
    }
    _secureUrl(value, label);
    return value;
  }

  @override
  Future<void> loadPosts() async {
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.get<Map<String, dynamic>>(
          '/posts',
          queryParameters: const {'limit': 20},
        ),
      ),
    );
    final page = _requiredMap(response, 'La réponse des publications');
    final items = _requiredList(page['items'], 'La liste des publications');
    _posts
      ..clear()
      ..addEntries(
        items.map((item) {
          final post = _post(_requiredMap(item, 'Une publication'));
          return MapEntry(post.id, post);
        }),
      );
    notifyListeners();
  }

  @override
  Future<Post> loadPost(String id) async {
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.get<Map<String, dynamic>>('/posts/$id'),
      ),
    );
    final post = _post(_requiredMap(response, 'La publication'));
    _posts[post.id] = post;
    notifyListeners();
    return post;
  }

  @override
  Future<void> loadSavedPosts() async {
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.get<Map<String, dynamic>>(
          '/posts/saved',
          queryParameters: const {'limit': 20},
        ),
      ),
    );
    final page = _requiredMap(response, 'La réponse des enregistrements');
    _savedPosts = List.unmodifiable(
      _requiredList(
        page['items'],
        'La liste des enregistrements',
      ).map((item) => _post(_requiredMap(item, 'Une publication enregistrée'))),
    );
    notifyListeners();
  }

  @override
  Future<void> loadStories({bool followingOnly = false}) async {
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.get<Map<String, dynamic>>(
          '/stories',
          queryParameters: {'limit': 20, 'followingOnly': followingOnly},
        ),
      ),
    );
    final page = _requiredMap(response, 'La réponse des stories');
    _stories
      ..clear()
      ..addEntries(
        _requiredList(page['items'], 'La liste des stories').map((item) {
          final story = _story(_requiredMap(item, 'Une story'));
          return MapEntry(story.id, story);
        }),
      );
    notifyListeners();
  }

  @override
  Future<CreatorStory> loadStory(String id) async {
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.get<Map<String, dynamic>>('/stories/$id'),
      ),
    );
    final story = _story(_requiredMap(response, 'La story'));
    _stories[story.id] = story;
    notifyListeners();
    return story;
  }

  @override
  Future<void> loadComments(String postId) async {
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.get<Map<String, dynamic>>(
          '/posts/$postId/comments',
          queryParameters: const {'limit': 20},
        ),
      ),
    );
    final page = _requiredMap(response, 'La réponse des commentaires');
    _comments[postId] = List.unmodifiable(
      _requiredList(
        page['items'],
        'La liste des commentaires',
      ).map((item) => _comment(_requiredMap(item, 'Un commentaire'))),
    );
    _commentCursorsByPost[postId] = _optionalCursor(page['nextCursor']);
    notifyListeners();
  }

  @override
  Future<void> loadMoreComments(String postId) async {
    final cursor = _commentCursorsByPost[postId];
    if (cursor == null) return;
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.get<Map<String, dynamic>>(
          '/posts/$postId/comments',
          queryParameters: {'limit': 20, 'cursor': cursor},
        ),
      ),
    );
    final page = _requiredMap(response, 'La suite des commentaires');
    final items = _requiredList(
      page['items'],
      'La liste des commentaires',
    ).map((item) => _comment(_requiredMap(item, 'Un commentaire')));
    _comments[postId] = List.unmodifiable([...commentsFor(postId), ...items]);
    _commentCursorsByPost[postId] = _optionalCursor(page['nextCursor']);
    notifyListeners();
  }

  @override
  Future<void> loadReplies(String postId, String commentId) async {
    final key = _replyKey(postId, commentId);
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.get<Map<String, dynamic>>(
          '/posts/comments/$commentId/replies',
          queryParameters: const {'limit': 20},
        ),
      ),
    );
    final page = _requiredMap(response, 'La réponse des réponses');
    _replies[key] = List.unmodifiable(
      _requiredList(
        page['items'],
        'La liste des réponses',
      ).map((item) => _comment(_requiredMap(item, 'Une réponse'))),
    );
    _replyCursors[key] = _optionalCursor(page['nextCursor']);
    _repliesLoaded[key] = true;
    notifyListeners();
  }

  @override
  Future<void> loadMoreReplies(String postId, String commentId) async {
    final key = _replyKey(postId, commentId);
    final cursor = _replyCursors[key];
    if (cursor == null) return;
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.get<Map<String, dynamic>>(
          '/posts/comments/$commentId/replies',
          queryParameters: {'limit': 20, 'cursor': cursor},
        ),
      ),
    );
    final page = _requiredMap(response, 'La suite des réponses');
    final items = _requiredList(
      page['items'],
      'La liste des réponses',
    ).map((item) => _comment(_requiredMap(item, 'Une réponse')));
    _replies[key] = List.unmodifiable([
      ...repliesFor(postId, commentId),
      ...items,
    ]);
    _replyCursors[key] = _optionalCursor(page['nextCursor']);
    notifyListeners();
  }

  PostComment _comment(Map<String, Object?> data) {
    final author = _string(data['authorName'], 'L’auteur du commentaire');
    final status = data['status'];
    final isMine = data['isMine'];
    if (!const {'published', 'pending_moderation'}.contains(status) ||
        isMine is! bool ||
        (status == 'pending_moderation' && !isMine)) {
      throw const PostRepositoryException(
        'Le statut du commentaire est invalide.',
      );
    }
    return PostComment(
      id: _string(data['id'], 'L’identifiant du commentaire'),
      author: author,
      initial: String.fromCharCode(author.runes.first).toUpperCase(),
      text: _string(data['body'], 'Le texte du commentaire'),
      createdAt: _timeAgo(_date(data['createdAt'], 'La date du commentaire')),
      isMine: isMine,
      status: status as String,
      avatarUrl: _optionalImageUrl(
        data['avatarUrl'],
        'L’avatar du commentaire',
      ),
      parentId: data['parentId'] == null
          ? null
          : _string(data['parentId'], 'Le commentaire d’origine'),
      replyCount:
          _optionalInt(data['replyCount'], 'Le nombre de réponses') ?? 0,
      likeCount: _optionalInt(data['likeCount'], 'Le nombre de J’aime') ?? 0,
      likedByMe:
          _optionalBool(data['likedByMe'], 'Le J’aime du commentaire') ?? false,
      likedByPostAuthor:
          _optionalBool(data['likedByPostAuthor'], 'Le J’aime de l’auteur') ??
          false,
      pinned:
          _optionalBool(data['pinned'], 'L’épinglage du commentaire') ?? false,
    );
  }

  static String? _optionalCursor(Object? value) {
    if (value == null) return null;
    if (value is! String || value.trim().isEmpty) {
      throw const PostRepositoryException(
        'Le curseur des commentaires est invalide.',
      );
    }
    return value;
  }

  static int? _optionalInt(Object? value, String label) {
    if (value == null) return null;
    if (value is! int || value < 0) {
      throw PostRepositoryException('$label est invalide.');
    }
    return value;
  }

  static bool? _optionalBool(Object? value, String label) {
    if (value == null) return null;
    if (value is! bool) throw PostRepositoryException('$label est invalide.');
    return value;
  }

  @override
  void ensurePost(Post post) {
    _posts.putIfAbsent(post.id, () => post);
  }

  @override
  Future<bool> toggleLike(String id) async {
    final current = _posts[id];
    if (current == null) {
      throw const PostRepositoryException('Cette publication est introuvable.');
    }
    final liked = !current.isLiked;
    final optimistic = current.copyWith(
      isLiked: liked,
      likeCount: current.likeCount + (liked ? 1 : -1),
    );
    _posts[id] = optimistic;
    notifyListeners();
    try {
      final response = await _request(
        () => _clientFuture.then(
          (client) => liked
              ? client.dio.post<Map<String, dynamic>>('/posts/$id/like')
              : client.dio.delete<Map<String, dynamic>>('/posts/$id/like'),
        ),
      );
      final data = _requiredMap(response, 'La confirmation du J’aime');
      if (data['postId'] != id ||
          data['liked'] is! bool ||
          data['likeCount'] is! int) {
        throw const PostRepositoryException(
          'La confirmation du J’aime est invalide.',
        );
      }
      _posts[id] = optimistic.copyWith(
        isLiked: data['liked'] as bool,
        likeCount: data['likeCount'] as int,
      );
      notifyListeners();
      return data['liked'] as bool;
    } on PostRepositoryException {
      _posts[id] = current;
      notifyListeners();
      rethrow;
    }
  }

  @override
  Future<bool> toggleFollow(String id) async {
    final current = _posts[id];
    if (current == null) {
      throw const PostRepositoryException('Cette publication est introuvable.');
    }
    if (current.isMine) {
      throw const PostRepositoryException(
        'Tu ne peux pas suivre ton propre profil.',
      );
    }
    final following = !current.isFollowing;
    final updatedPosts = _posts.values
        .where((post) => post.creatorId == current.creatorId)
        .map((post) => MapEntry(post.id, post.copyWith(isFollowing: following)))
        .toList(growable: false);
    for (final entry in updatedPosts) {
      _posts[entry.key] = entry.value;
    }
    notifyListeners();
    try {
      final response = await _request(
        () => _clientFuture.then(
          (client) => following
              ? client.dio.post<Map<String, dynamic>>(
                  '/profiles/${current.creatorId}/follow',
                )
              : client.dio.delete<Map<String, dynamic>>(
                  '/profiles/${current.creatorId}/follow',
                ),
        ),
      );
      final data = _requiredMap(response, 'La confirmation du suivi');
      if (data['id'] != current.creatorId || data['isFollowing'] is! bool) {
        throw const PostRepositoryException(
          'La confirmation du suivi est invalide.',
        );
      }
      for (final post
          in _posts.values
              .where((post) => post.creatorId == current.creatorId)
              .toList(growable: false)) {
        _posts[post.id] = post.copyWith(
          isFollowing: data['isFollowing'] as bool,
        );
      }
      notifyListeners();
      return data['isFollowing'] as bool;
    } on PostRepositoryException {
      for (final post
          in _posts.values
              .where((post) => post.creatorId == current.creatorId)
              .toList(growable: false)) {
        _posts[post.id] = post.copyWith(isFollowing: current.isFollowing);
      }
      notifyListeners();
      rethrow;
    }
  }

  @override
  Future<bool> toggleSaved(String id) async {
    final current = _posts[id];
    if (current == null) {
      throw const PostRepositoryException('Cette publication est introuvable.');
    }
    final saved = !current.isSaved;
    final response = await _request(
      () => _clientFuture.then(
        (client) => saved
            ? client.dio.post<Map<String, dynamic>>('/posts/$id/save')
            : client.dio.delete<Map<String, dynamic>>('/posts/$id/save'),
      ),
    );
    final data = _requiredMap(response, 'La confirmation de l’enregistrement');
    if (data['postId'] != id || data['saved'] is! bool) {
      throw const PostRepositoryException(
        'La confirmation de l’enregistrement est invalide.',
      );
    }
    _posts[id] = current.copyWith(isSaved: data['saved'] as bool);
    final savedById = {for (final post in _savedPosts) post.id: post};
    if (data['saved'] == true) {
      savedById[id] = _posts[id]!;
    } else {
      savedById.remove(id);
    }
    _savedPosts = List.unmodifiable(savedById.values);
    notifyListeners();
    return data['saved'] as bool;
  }

  @override
  Future<void> deletePost(String id) async {
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.delete<Map<String, dynamic>>('/posts/$id'),
      ),
    );
    final data = _requiredMap(response, 'La confirmation de suppression');
    if (data['postId'] != id || data['status'] != 'withdrawn') {
      throw const PostRepositoryException(
        'La confirmation de suppression est invalide.',
      );
    }
    _posts.remove(id);
    _savedPosts = List.unmodifiable(_savedPosts.where((post) => post.id != id));
    notifyListeners();
  }

  @override
  Future<void> deleteComment(String postId, String commentId) async {
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.delete<Map<String, dynamic>>(
          '/posts/comments/$commentId',
        ),
      ),
    );
    final data = _requiredMap(response, 'La confirmation de suppression');
    if (data['commentId'] != commentId || data['status'] != 'withdrawn') {
      throw const PostRepositoryException(
        'La confirmation de suppression est invalide.',
      );
    }
    var wasPublished = false;
    final comments = [...commentsFor(postId)];
    final rootIndex = comments.indexWhere((comment) => comment.id == commentId);
    if (rootIndex != -1) {
      wasPublished = comments[rootIndex].status == 'published';
      comments.removeAt(rootIndex);
      _comments[postId] = List.unmodifiable(comments);
    } else {
      for (var index = 0; index < comments.length; index++) {
        final root = comments[index];
        final replies = [...repliesFor(postId, root.id)];
        final replyIndex = replies.indexWhere((reply) => reply.id == commentId);
        if (replyIndex == -1) continue;
        wasPublished = replies[replyIndex].status == 'published';
        replies.removeAt(replyIndex);
        _replies[_replyKey(postId, root.id)] = List.unmodifiable(replies);
        if (wasPublished && root.replyCount > 0) {
          comments[index] = root.copyWith(replyCount: root.replyCount - 1);
          _comments[postId] = List.unmodifiable(comments);
        }
        break;
      }
    }
    final post = _posts[postId];
    if (rootIndex != -1 &&
        wasPublished &&
        post != null &&
        post.commentCount > 0) {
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
    final body = text.trim();
    if (body.isEmpty || body.length > 500) {
      throw const PostRepositoryException(
        'Un commentaire doit contenir de 1 à 500 caractères.',
      );
    }
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.post<Map<String, dynamic>>(
          '/posts/$postId/comments',
          data: {'body': body, 'parentId': ?parentId},
          options: Options(headers: {'idempotency-key': _newKey()}),
        ),
      ),
    );
    final data = _requiredMap(response, 'La confirmation du commentaire');
    if (data['postId'] != postId ||
        data['body'] != body ||
        data['parentId'] != parentId ||
        !const {'published', 'pending_moderation'}.contains(data['status']) ||
        data['isMine'] != true) {
      throw const PostRepositoryException(
        'La confirmation du commentaire est invalide.',
      );
    }
    final author = _string(data['authorName'], 'L’auteur du commentaire');
    final createdAt = _date(data['createdAt'], 'La date du commentaire');
    final comment = PostComment(
      id: _string(data['id'], 'L’identifiant du commentaire'),
      author: author,
      initial: String.fromCharCode(author.runes.first).toUpperCase(),
      text: body,
      createdAt: _timeAgo(createdAt),
      isMine: true,
      status: data['status'] as String,
      avatarUrl: _optionalImageUrl(
        data['avatarUrl'],
        'L’avatar du commentaire',
      ),
    );
    if (parentId == null) {
      _comments[postId] = List.unmodifiable([comment, ...commentsFor(postId)]);
    } else {
      final key = _replyKey(postId, parentId);
      _replies[key] = List.unmodifiable([
        comment,
        ...repliesFor(postId, parentId),
      ]);
      final parentIndex = commentsFor(postId)
          .indexWhere((item) => item.id == parentId);
      if (parentIndex != -1 && comment.status == 'published') {
        final updated = [...commentsFor(postId)];
        updated[parentIndex] = updated[parentIndex].copyWith(
          replyCount: updated[parentIndex].replyCount + 1,
        );
        _comments[postId] = List.unmodifiable(updated);
      }
    }
    final post = _posts[postId];
    if (parentId == null && post != null && comment.status == 'published') {
      _posts[postId] = post.copyWith(commentCount: post.commentCount + 1);
    }
    notifyListeners();
  }

  @override
  Future<bool> toggleCommentLike(String postId, String commentId) async {
    final current = _findComment(postId, commentId);
    final optimistic = current.copyWith(
      likedByMe: !current.likedByMe,
      likeCount: current.likeCount + (current.likedByMe ? -1 : 1),
    );
    _replaceComment(postId, commentId, optimistic);
    notifyListeners();
    try {
      final response = await _request(
        () => _clientFuture.then(
          (client) => current.likedByMe
              ? client.dio.delete<Map<String, dynamic>>(
                  '/posts/comments/$commentId/like',
                )
              : client.dio.post<Map<String, dynamic>>(
                  '/posts/comments/$commentId/like',
                ),
        ),
      );
      final data = _requiredMap(response, 'La confirmation du J’aime');
      if (data['commentId'] != commentId ||
          data['liked'] is! bool ||
          data['likeCount'] is! int ||
          (data['likeCount'] as int) < 0) {
        throw const PostRepositoryException(
          'La confirmation du J’aime est invalide.',
        );
      }
      _replaceComment(
        postId,
        commentId,
        optimistic.copyWith(
          likedByMe: data['liked'] as bool,
          likeCount: data['likeCount'] as int,
        ),
      );
      notifyListeners();
      return data['liked'] as bool;
    } on PostRepositoryException {
      _replaceComment(postId, commentId, current);
      notifyListeners();
      rethrow;
    }
  }

  @override
  Future<void> pinComment(String postId, String commentId, bool pinned) async {
    final response = await _request(
      () => _clientFuture.then(
        (client) => pinned
            ? client.dio.post<Map<String, dynamic>>(
                '/posts/comments/$commentId/pin',
              )
            : client.dio.delete<Map<String, dynamic>>(
                '/posts/comments/$commentId/pin',
              ),
      ),
    );
    final data = _requiredMap(response, 'La confirmation de l’épinglage');
    if (data['commentId'] != commentId || data['pinned'] != pinned) {
      throw const PostRepositoryException(
        'La confirmation de l’épinglage est invalide.',
      );
    }
    final updated = commentsFor(postId)
        .map(
          (comment) =>
              comment.copyWith(pinned: pinned && comment.id == commentId),
        )
        .toList();
    updated.sort((a, b) => (b.pinned ? 1 : 0).compareTo(a.pinned ? 1 : 0));
    _comments[postId] = List.unmodifiable(updated);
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
    final rootComments = [...commentsFor(postId)];
    final rootIndex = rootComments.indexWhere(
      (comment) => comment.id == commentId,
    );
    if (rootIndex != -1) {
      rootComments[rootIndex] = value;
      _comments[postId] = List.unmodifiable(rootComments);
      return;
    }
    for (final comment in rootComments) {
      final key = _replyKey(postId, comment.id);
      final replies = [...repliesFor(postId, comment.id)];
      final index = replies.indexWhere((reply) => reply.id == commentId);
      if (index != -1) {
        replies[index] = value;
        _replies[key] = List.unmodifiable(replies);
        return;
      }
    }
  }

  @override
  Future<void> markStoryViewed(String storyId) async {
    final response = await _request(
      () => _clientFuture.then(
        (client) =>
            client.dio.post<Map<String, dynamic>>('/stories/$storyId/view'),
      ),
    );
    final data = _requiredMap(response, 'La confirmation de lecture');
    if (data['storyId'] != storyId || data['viewed'] != true) {
      throw const PostRepositoryException(
        'La confirmation de lecture de la story est invalide.',
      );
    }
    final story = _stories[storyId];
    if (story != null) _stories[storyId] = story.copyWith(isViewed: true);
  }

  @override
  Future<void> reactToStory(String storyId, String reaction) async {
    if (!const {'👏', '❤️', '😂', '🔥'}.contains(reaction)) {
      throw const PostRepositoryException(
        'Cette réaction n’est pas autorisée.',
      );
    }
    await _request(
      () => _clientFuture.then(
        (client) => client.dio.post<void>(
          '/stories/$storyId/reactions',
          data: {'reaction': reaction},
        ),
      ),
    );
  }

  @override
  Future<Post> publish({
    required String description,
    required PostVisibility visibility,
    required List<String> mediaIds,
    PostKind kind = PostKind.normal,
  }) async {
    final body = description.trim();
    if (body.isEmpty && mediaIds.isEmpty) {
      throw const PostRepositoryException(
        'Ajoute un texte ou un média avant de publier.',
      );
    }
    if (body.length > 500 || mediaIds.length > 10) {
      throw const PostRepositoryException(
        'La publication dépasse les limites autorisées.',
      );
    }
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.post<Map<String, dynamic>>(
          '/posts',
          data: {
            'body': body.isEmpty ? null : body,
            'mediaIds': mediaIds,
            'visibility': _visibility(visibility),
            'kind': switch (kind) {
              PostKind.normal => 'normal',
              PostKind.avatarUpdate => 'avatar_update',
              PostKind.coverUpdate => 'cover_update',
            },
          },
          options: Options(headers: {'idempotency-key': _newKey()}),
        ),
      ),
    );
    final post = _post(
      _requiredMap(response, 'La confirmation de publication'),
    );
    _posts[post.id] = post;
    return post;
  }

  @override
  Future<CreatorStory> createStory({
    required List<String> mediaIds,
    required PostVisibility visibility,
  }) async {
    if (mediaIds.isEmpty || mediaIds.length > 10) {
      throw const PostRepositoryException(
        'Une story doit contenir de 1 à 10 médias.',
      );
    }
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.post<Map<String, dynamic>>(
          '/stories',
          data: {'mediaIds': mediaIds, 'visibility': _visibility(visibility)},
          options: Options(headers: {'idempotency-key': _newKey()}),
        ),
      ),
    );
    final story = _story(_requiredMap(response, 'La confirmation de story'));
    _stories[story.id] = story;
    return story;
  }

  @override
  Future<UploadedMedia> uploadMedia(
    XFile file, {
    MediaUploadProgress? onProgress,
  }) async {
    final details = _mediaDetails(file.name);
    final size = await file.length();
    final maxSize = details.kind == PostMediaKind.photo
        ? 10 * 1024 * 1024
        : 100 * 1024 * 1024;
    if (size == 0 || size > maxSize) {
      throw PostRepositoryException(
        details.kind == PostMediaKind.photo
            ? 'Une image doit peser au maximum 10 Mo.'
            : 'Une vidéo doit peser au maximum 100 Mo.',
      );
    }
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.post<Map<String, dynamic>>(
          '/media/uploads',
          data: {
            'mediaType': details.kind == PostMediaKind.photo
                ? 'image'
                : 'video',
            'contentType': details.contentType,
            'sizeBytes': size,
          },
          options: Options(headers: {'idempotency-key': _newKey()}),
        ),
      ),
    );
    final data = _requiredMap(response, 'Le lien de téléversement');
    final id = _string(data['mediaId'], 'L’identifiant du média');
    final uploadUrl = _secureUrl(data['uploadUrl'], 'Le lien de téléversement');
    final headers = _stringMap(
      data['headers'],
      'Les en-têtes de téléversement',
    );
    if (data['status'] != 'uploading') {
      throw const PostRepositoryException(
        'Le serveur n’a pas ouvert le téléversement du média.',
      );
    }

    try {
      await _storageDio.put<void>(
        uploadUrl.toString(),
        data: file.openRead(),
        options: Options(
          headers: {...headers, Headers.contentLengthHeader: size},
          contentType: details.contentType,
        ),
        onSendProgress: onProgress,
      );
    } on DioException catch (error) {
      throw PostRepositoryException(ApiFailure.fromDio(error).message);
    }

    final complete = await _request(
      () => _clientFuture.then(
        (client) =>
            client.dio.post<Map<String, dynamic>>('/media/$id/complete'),
      ),
    );
    final completed = _requiredMap(complete, 'La finalisation du média');
    if (completed['mediaId'] != id || completed['status'] is! String) {
      throw const PostRepositoryException(
        'La finalisation du média est invalide.',
      );
    }
    return UploadedMedia(id: id, status: completed['status'] as String);
  }

  @override
  Future<UploadedMedia> refreshMedia(String mediaId) async {
    final response = await _request(
      () => _clientFuture.then(
        (client) => client.dio.get<Map<String, dynamic>>('/media/$mediaId'),
      ),
    );
    final data = _requiredMap(response, 'L’état du média');
    if (data['mediaId'] != mediaId) {
      throw const PostRepositoryException(
        'L’état reçu ne correspond pas au média.',
      );
    }
    return UploadedMedia(
      id: mediaId,
      status: _string(data['status'], 'Le statut du média'),
      rejectionReason: data['rejectionReason'] is String
          ? data['rejectionReason'] as String
          : null,
    );
  }

  @override
  Future<void> reportContent({
    required String targetType,
    required String targetId,
    required String category,
  }) async {
    if (!const {'post', 'story', 'comment'}.contains(targetType) ||
        !const {
          'harassment',
          'hate_discrimination',
          'violence_danger',
          'sexual_content',
          'spam_scam',
          'impersonation',
          'intellectual_property',
          'other',
        }.contains(category)) {
      throw const PostRepositoryException('Le signalement est invalide.');
    }
    await _request(
      () => _clientFuture.then(
        (client) => client.dio.post<void>(
          '/moderation/reports',
          data: {
            'targetType': targetType,
            'targetId': targetId,
            'category': category,
          },
        ),
      ),
    );
  }

  Post _post(Map<String, Object?> data) {
    final id = _string(data['id'], 'L’identifiant de la publication');
    final ownerId = _string(data['ownerId'], 'L’auteur de la publication');
    final ownerName = _string(data['ownerName'], 'Le nom de l’auteur');
    final ownerAvatarUrl = data['ownerAvatarUrl'];
    if (ownerAvatarUrl != null && ownerAvatarUrl is! String) {
      throw const PostRepositoryException(
        'L’avatar public de la publication est invalide.',
      );
    }
    final status = _string(data['status'], 'Le statut de la publication');
    if (!const {'published', 'pending_moderation'}.contains(status)) {
      throw const PostRepositoryException(
        'Le statut de la publication est invalide.',
      );
    }
    final body = data['body'];
    if (body != null && body is! String) {
      throw const PostRepositoryException(
        'Le texte de la publication est invalide.',
      );
    }
    final visibility = switch (data['visibility']) {
      'public' => PostVisibility.everyone,
      'followers' => PostVisibility.followers,
      _ => throw const PostRepositoryException('La visibilité est invalide.'),
    };
    final kind = switch (data['kind']) {
      'normal' => PostKind.normal,
      'avatar_update' => PostKind.avatarUpdate,
      'cover_update' => PostKind.coverUpdate,
      _ => throw const PostRepositoryException(
        'Le type de publication est invalide.',
      ),
    };
    final media = _requiredList(data['media'], 'Les médias de la publication');
    final assets = media
        .map((item) => _postMedia(_requiredMap(item, 'Un média')))
        .toList(growable: false);
    final likeCount = _integer(data['likeCount'], 'Le nombre de J’aime');
    final commentCount = _integer(
      data['commentCount'],
      'Le nombre de commentaires',
    );
    if (data['liked'] is! bool ||
        data['saved'] is! bool ||
        data['isMine'] is! bool ||
        data['ownerFollowed'] is! bool ||
        data['ownerVerified'] is! bool) {
      throw const PostRepositoryException(
        'Les interactions de la publication sont invalides.',
      );
    }
    return Post(
      id: id,
      creatorId: ownerId,
      creatorName: ownerName,
      initial: String.fromCharCode(ownerName.runes.first).toUpperCase(),
      description: body as String? ?? '',
      media: const [],
      mediaAssets: assets,
      likeCount: likeCount,
      commentCount: commentCount,
      createdAt: _date(data['createdAt'], 'La date de publication'),
      creatorVerified: data['ownerVerified'] as bool,
      isMine: data['isMine'] as bool,
      isLiked: data['liked'] as bool,
      isSaved: data['saved'] as bool,
      isFollowing: data['ownerFollowed'] as bool,
      visibility: visibility,
      kind: kind,
      status: status,
      ownerAvatarUrl: _optionalImageUrl(
        ownerAvatarUrl,
        'L’avatar de l’auteur de la publication',
      ),
    );
  }

  CreatorStory _story(Map<String, Object?> data) {
    final id = _string(data['id'], 'L’identifiant de la story');
    final ownerId = _string(data['ownerId'], 'L’auteur de la story');
    final ownerName =
        data['ownerName'] is String &&
            (data['ownerName'] as String).trim().isNotEmpty
        ? (data['ownerName'] as String).trim()
        : ownerId;
    final status = _string(data['status'], 'Le statut de la story');
    if (status != 'published' && status != 'pending_moderation') {
      throw const PostRepositoryException(
        'Le statut de la story est invalide.',
      );
    }
    if (data['viewed'] is! bool || data['isMine'] is! bool) {
      throw const PostRepositoryException(
        'L’état de lecture ou la propriété de la story est invalide.',
      );
    }
    final media = _requiredList(data['media'], 'Les médias de la story');
    final assets = media
        .map((item) => _postMedia(_requiredMap(item, 'Un média de story')))
        .toList(growable: false);
    if (assets.isEmpty) {
      throw const PostRepositoryException('La story ne contient aucun média.');
    }
    return CreatorStory(
      id: id,
      creatorName: ownerName,
      initial: ownerName.substring(0, 1).toUpperCase(),
      frames: List.unmodifiable(List.generate(assets.length, (_) => '')),
      mediaAssets: assets,
      expiresAt: _date(data['expiresAt'], 'La date d’expiration'),
      isViewed: data['viewed'] as bool,
      isMine: data['isMine'] as bool,
      status: status,
      avatarUrl: _optionalImageUrl(
        data['ownerAvatarUrl'],
        'L’avatar de l’auteur de la story',
      ),
    );
  }

  PostMedia _postMedia(Map<String, Object?> data) {
    final id = _string(data['mediaId'], 'L’identifiant du média');
    final kind = switch (data['mediaType']) {
      'image' => PostMediaKind.photo,
      'video' => PostMediaKind.video,
      _ => throw const PostRepositoryException(
        'Le type de média est invalide.',
      ),
    };
    final variants = _stringMap(data['variants'], 'Les variantes du média');
    for (final url in variants.values) {
      _secureUrl(url, 'L’adresse du média');
    }
    final width = _mediaDimension(data['width'], 'La largeur du média');
    final height = _mediaDimension(data['height'], 'La hauteur du média');
    if (kind == PostMediaKind.photo) {
      final url = variants['image'];
      if (url == null) {
        throw const PostRepositoryException(
          'L’image approuvée ne possède pas d’adresse.',
        );
      }
      return PostMedia(
        id: id,
        kind: kind,
        imageUrl: url,
        width: width,
        height: height,
      );
    }
    final videoUrl = _preferredVideoUrl(variants);
    if (videoUrl == null) {
      throw const PostRepositoryException(
        'La vidéo approuvée ne possède pas d’adresse.',
      );
    }
    final thumbnailUrl = variants['thumbnail'] ?? variants['preview'];
    if (thumbnailUrl != null) {
      _secureUrl(thumbnailUrl, 'L’aperçu de la vidéo');
    }
    return PostMedia(
      id: id,
      kind: kind,
      videoUrl: videoUrl,
      thumbnailUrl: thumbnailUrl,
      width: width,
      height: height,
    );
  }

  static int? _mediaDimension(Object? value, String label) {
    final dimension = _optionalInt(value, label);
    if (dimension != null && dimension == 0) {
      throw PostRepositoryException('$label est invalide.');
    }
    return dimension;
  }

  Future<Object?> _request<T>(Future<Response<T>> Function() request) async {
    try {
      return (await request()).data;
    } on DioException catch (error) {
      throw PostRepositoryException(ApiFailure.fromDio(error).message);
    } on ApiFailure catch (error) {
      throw PostRepositoryException(error.message);
    }
  }

  static Map<String, Object?> _requiredMap(Object? value, String label) {
    if (value is! Map) {
      throw PostRepositoryException('$label est invalide.');
    }
    return value.map<String, Object?>((key, item) {
      if (key is! String) {
        throw PostRepositoryException('$label est invalide.');
      }
      return MapEntry(key, item);
    });
  }

  static List<Object?> _requiredList(Object? value, String label) {
    if (value is! List<Object?>) {
      throw PostRepositoryException('$label est invalide.');
    }
    return value;
  }

  static Map<String, String> _stringMap(Object? value, String label) {
    if (value is! Map) {
      throw PostRepositoryException('$label est invalide.');
    }
    final result = <String, String>{};
    for (final entry in value.entries) {
      if (entry.key is! String || entry.value is! String) {
        throw PostRepositoryException('$label est invalide.');
      }
      result[entry.key as String] = entry.value as String;
    }
    return result;
  }

  static String _string(Object? value, String label) {
    if (value is! String || value.trim().isEmpty) {
      throw PostRepositoryException('$label est invalide.');
    }
    return value;
  }

  static int _integer(Object? value, String label) {
    if (value is int && value >= 0) return value;
    throw PostRepositoryException('$label est invalide.');
  }

  static DateTime _date(Object? value, String label) {
    final parsed = value is String ? DateTime.tryParse(value) : null;
    if (parsed == null) {
      throw PostRepositoryException('$label est invalide.');
    }
    return parsed.toLocal();
  }

  static Uri _secureUrl(Object? value, String label) {
    final uri = value is String ? Uri.tryParse(value) : null;
    if (uri == null ||
        uri.scheme != 'https' ||
        !uri.hasAuthority ||
        uri.userInfo.isNotEmpty) {
      throw PostRepositoryException('$label n’est pas sécurisée.');
    }
    return uri;
  }

  static String? _preferredVideoUrl(Map<String, String> variants) {
    final entries =
        variants.entries
            .where((entry) => RegExp(r'^\d+p$').hasMatch(entry.key))
            .toList()
          ..sort(
            (left, right) =>
                int.parse(left.key.substring(0, left.key.length - 1)).compareTo(
                  int.parse(right.key.substring(0, right.key.length - 1)),
                ),
          );
    return entries.isEmpty ? null : entries.first.value;
  }

  static ({PostMediaKind kind, String contentType}) _mediaDetails(String name) {
    final extension = name.split('.').last.toLowerCase();
    return switch (extension) {
      'jpg' || 'jpeg' => (kind: PostMediaKind.photo, contentType: 'image/jpeg'),
      'png' => (kind: PostMediaKind.photo, contentType: 'image/png'),
      'webp' => (kind: PostMediaKind.photo, contentType: 'image/webp'),
      'mp4' => (kind: PostMediaKind.video, contentType: 'video/mp4'),
      'mov' => (kind: PostMediaKind.video, contentType: 'video/quicktime'),
      _ => throw const PostRepositoryException(
        'Format indisponible. Choisis JPG, PNG, WebP, MP4 ou MOV.',
      ),
    };
  }

  static String _visibility(PostVisibility visibility) => switch (visibility) {
    PostVisibility.everyone => 'public',
    PostVisibility.followers => 'followers',
    PostVisibility.tribe => throw const PostRepositoryException(
      'La visibilité par tribu n’est pas encore disponible.',
    ),
  };

  static String _timeAgo(DateTime value) {
    final minutes = DateTime.now().difference(value).inMinutes;
    if (minutes < 1) return 'À l’instant';
    if (minutes < 60) return '$minutes min';
    final hours = minutes ~/ 60;
    if (hours < 24) return '$hours h';
    return '${minutes ~/ 1440} j';
  }

  static String _newKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
