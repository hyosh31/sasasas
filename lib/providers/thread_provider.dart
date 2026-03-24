// lib/providers/thread_provider.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/thread_post.dart';
import '../services/auth_service.dart';

class ThreadProvider extends ChangeNotifier {
  List<ThreadPost> _threadPosts = [];
  final List<ThreadPost> _userLikedThreads = [];
  final List<ThreadPost> _userRepostedThreads = [];

  // Notification list - ADD THIS
  final List<Map<String, dynamic>> _threadNotifications = [];

  String? _currentUsername;
  AuthService? _authService;

  List<ThreadPost> get threadPosts => _threadPosts;
  List<ThreadPost> get userLikedThreads => _userLikedThreads;
  List<ThreadPost> get userRepostedThreads => _userRepostedThreads;

  // Notification getter - ADD THIS
  List<Map<String, dynamic>> get threadNotifications => _threadNotifications;

  void initAuthService(AuthService authService) {
    _authService = authService;
    if (authService.currentUser != null) {
      _currentUsername = authService.currentUser!['username'];
      debugPrint('ThreadProvider: Initial user set to $_currentUsername');
    }
    authService.addListener(_onAuthChange);
  }

  void _onAuthChange() {
    if (_authService != null) {
      if (_authService!.currentUser != null) {
        _currentUsername = _authService!.currentUser!['username'];
        debugPrint('ThreadProvider: Auth changed - user set to $_currentUsername');
      } else {
        _currentUsername = null;
        debugPrint('ThreadProvider: Auth changed - user logged out');
      }
      notifyListeners();
    }
  }



  @override
  void dispose() {
    _authService?.removeListener(_onAuthChange);
    super.dispose();
  }

  ThreadProvider() {
    _loadMockThreads();
  }

  void _loadMockThreads() {
    _threadPosts = [
      ThreadPost(
        id: 't1',
        username: 'shyn_wrd',
        userAvatar: 'https://i.pravatar.cc/150?img=1',
        content: "i'm so tired. #fypage #relatable",
        timestamp: DateTime.now().subtract(const Duration(hours: 11)),
        replyCount: 0,
        repostCount: 0,
        likeCount: 0,
        isLiked: false,
        isReposted: false,
        images: ['https://picsum.photos/400/200?random=1'],
        category: 'threads',
        comments: [],
      ),
      ThreadPost(
        id: 't2',
        username: 'baby',
        userAvatar: 'https://i.pravatar.cc/150?img=2',
        content: "ang tiring po ng day ko 😍😍😍",
        timestamp: DateTime.now().subtract(const Duration(hours: 5)),
        replyCount: 0,
        repostCount: 0,
        likeCount: 0,
        isLiked: false,
        isReposted: false,
        images: null,
        category: 'threads',
        comments: [],
      ),
      ThreadPost(
        id: 't3',
        username: 'sxphxx_tots',
        userAvatar: 'https://i.pravatar.cc/150?img=3',
        content: "Ganito pala pakiramdam magselos kahit walang karapatan?",
        timestamp: DateTime.now().subtract(const Duration(hours: 20)),
        replyCount: 0,
        repostCount: 0,
        likeCount: 0,
        isLiked: false,
        isReposted: false,
        images: null,
        category: 'threads',
        comments: [],
      ),
      ThreadPost(
        id: 't4',
        username: 'gym_rat',
        userAvatar: 'https://i.pravatar.cc/150?img=4',
        content: "bat pa ko mag ggym eh gabi gabi naman akong nag bubuhat ng mabigat na",
        timestamp: DateTime.now().subtract(const Duration(hours: 2)),
        replyCount: 0,
        repostCount: 0,
        likeCount: 0,
        isLiked: false,
        isReposted: false,
        images: ['https://picsum.photos/400/200?random=4'],
        category: 'threads',
        comments: [],
      ),
    ];
  }

  void createThread({
    required String content,
    required String username,
    required String userAvatar,
    List<String>? images,
    bool isQuote = false, // Added this
  }) {
    debugPrint('=== CREATE THREAD ===');
    debugPrint('Content: $content');
    debugPrint('Username: $username');
    debugPrint('IsQuote: $isQuote');

    final newThread = ThreadPost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: username,
      userAvatar: userAvatar,
      content: content,
      timestamp: DateTime.now(),
      replyCount: 0,
      repostCount: 0,
      likeCount: 0,
      isLiked: false,
      isReposted: false,
      isQuote: isQuote,
      images: images,
      category: 'threads',
      comments: [],
    );

