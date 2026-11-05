enum PostMediaKind { photo, video }

enum PostVisibility { everyone, followers, tribe }

enum PostKind { normal, avatarUpdate, coverUpdate }

class PostMedia {
  const PostMedia({
    required this.id,
    required this.kind,
    this.imageUrl,
    this.videoUrl,
    this.thumbnailUrl,
    this.width,
    this.height,
  });

  final String id;
  final PostMediaKind kind;
  final String? imageUrl;
  final String? videoUrl;
  final String? thumbnailUrl;
  final int? width;
  final int? height;

  double get displayAspectRatio {
    if (width == null || height == null || width! <= 0 || height! <= 0) {
      return 1.55;
    }
    return (width! / height!).clamp(4 / 5, 1.91).toDouble();
  }
}

class Post {
  const Post({
    required this.id,
    required this.creatorId,
    required this.creatorName,
    required this.initial,
    required this.description,
    required this.media,
    required this.likeCount,
    required this.commentCount,
    required this.createdAt,
    this.creatorVerified = false,
    this.isMine = false,
    this.isLiked = false,
    this.isFollowing = false,
    this.isSaved = false,
    this.mediaKind = PostMediaKind.photo,
    this.visibility = PostVisibility.everyone,
    this.mediaAssets = const [],
    this.status = 'published',
    this.ownerAvatarUrl,
    this.kind = PostKind.normal,
  });

  final String id;
  final String creatorId;
  final String creatorName;
  final String initial;
  final String description;
  final List<String> media;
  final int likeCount;
  final int commentCount;
  final DateTime createdAt;
  final bool creatorVerified;
  final bool isMine;
  final bool isLiked;
  final bool isFollowing;
  final bool isSaved;
  final PostMediaKind mediaKind;
  final PostVisibility visibility;
  final List<PostMedia> mediaAssets;
  final String status;
  final String? ownerAvatarUrl;
  final PostKind kind;

  int get mediaCount => mediaAssets.isEmpty ? media.length : mediaAssets.length;

  Post copyWith({
    int? likeCount,
    int? commentCount,
    bool? isLiked,
    bool? creatorVerified,
    bool? isMine,
    bool? isFollowing,
    bool? isSaved,
    PostMediaKind? mediaKind,
    PostVisibility? visibility,
    List<PostMedia>? mediaAssets,
    String? status,
    String? ownerAvatarUrl,
    PostKind? kind,
  }) => Post(
    id: id,
    creatorId: creatorId,
    creatorName: creatorName,
    initial: initial,
    description: description,
    media: media,
    likeCount: likeCount ?? this.likeCount,
    commentCount: commentCount ?? this.commentCount,
    createdAt: createdAt,
    creatorVerified: creatorVerified ?? this.creatorVerified,
    isMine: isMine ?? this.isMine,
    isLiked: isLiked ?? this.isLiked,
    isFollowing: isFollowing ?? this.isFollowing,
    isSaved: isSaved ?? this.isSaved,
    mediaKind: mediaKind ?? this.mediaKind,
    visibility: visibility ?? this.visibility,
    mediaAssets: mediaAssets ?? this.mediaAssets,
    status: status ?? this.status,
    ownerAvatarUrl: ownerAvatarUrl ?? this.ownerAvatarUrl,
    kind: kind ?? this.kind,
  );
}

class PostComment {
  const PostComment({
    required this.id,
    required this.author,
    required this.initial,
    required this.text,
    required this.createdAt,
    this.isMine = false,
    this.status = 'published',
    this.avatarUrl,
    this.parentId,
    this.replyCount = 0,
    this.likeCount = 0,
    this.likedByMe = false,
    this.likedByPostAuthor = false,
    this.pinned = false,
  });

  final String id;
  final String author;
  final String initial;
  final String text;
  final String createdAt;
  final bool isMine;
  final String status;
  final String? avatarUrl;
  final String? parentId;
  final int replyCount;
  final int likeCount;
  final bool likedByMe;
  final bool likedByPostAuthor;
  final bool pinned;

  PostComment copyWith({
    int? replyCount,
    int? likeCount,
    bool? likedByMe,
    bool? likedByPostAuthor,
    bool? pinned,
  }) => PostComment(
    id: id,
    author: author,
    initial: initial,
    text: text,
    createdAt: createdAt,
    isMine: isMine,
    status: status,
    avatarUrl: avatarUrl,
    parentId: parentId,
    replyCount: replyCount ?? this.replyCount,
    likeCount: likeCount ?? this.likeCount,
    likedByMe: likedByMe ?? this.likedByMe,
    likedByPostAuthor: likedByPostAuthor ?? this.likedByPostAuthor,
    pinned: pinned ?? this.pinned,
  );
}

class CreatorStory {
  const CreatorStory({
    required this.id,
    required this.creatorName,
    required this.initial,
    required this.frames,
    required this.expiresAt,
    this.isViewed = false,
    this.isMine = false,
    this.mediaAssets = const [],
    this.status = 'published',
    this.avatarUrl,
  });

  final String id;
  final String creatorName;
  final String initial;
  final List<String> frames;
  final DateTime expiresAt;
  final bool isViewed;
  final bool isMine;
  final List<PostMedia> mediaAssets;
  final String status;
  final String? avatarUrl;

  CreatorStory copyWith({bool? isViewed}) => CreatorStory(
    id: id,
    creatorName: creatorName,
    initial: initial,
    frames: frames,
    expiresAt: expiresAt,
    isViewed: isViewed ?? this.isViewed,
    isMine: isMine,
    mediaAssets: mediaAssets,
    status: status,
    avatarUrl: avatarUrl,
  );
}
