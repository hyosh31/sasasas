import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/post_model.dart';
import '../utils/colors.dart';
import '../services/local_music_service.dart';
import '../services/auth_service.dart';

class PostProvider extends ChangeNotifier {
  List<PostModel> _posts = [];
  PostModel? _currentPlayingPost;
  final List<PostModel> _userReposts = [];
  final List<PostModel> _userLikedPosts = [];
  final List<Map<String, dynamic>> _notifications = [];

  bool _isPlaying = false;
  double _currentProgress = 0.0;
  Duration _currentPosition = Duration.zero;
  Duration _totalDuration = const Duration(seconds: 180);

  // Flags for seek handling
  bool _isSeeking = false;
  Timer? _seekDebounceTimer;
  double _pendingSeekValue = 0.0;

  // Audio Player
  AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlayerInitialized = false;

  // Local Music Service
  final LocalMusicService _localMusicService = LocalMusicService();

  List<PostModel> get posts => _posts;
  PostModel? get currentPlayingPost => _currentPlayingPost;
  List<PostModel> get userReposts => _userReposts;
  List<PostModel> get userLikedPosts => _userLikedPosts;
  List<Map<String, dynamic>> get notifications => _notifications;
  bool get isPlaying => _isPlaying;
  double get currentProgress => _currentProgress;
  Duration get currentPosition => _currentPosition;
  Duration get totalDuration => _totalDuration;
  AudioPlayer get audioPlayer => _audioPlayer;

  LocalMusicService get localMusicService => _localMusicService;

  PostProvider() {
    _initAudioPlayer();
    _loadNotificationsForCurrentUser();
  }

  void _initAudioPlayer() {
    if (_isPlayerInitialized) return;

    try {
      _audioPlayer.setReleaseMode(ReleaseMode.stop);
      _audioPlayer.setPlayerMode(PlayerMode.lowLatency);

      _audioPlayer.onPositionChanged.listen((position) {
        if (_isPlaying && !_isSeeking && _currentPlayingPost != null) {
          _currentPosition = position;
          _currentProgress = _totalDuration.inMilliseconds > 0
              ? position.inMilliseconds / _totalDuration.inMilliseconds
              : 0.0;
          notifyListeners();
        }
      });

      _audioPlayer.onPlayerComplete.listen((event) {
        _onSongComplete();
      });

      _audioPlayer.onDurationChanged.listen((duration) {
        _totalDuration = duration;
        notifyListeners();
      });

      _audioPlayer.onPlayerStateChanged.listen((state) {
        debugPrint('Player state changed: $state');
        if (state == PlayerState.completed) {
          _onSongComplete();
        }
        notifyListeners();
      });

      _isPlayerInitialized = true;
      debugPrint('✅ Audio player initialized successfully');
    } catch (e) {
      debugPrint('❌ Error initializing audio player: $e');
    }
  }

  void _onSongComplete() {
    _isPlaying = false;
    if (_currentPlayingPost != null) {
      final index = _posts.indexWhere((p) => p.id == _currentPlayingPost!.id);
      if (index != -1) {
        _posts[index] = _posts[index].copyWith(isPlaying: false);
      }
    }
    _currentPlayingPost = null;
    _currentPosition = Duration.zero;
    _currentProgress = 0.0;
    notifyListeners();
  }

  void _stopPlayback() {
    _isPlaying = false;
    if (_currentPlayingPost != null) {
      final index = _posts.indexWhere((p) => p.id == _currentPlayingPost!.id);
      if (index != -1) {
        _posts[index] = _posts[index].copyWith(isPlaying: false);
      }
    }
    _currentPlayingPost = null;
    _currentPosition = Duration.zero;
    _currentProgress = 0.0;
    _audioPlayer.stop();
    notifyListeners();
  }