    _threadPosts.insert(0, newThread);
    debugPrint('Thread created. Total threads: ${_threadPosts.length}');
    notifyListeners();
  }

  void deleteThread(String postId) {
    debugPrint('=== DELETE THREAD ===');
    debugPrint('PostId: $postId');

    _threadPosts.removeWhere((p) => p.id == postId);
    _userLikedThreads.removeWhere((p) => p.id == postId);
    _userRepostedThreads.removeWhere((p) => p.id == postId);

    debugPrint('Thread deleted. Total threads: ${_threadPosts.length}');
    notifyListeners();
  }

  void createQuotedThread({
    required String content,
    required String username,
    required String userAvatar,
    required String originalThreadId,
    String? originalAuthor,
    String? originalContent,
    List<String>? images,
  }) {
    debugPrint('=== CREATE QUOTED THREAD ===');
    debugPrint('Content: $content');
    debugPrint('Original thread ID: $originalThreadId');

    final newThread = ThreadPost(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: username,
      userAvatar: userAvatar,
      content: content,
      timestamp: DateTime.now(),
      replyCount: 0,
      repostCount: 0,
      likeCount: 0,
      isLiked: false,
      isReposted: false,
      isQuote: true, // Marked as quote
      images: images,
      category: 'threads',
      comments: [],
    );

    _threadPosts.insert(0, newThread);
    debugPrint('Quoted thread created. Total threads: ${_threadPosts.length}');
    notifyListeners();
  }

  void addThreadCommentDirect(String postId, ThreadComment newComment) {
    debugPrint('=== ADD THREAD COMMENT DIRECT ===');
    debugPrint('PostId: $postId');
    debugPrint('New comment: ${newComment.username} - ${newComment.text}');

    final index = _threadPosts.indexWhere((p) => p.id == postId);
    debugPrint('Post index: $index');

    if (index != -1) {
      final post = _threadPosts[index];
      debugPrint('Before - Comments count: ${post.comments.length}');

      final updatedComments = List<ThreadComment>.from(post.comments)..add(newComment);

      final updatedPost = ThreadPost(
        id: post.id,
        username: post.username,
        userAvatar: post.userAvatar,
        content: post.content,
        timestamp: post.timestamp,
        replyCount: post.replyCount + 1,
        repostCount: post.repostCount,
        likeCount: post.likeCount,
        isLiked: post.isLiked,
        isReposted: post.isReposted,
        isQuote: post.isQuote,
        images: post.images,
        userVerifiedType: post.userVerifiedType,
        category: post.category,
        comments: updatedComments,
      );

      _threadPosts[index] = updatedPost;

      // Get current user and post owner
      final authService = AuthService();
      final currentUsername = authService.currentUser?['username'] ?? 'unknown';
      final postOwnerUsername = post.username.replaceFirst('@', '');

      // Add notification for the POST OWNER (not current user)
      if (postOwnerUsername != currentUsername) {
        _addThreadNotificationForUser(
          targetUsername: postOwnerUsername,
          notification: {
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'type': 'comment',
            'username': currentUsername,
            'postId': postId,
            'postContent': post.content.length > 50
                ? '${post.content.substring(0, 50)}...'
                : post.content,
            'commentText': newComment.text.length > 30
                ? '${newComment.text.substring(0, 30)}...'
                : newComment.text,
            'postType': 'THREAD',
            'timestamp': DateTime.now(),
            'isRead': false,
          },
        );
      }

      debugPrint('After - Comments count: ${_threadPosts[index].comments.length}');
      notifyListeners();
    } else {
      debugPrint('ERROR: Post not found');
    }
  }

  void addThreadComment(String postId, String text, {String? replyToCommentId, String? username}) {
    if (username == null) return;

    String userAvatar = username.length > 1
        ? (username.startsWith('@') ? username[1].toUpperCase() : username[0].toUpperCase())
        : 'U';

    final newComment = ThreadComment(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: username,
      userAvatar: userAvatar,
      text: text,
      timestamp: DateTime.now(),
    );

    addThreadCommentDirect(postId, newComment);
  }

  // lib/providers/thread_provider.dart - Update toggleLike

  void toggleLike(String postId) {
    final index = _threadPosts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _threadPosts[index];
      final authService = AuthService();
      final currentUsername = authService.currentUser?['username'] ?? 'unknown';
      final postUsername = post.username.replaceFirst('@', '');

      // Don't allow liking own post
      if (postUsername == currentUsername) {
        debugPrint('Cannot like own post');
        return;
      }

      if (post.isLiked) {
        // Unlike
        _threadPosts[index] = post.copyWith(
          isLiked: false,
          likeCount: post.likeCount - 1,
        );
        _userLikedThreads.removeWhere((p) => p.id == postId);

        // Remove notification
        _threadNotifications.removeWhere((n) =>
        n['postId'] == postId &&
            n['username'] == currentUsername &&
            n['type'] == 'like'
        );
      } else {
        // Like
        _threadPosts[index] = post.copyWith(
          isLiked: true,
          likeCount: post.likeCount + 1,
        );
        _userLikedThreads.add(_threadPosts[index]);

        // Add notification for the POST OWNER
        _addThreadNotificationForUser(
          targetUsername: postUsername,
          notification: {
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'type': 'like',
            'username': currentUsername,
            'postId': postId,
            'postContent': post.content.length > 50 ? '${post.content.substring(0, 50)}...' : post.content,
            'postType': 'THREAD',
            'timestamp': DateTime.now(),
            'isRead': false,
          },
        );
      }
      notifyListeners();
    }
  }

