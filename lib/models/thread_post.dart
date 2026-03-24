// lib/models/thread_post.dart
class ThreadPost {
  final String id;
  final String username;
  final String userAvatar;
  final String? profileImagePath;
  final String? profileImageBase64;
  final String content;
  final DateTime timestamp;
  final int replyCount;
  final int repostCount;
  final int likeCount;
  final bool isLiked;
  final bool isReposted;
  final bool isQuote; // Added this field
  final List<String>? images;
  final String? userVerifiedType;
  final String category; // 'all', 'music', 'threads'
  final List<ThreadComment> comments;

  ThreadPost({
    required this.id,
    required this.username,
    required this.userAvatar,
    this.profileImagePath,
    this.profileImageBase64,
    required this.content,
    required this.timestamp,
    this.replyCount = 0,
    this.repostCount = 0,
    this.likeCount = 0,
    this.isLiked = false,
    this.isReposted = false,
    this.isQuote = false, // Default to false
    this.images,
    this.userVerifiedType,
    required this.category,
    this.comments = const [],
  });

  // Add copyWith method
  ThreadPost copyWith({
    String? id,
    String? username,
    String? userAvatar,
    String? profileImagePath,
    String? profileImageBase64,
    String? content,
    DateTime? timestamp,
    int? replyCount,
    int? repostCount,
    int? likeCount,
    bool? isLiked,
    bool? isReposted,
    bool? isQuote,
    List<String>? images,
    String? userVerifiedType,
    String? category,
    List<ThreadComment>? comments,
  }) {
    return ThreadPost(
      id: id ?? this.id,
      username: username ?? this.username,
      userAvatar: userAvatar ?? this.userAvatar,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      profileImageBase64: profileImageBase64 ?? this.profileImageBase64,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      replyCount: replyCount ?? this.replyCount,
      repostCount: repostCount ?? this.repostCount,
      likeCount: likeCount ?? this.likeCount,
      isLiked: isLiked ?? this.isLiked,
      isReposted: isReposted ?? this.isReposted,
      isQuote: isQuote ?? this.isQuote,
      images: images ?? this.images,
      userVerifiedType: userVerifiedType ?? this.userVerifiedType,
      category: category ?? this.category,
      comments: comments ?? this.comments,
    );
  }
}

// Add ThreadComment class
class ThreadComment {
  final String id;
  final String username;
  final String userAvatar;
  final String text;
  final DateTime timestamp;
  int likes;
  bool isLiked;
  List<ThreadReply> replies;

  ThreadComment({
    required this.id,
    required this.username,
    required this.userAvatar,
    required this.text,
    required this.timestamp,
    this.likes = 0,
    this.isLiked = false,
    List<ThreadReply>? replies,
  }) : replies = replies ?? [];
}

// Add ThreadReply class
class ThreadReply {
  final String id;
  final String username;
  final String userAvatar;
  final String text;
  final DateTime timestamp;
  int likes;
  bool isLiked;

  ThreadReply({
    required this.id,
    required this.username,
    required this.userAvatar,
    required this.text,
    required this.timestamp,
    this.likes = 0,
    this.isLiked = false,
  });
}