  @override
  void dispose() {
    _seekDebounceTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void createPost({
    required String songTitle,
    required String artist,
    String? caption,
    String? username,
    String? userAvatar,
    String? postType,
    Map<String, dynamic>? spotifyTrack,
    String? localAssetPath,
  }) {
    debugPrint('=== CREATE POST ===');
    debugPrint('Song: $songTitle');
    debugPrint('Artist: $artist');
    debugPrint('LocalAssetPath: $localAssetPath');

    final finalUsername = username ?? '@${artist.toLowerCase().replaceAll(' ', '')}';
    final finalUserAvatar = userAvatar ?? artist[0].toUpperCase();

    final newPost = PostModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: finalUsername,
      userAvatar: finalUserAvatar,
      songTitle: songTitle,
      artist: artist,
      caption: caption,
      timestamp: DateTime.now(),
      postType: postType ?? 'MUSIC',
      likes: 0,
      comments: 0,
      reposts: 0,
      isLiked: false,
      isPlaying: false,
      isReposted: false,
      commentsList: [],
      localAssetPath: localAssetPath,
    );

    _posts.insert(0, newPost);
    debugPrint('✅ Post created with ID: ${newPost.id}');

    notifyListeners();
  }

  Future<void> playOrCreateSong({
    required String songTitle,
    required String artist,
    required String? localAssetPath,
    String? username,
    String? userAvatar,
    BuildContext? context,
  }) async {
    debugPrint('=== PLAY OR CREATE SONG ===');
    debugPrint('Title: $songTitle');
    debugPrint('Artist: $artist');
    debugPrint('AssetPath: $localAssetPath');

    PostModel? existingPost;
    try {
      existingPost = _posts.firstWhere(
            (p) => p.songTitle == songTitle && p.artist == artist,
      );
      debugPrint('Found existing post: ${existingPost.id}');
    } catch (e) {
      debugPrint('No existing post found');
    }

    if (existingPost != null && context != null) {
      await togglePlay(existingPost.id, context);
    } else if (localAssetPath != null) {
      final finalUsername = username ?? '@${artist.toLowerCase().replaceAll(' ', '')}';
      final finalUserAvatar = userAvatar ?? artist[0].toUpperCase();

      createPost(
        songTitle: songTitle,
        artist: artist,
        caption: '🎵 Now playing',
        username: finalUsername,
        userAvatar: finalUserAvatar,
        postType: 'MUSIC',
        localAssetPath: localAssetPath,
      );

      await Future.delayed(const Duration(milliseconds: 200));

      if (context != null) {
        try {
          final newPost = _posts.firstWhere(
                (p) => p.songTitle == songTitle && p.artist == artist,
          );
          debugPrint('Playing new post: ${newPost.id}');
          await togglePlay(newPost.id, context);
        } catch (e) {
          debugPrint('ERROR: Cannot find new post: $e');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error playing $songTitle'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      }
    } else {
      debugPrint('Song has no assetPath - not available offline');
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('⚠️ $songTitle is not available offline'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  // ===== MAIN TOGGLE PLAY METHOD - IMPROVED =====
  Future<void> togglePlay(String postId, BuildContext context) async {
    if (!_isPlayerInitialized) {
      _initAudioPlayer();
      await Future.delayed(const Duration(milliseconds: 200));
    }

    final index = _posts.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final post = _posts[index];

    if (post.postType != 'MUSIC') {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Only music posts can be played'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // If same post is playing, toggle pause/play
    if (_currentPlayingPost != null && _currentPlayingPost!.id == postId) {
      if (_isPlaying) {
        await _audioPlayer.pause();
        _isPlaying = false;
      } else {
        await _audioPlayer.resume();
        _isPlaying = true;
      }
      _posts[index] = post.copyWith(isPlaying: _isPlaying);
      notifyListeners();
      return;
    }

    // Stop current playback
    await _resetAudioPlayer();

    // Clear current playing state
    _isPlaying = false;
    _currentPlayingPost = null;
    _currentPosition = Duration.zero;
    _currentProgress = 0.0;
    notifyListeners();

    try {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Loading ${post.songTitle}...'),
            duration: const Duration(milliseconds: 500),
            backgroundColor: Colors.teal.shade200,
          ),
        );
      }

      await Future.delayed(const Duration(milliseconds: 100));

      // Play the audio
      if (post.hasLocalAsset && post.localAssetPath != null) {
        debugPrint('🎵 Playing local asset: ${post.localAssetPath}');

        // Verify asset exists first
        try {
          final bytes = await rootBundle.load(post.localAssetPath!);
          debugPrint('✅ Asset found! Size: ${bytes.lengthInBytes} bytes');
        } catch (e) {
          debugPrint('❌ Asset not found: $e');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('File not found: ${post.localAssetPath}'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        String assetPath = post.localAssetPath!.replaceFirst('assets/', '');
        await _audioPlayer.play(AssetSource(assetPath));
        debugPrint('✅ Local asset playback started');
      } else {
        // Fallback to test audio URLs if no local asset
        const Map<String, String> testAudioUrls = {
          '1': 'https://www.learningcontainer.com/wp-content/uploads/2020/02/Kalimba.mp3',
          '2': 'https://www.learningcontainer.com/wp-content/uploads/2020/02/Sample-MP3-File-For-Testing.mp3',
          '3': 'https://www.learningcontainer.com/wp-content/uploads/2020/02/Sample-5-Minute-MP3-File.mp3',
        };

        String audioUrl = testAudioUrls[post.id] ?? testAudioUrls['1']!;
        await _audioPlayer.play(UrlSource(audioUrl));
        debugPrint('🎵 Streaming from URL');
      }

      await Future.delayed(const Duration(milliseconds: 300));

      final duration = await _audioPlayer.getDuration();
      if (duration != null && duration.inMilliseconds > 0) {
        _totalDuration = duration;
      }

      _isPlaying = true;
      _currentPlayingPost = post;
      _posts[index] = post.copyWith(isPlaying: true);

      notifyListeners();

    } catch (e) {
      debugPrint('❌ Error playing: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Cannot play: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      _isPlaying = false;
      _currentPlayingPost = null;
      notifyListeners();
    }
  }

  // Helper method to reset audio player completely - IMPROVED
  Future<void> _resetAudioPlayer() async {
    try {
      await _audioPlayer.stop();
      await _audioPlayer.dispose();
      _audioPlayer = AudioPlayer();
      _isPlayerInitialized = false;
      _initAudioPlayer();
      await Future.delayed(const Duration(milliseconds: 150));
    } catch (e) {
      debugPrint('Error resetting audio player: $e');
    }
  }

  // ===== SEEK METHOD =====
  Future<void> seekTo(double progress) async {
    if (_currentPlayingPost == null) return;

    _seekDebounceTimer?.cancel();
    _pendingSeekValue = progress.clamp(0.0, 1.0);

    _currentProgress = _pendingSeekValue;
    _currentPosition = Duration(
      milliseconds: (_totalDuration.inMilliseconds * _pendingSeekValue).round(),
    );
    notifyListeners();

    _seekDebounceTimer = Timer(const Duration(milliseconds: 100), () async {
      if (_isSeeking) return;
      _isSeeking = true;

      try {
        final newPosition = Duration(
          milliseconds: (_totalDuration.inMilliseconds * _pendingSeekValue).round(),
        );
        debugPrint('🎵 Seeking to: ${_formatDuration(newPosition)}');
        await _audioPlayer.seek(newPosition);
      } catch (e) {
        debugPrint('❌ Error seeking: $e');
      } finally {
        _isSeeking = false;
      }
    });
  }

  // ===== SKIP TO NEXT - USING FULL MUSIC CATALOG =====
  Future<void> skipToNext() async {
    if (_currentPlayingPost == null) return;

    // Get ALL music from your catalog (not just posts)
    final allMusic = getAllLocalMusic();

    if (allMusic.isEmpty) return;

    // Find the current song in the catalog
    int currentIndex = -1;
    for (int i = 0; i < allMusic.length; i++) {
      if (allMusic[i]['title'] == _currentPlayingPost!.songTitle &&
          allMusic[i]['artist'] == _currentPlayingPost!.artist) {
        currentIndex = i;
        break;
      }
    }

    if (currentIndex == -1) return;

    // Calculate next index (loop to beginning if at end)
    int nextIndex = (currentIndex + 1) % allMusic.length;
    final nextSong = allMusic[nextIndex];

    debugPrint('⏭️ Skipping to next: ${nextSong['title']} by ${nextSong['artist']}');

    // Play the next song from the catalog
    await _playSongFromCatalog(nextSong);
  }

  // ===== SKIP TO PREVIOUS - USING FULL MUSIC CATALOG =====
  Future<void> skipToPrevious() async {
    if (_currentPlayingPost == null) return;

    // Get ALL music from your catalog
    final allMusic = getAllLocalMusic();

    if (allMusic.isEmpty) return;

    // Find the current song in the catalog
    int currentIndex = -1;
    for (int i = 0; i < allMusic.length; i++) {
      if (allMusic[i]['title'] == _currentPlayingPost!.songTitle &&
          allMusic[i]['artist'] == _currentPlayingPost!.artist) {
        currentIndex = i;
        break;
      }
    }

    if (currentIndex == -1) return;

    // Calculate previous index (loop to end if at beginning)
    int prevIndex = currentIndex - 1;
    if (prevIndex < 0) {
      prevIndex = allMusic.length - 1;
    }
    final prevSong = allMusic[prevIndex];

    debugPrint('⏮️ Skipping to previous: ${prevSong['title']} by ${prevSong['artist']}');

    // Play the previous song from the catalog
    await _playSongFromCatalog(prevSong);
  }

  // NEW: Helper method to play a song from the catalog
  Future<void> _playSongFromCatalog(Map<String, dynamic> song) async {
    try {
      // Stop current playback
      await _audioPlayer.stop();

      // Reset states
      _isPlaying = false;
      _currentPlayingPost = null;
      _currentPosition = Duration.zero;
      _currentProgress = 0.0;

      // Clear playing state from current post
      if (_currentPlayingPost != null) {
        final currentIndex = _posts.indexWhere((p) => p.id == _currentPlayingPost!.id);
        if (currentIndex != -1) {
          _posts[currentIndex] = _posts[currentIndex].copyWith(isPlaying: false);
        }
      }

      notifyListeners();

      // Small delay to ensure cleanup
      await Future.delayed(const Duration(milliseconds: 100));

      // Create or find existing post for this song
      PostModel? existingPost;
      try {
        existingPost = _posts.firstWhere(
              (p) => p.songTitle == song['title'] && p.artist == song['artist'],
        );
      } catch (e) {
        existingPost = null;
      }

      if (existingPost != null) {
        // Use existing post
        if (navigatorKey.currentContext != null) {
          await togglePlay(existingPost.id, navigatorKey.currentContext!);
        }
      } else {
        // Create new post for the song
        final newPost = PostModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          username: '@${song['artist'].toLowerCase().replaceAll(' ', '')}',
          userAvatar: song['artist'][0].toUpperCase(),
          songTitle: song['title'],
          artist: song['artist'],
          caption: '🎵 Now playing',
          timestamp: DateTime.now(),
          postType: 'MUSIC',
          likes: 0,
          comments: 0,
          reposts: 0,
          isLiked: false,
          isPlaying: false,
          isReposted: false,
          commentsList: [],
          localAssetPath: song['assetPath'],
        );

        _posts.insert(0, newPost);
        notifyListeners();

        await Future.delayed(const Duration(milliseconds: 200));

        if (navigatorKey.currentContext != null) {
          await togglePlay(newPost.id, navigatorKey.currentContext!);
        }
      }
    } catch (e) {
      debugPrint('Error playing song from catalog: $e');
      if (navigatorKey.currentContext != null) {
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            content: Text('Error playing song: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatDuration(Duration duration) {
    if (duration.inMilliseconds <= 0) return '0:00';
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  Future<void> playPause() async {
    if (_currentPlayingPost != null) {
      if (_isPlaying) {
        await _audioPlayer.pause();
        _isPlaying = false;
      } else {
        await _audioPlayer.resume();
        _isPlaying = true;
      }
      notifyListeners();
    }
  }

  Future<void> stop() async {
    await _audioPlayer.stop();
    _stopPlayback();
  }

  // lib/providers/post_provider.dart - Update toggleLike

  void toggleLike(String postId) {
    final index = _posts.indexWhere((p) => p.id == postId);

    if (index != -1) {
      final post = _posts[index];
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
        _posts[index] = post.copyWith(isLiked: false, likes: post.likes - 1);
        _userLikedPosts.removeWhere((p) => p.id == postId);

        // Remove notification
        _notifications.removeWhere((n) =>
        n['postId'] == postId &&
            n['username'] == currentUsername &&
            n['type'] == 'like'
        );
      } else {
        // Like
        _posts[index] = post.copyWith(isLiked: true, likes: post.likes + 1);
        _userLikedPosts.add(_posts[index]);

        // Add notification for the POST OWNER (not current user)
        _addNotificationForUser(
          targetUsername: postUsername,
          notification: {
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'type': 'like',
            'username': currentUsername,
            'postId': postId,
            'postContent': post.songTitle,
            'postType': post.postType,
            'timestamp': DateTime.now(),
            'isRead': false,
          },
        );
      }
      notifyListeners();
    }
  }

  // Add this method to save notifications for a specific user
  Future<void> _addNotificationForUser({
    required String targetUsername,
    required Map<String, dynamic> notification,
  }) async {
    try {
      final authService = AuthService();
      final users = await authService.getAllUsers();

      // Find the target user
      final targetUser = users.firstWhere(
            (u) => u['username'] == targetUsername,
        orElse: () => {},
      );

      if (targetUser.isEmpty) return;

      final targetUserId = targetUser['id'].toString();

      // Save to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final key = 'notifications_$targetUserId';
      final existingJson = prefs.getString(key);

      List<Map<String, dynamic>> notifications = [];
      if (existingJson != null) {
        notifications = List<Map<String, dynamic>>.from(json.decode(existingJson));
      }

      notifications.insert(0, notification);

      // Keep only last 100 notifications
      if (notifications.length > 100) {
        notifications = notifications.sublist(0, 100);
      }

      await prefs.setString(key, json.encode(notifications));

      print('🔔 Added like notification for $targetUsername from ${notification['username']}');

      // If the target user is currently logged in, update their notifications
      if (authService.currentUser?['id'].toString() == targetUserId) {
        _notifications.clear();
        _notifications.addAll(notifications);
        notifyListeners();
      }
    } catch (e) {
      print('Error adding notification: $e');
    }
  }

  void toggleRepost(String postId, {String? quote}) {
    debugPrint('=== TOGGLE REPOST ===');
    debugPrint('PostId: $postId');

    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _posts[index];
      final authService = AuthService();
      final currentUsername = authService.currentUser?['username'] ?? 'unknown';
      final postOwnerUsername = post.username.replaceFirst('@', '');

      if (post.isReposted) {
        // Unreposted
        _posts[index] = post.copyWith(
          isReposted: false,
          reposts: post.reposts - 1,
        );
        _userReposts.removeWhere((p) => p.id == postId);
      } else {
        // Reposted
        _posts[index] = post.copyWith(
          isReposted: true,
          reposts: post.reposts + 1,
        );
        _userReposts.add(_posts[index]);

        // Add notification for the POST OWNER (not current user)
        if (postOwnerUsername != currentUsername) {
          _addNotificationForUser(
            targetUsername: postOwnerUsername,
            notification: {
              'id': DateTime.now().millisecondsSinceEpoch.toString(),
              'type': 'repost',
              'username': currentUsername,
              'postId': postId,
              'postContent': post.songTitle,
              'postType': post.postType,
              'timestamp': DateTime.now(),
              'isRead': false,
            },
          );
          print('🔔 Added repost notification: $currentUsername reposted $postOwnerUsername\'s post "${post.songTitle}"');
        }
      }
      notifyListeners();
    }
  }

  void addComment(String postId, String text, {String? replyToCommentId, String? username}) {
    final index = _posts.indexWhere((p) => p.id == postId);
    if (index != -1) {
      final post = _posts[index];
      String commentUsername = username ?? '@anonymous';

      String userAvatar;
      if (commentUsername.length > 1) {
        if (commentUsername.startsWith('@')) {
          userAvatar = commentUsername.length > 1 ? commentUsername[1].toUpperCase() : 'U';
        } else {
          userAvatar = commentUsername[0].toUpperCase();
        }
      } else {
        userAvatar = commentUsername.isNotEmpty ? commentUsername[0].toUpperCase() : 'U';
      }

      final newComment = Comment(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        username: commentUsername,
        userAvatar: userAvatar,
        text: text,
        timestamp: DateTime.now(),
      );

      _posts[index] = post.copyWith(
        comments: post.comments + 1,
        commentsList: [...post.commentsList, newComment],
      );

      // Get current user and post owner
      final authService = AuthService();
      final currentUsername = authService.currentUser?['username'] ?? 'unknown';
      final postOwnerUsername = post.username.replaceFirst('@', '');

      // Add notification for the POST OWNER (not current user)
      if (postOwnerUsername != currentUsername) {
        _addNotificationForUser(
          targetUsername: postOwnerUsername,
          notification: {
            'id': DateTime.now().millisecondsSinceEpoch.toString(),
            'type': 'comment',
            'username': currentUsername,
            'postId': postId,
            'postContent': post.songTitle,
            'commentText': text.length > 30 ? '${text.substring(0, 30)}...' : text,
            'postType': post.postType,
            'timestamp': DateTime.now(),
            'isRead': false,
          },
        );
      }

      notifyListeners();
    }
  }

  void toggleCommentLike(String postId, String commentId) {
    final postIndex = _posts.indexWhere((p) => p.id == postId);
    if (postIndex != -1) {
      final post = _posts[postIndex];
      final commentIndex = post.commentsList.indexWhere((c) => c.id == commentId);
      if (commentIndex != -1) {
        final comment = post.commentsList[commentIndex];
        if (comment.isLiked) {
          comment.likes--;
          comment.isLiked = false;
        } else {
          comment.likes++;
          comment.isLiked = true;
        }
        notifyListeners();
      }
    }
  }

  void toggleReplyLike(String postId, String commentId, String replyId) {
    final postIndex = _posts.indexWhere((p) => p.id == postId);
    if (postIndex != -1) {
      final post = _posts[postIndex];
      final commentIndex = post.commentsList.indexWhere((c) => c.id == commentId);
      if (commentIndex != -1) {
        final comment = post.commentsList[commentIndex];
        final replyIndex = comment.replies.indexWhere((r) => r.id == replyId);
        if (replyIndex != -1) {
          final reply = comment.replies[replyIndex];
          if (reply.isLiked) {
            reply.likes--;
            reply.isLiked = false;
          } else {
            reply.likes++;
            reply.isLiked = true;
          }
          notifyListeners();
        }
      }
    }
  }

  int getUserRepostsCount() => _userReposts.length;
  int getUserLikedCount() => _userLikedPosts.length;

  List<Map<String, dynamic>> searchLocalMusic(String query) {
    return _localMusicService.searchMusic(query);
  }

  List<Map<String, dynamic>> getAllLocalMusic() {
    return _localMusicService.getAllMusic();
  }

  // Helper method to get album art by song
  String? getAlbumArtBySong(String title, String artist) {
    final allMusic = getAllLocalMusic();
    try {
      final song = allMusic.firstWhere(
            (s) => s['title'] == title && s['artist'] == artist,
        orElse: () => {},
      );
      if (song.isNotEmpty && song['coverType'] == 'image') {
        return song['coverArt'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // ===== NOTIFICATION METHODS =====

  // Load notifications for current user
  Future<void> _loadNotificationsForCurrentUser() async {
    try {
      final authService = AuthService();
      final currentUser = authService.currentUser;

      if (currentUser == null) return;

      final prefs = await SharedPreferences.getInstance();
      final key = 'notifications_${currentUser['id']}';
      final notificationsJson = prefs.getString(key);

      if (notificationsJson != null) {
        _notifications.clear();
        _notifications.addAll(List<Map<String, dynamic>>.from(json.decode(notificationsJson)));
        print('📱 Loaded ${_notifications.length} notifications for ${currentUser['username']}');
      }
    } catch (e) {
      print('Error loading notifications: $e');
    }
  }

  int getUnreadNotificationCount() {
    return _notifications.where((n) => n['isRead'] == false).length;
  }

  void markNotificationAsRead(String notificationId) {
    final index = _notifications.indexWhere((n) => n['id'] == notificationId);
    if (index != -1) {
      _notifications[index]['isRead'] = true;
      notifyListeners();
    }
  }

  void markAllNotificationsAsRead() {
    for (var notification in _notifications) {
      notification['isRead'] = true;
    }
    notifyListeners();
  }

  void addFollowNotification({required String followerUsername, required String targetUserId}) {
    _addNotificationForUser(
      targetUsername: followerUsername, // This should be the target user's username
      notification: {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'type': 'follow',
        'username': followerUsername,
        'postId': '',
        'postContent': '',
        'postType': 'FOLLOW',
        'timestamp': DateTime.now(),
        'isRead': false,
      },
    );
  }
}

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();