// Add this to ThreadProvider
  Future<void> _addThreadNotificationForUser({
    required String targetUsername,
    required Map<String, dynamic> notification,
  }) async {
    try {
      final authService = AuthService();
      final users = await authService.getAllUsers();

      final targetUser = users.firstWhere(
            (u) => u['username'] == targetUsername,
        orElse: () => {},
      );

      if (targetUser.isEmpty) return;

      final targetUserId = targetUser['id'].toString();

      final prefs = await SharedPreferences.getInstance();
      final key = 'thread_notifications_$targetUserId';
      final existingJson = prefs.getString(key);

      List<Map<String, dynamic>> notifications = [];
      if (existingJson != null) {
        notifications = List<Map<String, dynamic>>.from(json.decode(existingJson));
      }

      notifications.insert(0, notification);

      if (notifications.length > 100) {
        notifications = notifications.sublist(0, 100);
      }

      await prefs.setString(key, json.encode(notifications));

      print('🔔 Added thread like notification for $targetUsername from ${notification['username']}');

      if (authService.currentUser?['id'].toString() == targetUserId) {
        _threadNotifications.clear();
        _threadNotifications.addAll(notifications);
        notifyListeners();
      }
    } catch (e) {
      print('Error adding thread notification: $e');
    }
  }

  void toggleRepost(String postId) {
    print('=== TOGGLE THREAD REPOST ===');
    print('PostId: $postId');

    if (_currentUsername == null) {
      if (_authService != null && _authService!.currentUser != null) {
        _currentUsername = _authService!.currentUser!['username'];
        print('ThreadProvider: Set username from AuthService fallback: $_currentUsername');
      } else {
        print('ERROR: No user logged in - cannot repost');
        return;
      }
    }

    final index = _threadPosts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _threadPosts[index];
      final newRepostState = !post.isReposted;
      final postOwnerUsername = post.username.replaceFirst('@', '');

      _threadPosts[index] = post.copyWith(
        repostCount: newRepostState ? post.repostCount + 1 : post.repostCount - 1,
        isReposted: newRepostState,
      );

      if (newRepostState) {
        // Check if already exists to avoid duplicates
        final alreadyExists = _userRepostedThreads.any((p) => p.id == postId);
        if (!alreadyExists) {
          _userRepostedThreads.add(_threadPosts[index]);
        }
        print('Thread reposted by $_currentUsername: ${post.id}');

        // Add notification for the POST OWNER (not current user)
        if (postOwnerUsername != _currentUsername) {
          _addThreadNotificationForUser(
            targetUsername: postOwnerUsername,
            notification: {
              'id': DateTime.now().millisecondsSinceEpoch.toString(),
              'type': 'repost',
              'username': _currentUsername,
              'postId': postId,
              'postContent': post.content.length > 50
                  ? '${post.content.substring(0, 50)}...'
                  : post.content,
              'postType': 'THREAD',
              'timestamp': DateTime.now(),
              'isRead': false,
            },
          );
          print('🔔 Added thread repost notification: $_currentUsername reposted $postOwnerUsername\'s thread');
        }
      } else {
        _userRepostedThreads.removeWhere((p) => p.id == postId);
        print('Thread unreposted by $_currentUsername: ${post.id}');
      }

      notifyListeners();
    }
  }

  // ===== NOTIFICATION METHODS - ADD INSIDE THE CLASS =====

  int getUnreadThreadNotificationCount() {
    return _threadNotifications.where((n) => n['isRead'] == false).length;
  }

  void markThreadNotificationAsRead(String notificationId) {
    final index = _threadNotifications.indexWhere((n) => n['id'] == notificationId);
    if (index != -1) {
      _threadNotifications[index]['isRead'] = true;
      notifyListeners();
    }
  }

  void markAllThreadNotificationsAsRead() {
    for (var notification in _threadNotifications) {
      notification['isRead'] = true;
    }
    notifyListeners();
  }

  // ===== GETTERS =====
  int getUserRepostedThreadsCount() {
    return _userRepostedThreads.length;
  }

  int getTotalRepostsCount() {
    return _userRepostedThreads.length;
  }

  List<ThreadPost> getLikedThreads() {
    return _userLikedThreads;
  }

  List<ThreadPost> getRepostedThreads() {
    return _userRepostedThreads;
  }

  bool isThreadReposted(String postId) {
    return _userRepostedThreads.any((post) => post.id == postId);
  }

  ThreadPost? getThreadById(String postId) {
    try {
      return _threadPosts.firstWhere((p) => p.id == postId);
    } catch (e) {
      return null;
    }
  }
}
