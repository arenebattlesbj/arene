import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/post.dart';

typedef MediaUploadProgress = void Function(int sent, int total);

abstract class PostRepository extends ChangeNotifier {
  PostRepository();

  List<Post> get posts;
  List<CreatorStory> get stories;
  String? get myAvatarUrl;
  List<PostComment> commentsFor(String postId);
  List<PostComment> repliesFor(String postId, String commentId);
  bool hasLoadedReplies(String postId, String commentId);
  bool hasMoreReplies(String postId, String commentId);
  bool hasMoreComments(String postId);
  Post? findPost(String id);
  Post cacheFeedPost(Map<String, Object?> data);
  Future<void> loadPosts();
  Future<Post> loadPost(String id);
  Future<void> loadSavedPosts();
  Future<void> loadStories({bool followingOnly = false});
  Future<CreatorStory> loadStory(String id);
  Future<void> loadComments(String postId);
  Future<void> loadMoreComments(String postId);
  Future<void> loadReplies(String postId, String commentId);
  Future<void> loadMoreReplies(String postId, String commentId);
  void ensurePost(Post post);
  Future<bool> toggleLike(String id);
  Future<bool> toggleFollow(String id);
  Future<bool> toggleSaved(String id);
  Future<void> deletePost(String id);
  Future<void> deleteComment(String postId, String commentId);
  Future<void> addComment(String postId, String text, {String? parentId});
  Future<bool> toggleCommentLike(String postId, String commentId);
  Future<void> pinComment(String postId, String commentId, bool pinned);
  Future<void> markStoryViewed(String storyId);
  Future<void> reactToStory(String storyId, String reaction);
  Future<Post> publish({
    required String description,
    required PostVisibility visibility,
    required List<String> mediaIds,
    PostKind kind = PostKind.normal,
  });
  Future<CreatorStory> createStory({
    required List<String> mediaIds,
    required PostVisibility visibility,
  });
  Future<UploadedMedia> uploadMedia(
    XFile file, {
    MediaUploadProgress? onProgress,
  });
  Future<UploadedMedia> refreshMedia(String mediaId);
  Future<void> reportContent({
    required String targetType,
    required String targetId,
    required String category,
  });
  List<Post> get savedPosts;
}

class UploadedMedia {
  const UploadedMedia({
    required this.id,
    required this.status,
    this.rejectionReason,
  });

  final String id;
  final String status;
  final String? rejectionReason;
}

class PostRepositoryException implements Exception {
  const PostRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
