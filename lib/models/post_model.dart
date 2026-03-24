// lib/models/post_model.dart
import 'package:flutter/foundation.dart';

class PostModel {
  final String id;
  final String username;
  final String userAvatar;
  final String? profileImagePath;
  final String? profileImageBase64;
  final String songTitle;
  final String artist;
  final String? caption;
  final DateTime timestamp;
  final String postType;
  int likes;
  int comments;
  int reposts;
  bool isLiked;
  bool isPlaying;
  bool isReposted;
  List<Comment> commentsList;
  final String? localAssetPath;

  PostModel({
    required this.id,
    required this.username,
    required this.userAvatar,
    this.profileImagePath,
    this.profileImageBase64,
    required this.songTitle,
    required this.artist,
    this.caption,
    required this.timestamp,
    this.postType = 'MUSIC',
    this.likes = 0,
    this.comments = 0,
    this.reposts = 0,
    this.isLiked = false,
    this.isPlaying = false,
    this.isReposted = false,
    List<Comment>? commentsList,
    this.localAssetPath,
  }) : commentsList = commentsList ?? [];

  bool get hasLocalAsset => localAssetPath != null;

  PostModel copyWith({
    String? id,
    String? username,
    String? userAvatar,
    String? profileImagePath,
    String? profileImageBase64,
    String? songTitle,
    String? artist,
    String? caption,
    DateTime? timestamp,
    String? postType,
    int? likes,
    int? comments,
    int? reposts,
    bool? isLiked,
    bool? isPlaying,
    bool? isReposted,
    List<Comment>? commentsList,
    String? localAssetPath,
  }) {
    return PostModel(
      id: id ?? this.id,
      username: username ?? this.username,
      userAvatar: userAvatar ?? this.userAvatar,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      profileImageBase64: profileImageBase64 ?? this.profileImageBase64,
      songTitle: songTitle ?? this.songTitle,
      artist: artist ?? this.artist,
      caption: caption ?? this.caption,
      timestamp: timestamp ?? this.timestamp,
      postType: postType ?? this.postType,
      likes: likes ?? this.likes,
      comments: comments ?? this.comments,
      reposts: reposts ?? this.reposts,
      isLiked: isLiked ?? this.isLiked,
      isPlaying: isPlaying ?? this.isPlaying,
      isReposted: isReposted ?? this.isReposted,
      commentsList: commentsList ?? this.commentsList,
      localAssetPath: localAssetPath ?? this.localAssetPath,
    );
  }
}

class Comment {
  final String id;
  final String username;
  final String userAvatar;
  final String text;
  final DateTime timestamp;
  int likes;
  bool isLiked;
  List<Reply> replies;

  Comment({
    required this.id,
    required this.username,
    required this.userAvatar,
    required this.text,
    required this.timestamp,
    this.likes = 0,
    this.isLiked = false,
    List<Reply>? replies,
  }) : replies = replies ?? [];
}

class Reply {
  final String id;
  final String username;
  final String userAvatar;
  final String text;
  final DateTime timestamp;
  int likes;
  bool isLiked;

  Reply({
    required this.id,
    required this.username,
    required this.userAvatar,
    required this.text,
    required this.timestamp,
    this.likes = 0,
    this.isLiked = false,
  });
}