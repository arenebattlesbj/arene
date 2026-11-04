import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../domain/post.dart';

abstract class PostRepository extends ChangeNotifier {
  PostRepository();

  List<Post> get posts;
  List<CreatorStory> get stories;
  List<PostComment> commentsFor(String postId);
  Post? findPost(String id);
  Post cacheFeedPost(Map<String, Object?> data);
  Future<void> loadPosts();
  Future<Post> loadPost(String id);
  Future<void> loadSavedPosts();
  Future<void> loadStories();
  Future<CreatorStory> loadStory(String id);
  Future<void> loadComments(String postId);
  void ensurePost(Post post);
  Future<bool> toggleLike(String id);
  Future<bool> toggleFollow(String id);
  Future<bool> toggleSaved(String id);
  Future<void> deletePost(String id);
  Future<void> deleteComment(String postId, String commentId);
  Future<void> addComment(String postId, String text);
  Future<void> markStoryViewed(String storyId);
  Future<void> reactToStory(String storyId, String reaction);
  Future<Post> publish({
    required String description,
    required PostVisibility visibility,
    required List<String> mediaIds,
  });
  Future<CreatorStory> createStory({
    required List<String> mediaIds,
    required PostVisibility visibility,
  });
  Future<UploadedMedia> uploadMedia(XFile file);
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
