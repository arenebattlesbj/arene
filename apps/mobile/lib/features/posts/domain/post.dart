enum PostMediaKind { photo, video }

enum PostVisibility { everyone, followers, tribe }

class PostMedia {
  const PostMedia({
    required this.id,
    required this.kind,
    this.imageUrl,
    this.videoUrl,
  });

  final String id;
  final PostMediaKind kind;
  final String? imageUrl;
  final String? videoUrl;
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
    this.isCreator = true,
    this.isLiked = false,
    this.isFollowing = false,
    this.isSaved = false,
    this.tribeName = 'Tribu Zenith',
    this.tribeSupporters = 12418,
    this.tags = const ['mode', 'style', 'afrique'],
    this.mediaKind = PostMediaKind.photo,
    this.visibility = PostVisibility.everyone,
    this.mediaAssets = const [],
    this.status = 'published',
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
  final bool isCreator;
  final bool isLiked;
  final bool isFollowing;
  final bool isSaved;
  final String tribeName;
  final int tribeSupporters;
  final List<String> tags;
  final PostMediaKind mediaKind;
  final PostVisibility visibility;
  final List<PostMedia> mediaAssets;
  final String status;

  int get mediaCount => mediaAssets.isEmpty ? media.length : mediaAssets.length;

  Post copyWith({
    int? likeCount,
    int? commentCount,
    bool? isLiked,
    bool? isFollowing,
    bool? isSaved,
    PostMediaKind? mediaKind,
    PostVisibility? visibility,
    List<PostMedia>? mediaAssets,
    String? status,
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
    creatorVerified: creatorVerified,
    isCreator: isCreator,
    isLiked: isLiked ?? this.isLiked,
    isFollowing: isFollowing ?? this.isFollowing,
    isSaved: isSaved ?? this.isSaved,
    tribeName: tribeName,
    tribeSupporters: tribeSupporters,
    tags: tags,
    mediaKind: mediaKind ?? this.mediaKind,
    visibility: visibility ?? this.visibility,
    mediaAssets: mediaAssets ?? this.mediaAssets,
    status: status ?? this.status,
  );
}

class PostComment {
  const PostComment({
    required this.id,
    required this.author,
    required this.initial,
    required this.text,
    required this.createdAt,
    this.likes = 0,
  });

  final String id;
  final String author;
  final String initial;
  final String text;
  final String createdAt;
  final int likes;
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
  );
}
