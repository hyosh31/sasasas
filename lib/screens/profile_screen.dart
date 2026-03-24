// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../utils/colors.dart';
import '../services/auth_service.dart';
import '../services/follow_service.dart';
import '../providers/post_provider.dart';
import '../providers/thread_provider.dart';
import '../models/post_model.dart';
import '../models/thread_post.dart';
import '../widgets/thread_card.dart';
import 'edit_profile_screen.dart';
import 'login_screen.dart';
import 'follow_list_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  bool _activityStatusEnabled = true;
  bool _privateAccountEnabled = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadUserSettings();
  }

  Future<void> _loadUserSettings() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _activityStatusEnabled = prefs.getBool('activity_status') ?? true;
        _privateAccountEnabled = prefs.getBool('private_account') ?? false;
      });
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Helper to get album art
  String? _getAlbumArt(PostModel song, BuildContext context) {
    final postProvider = Provider.of<PostProvider>(context, listen: false);
    final allMusic = postProvider.getAllLocalMusic();

    for (var music in allMusic) {
      if (music['title'] == song.songTitle && music['artist'] == song.artist) {
        if (music['coverType'] == 'image' && music['coverArt'] != null) {
          return music['coverArt'];
        }
      }
    }
    return null;
  }

  // Helper method for time ago
  String _getTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    if (difference.inDays > 0) return '${difference.inDays}d';
    if (difference.inHours > 0) return '${difference.inHours}h';
    if (difference.inMinutes > 0) return '${difference.inMinutes}m';
    return 'now';
  }

  // ===== LIKED CONTENT TAB - Shows both music and thread posts =====
  Widget _buildLikedContentTab(List<dynamic> likedPosts) {
    if (likedPosts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.favorite_border,
              size: 80,
              color: Colors.grey[800],
            ),
            const SizedBox(height: 16),
            Text(
              'No liked posts',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the heart icon on posts you love',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: likedPosts.length,
      itemBuilder: (context, index) {
        final post = likedPosts[index];

        if (post is PostModel) {
          // Music post - Simplified card
          final albumArt = _getAlbumArt(post, context);
          return GestureDetector(
            onTap: () {
              final postProvider = Provider.of<PostProvider>(context, listen: false);
              postProvider.togglePlay(post.id, context);
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  // Album art
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.pink,
                      image: albumArt != null
                          ? DecorationImage(
                        image: AssetImage(albumArt),
                        fit: BoxFit.cover,
                      )
                          : null,
                    ),
                    child: albumArt == null
                        ? Center(
                      child: Text(
                        post.songTitle.isNotEmpty ? post.songTitle[0].toUpperCase() : '🎵',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  // Song info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          post.songTitle,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          post.artist,
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (post is ThreadPost) {
          // Thread post - Use full ThreadCard widget
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ThreadCard(post: post),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  // Generic tab for posts and reposts
  Widget _buildGenericPostsTab(List<dynamic> posts, String emptyTitle, String emptySubtitle) {
    if (posts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.post_add,
              size: 80,
              color: Colors.grey[800],
            ),
            const SizedBox(height: 16),
            Text(
              emptyTitle,
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              emptySubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: post is PostModel
              ? Container(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.pink,
                  child: Text(
                    post.userAvatar,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        post.songTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        post.artist,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      if (post.caption != null && post.caption!.isNotEmpty)
                        Text(
                          post.caption!,
                          style: const TextStyle(color: Colors.grey, fontSize: 12),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          )
              : ThreadCard(post: post as ThreadPost),
        );
      },
    );
  }

  Widget _buildStatColumn(String value, String label, IconData icon, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.spotifyGreen.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.spotifyGreen, size: 20),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ===== PROFILE PICTURE PREVIEW WITH ACTIVITY STATUS =====
  void _showProfilePicturePreview(ImageProvider? imageProvider, String userAvatar, String username) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            Container(
              width: double.infinity,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.7,
              ),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: AppColors.spotifyGreen,
                  width: 2,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[800]!),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.photo,
                          color: AppColors.spotifyGreen,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Profile Picture',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Hero(
                            tag: 'profile-pic-$username',
                            child: Container(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.spotifyGreen.withValues(alpha: 0.3),
                                    blurRadius: 20,
                                    spreadRadius: 5,
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: [
                                  CircleAvatar(
                                    radius: 150,
                                    backgroundColor: Colors.pink,
                                    backgroundImage: imageProvider,
                                    child: imageProvider == null
                                        ? Text(
                                      userAvatar,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 80,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    )
                                        : null,
                                  ),
                                  if (_activityStatusEnabled)
                                    Positioned(
                                      bottom: 10,
                                      right: 10,
                                      child: Container(
                                        width: 30,
                                        height: 30,
                                        decoration: BoxDecoration(
                                          color: AppColors.spotifyGreen,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.card,
                                            width: 3,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Colors.grey[800]!),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.person,
                          color: AppColors.spotifyGreen,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleLogout() async {
    final authService = Provider.of<AuthService>(context, listen: false);

    final bool? confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        title: const Text(
          'Logout',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Are you sure you want to logout?',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey[400], fontSize: 16),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Logout', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await authService.logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
        );
      }
    }
  }

  void _showSettingsMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.spotifyGreen.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.settings, color: AppColors.spotifyGreen),
                ),
                title: const Text('Settings', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: const Text('App preferences and account settings', style: TextStyle(color: Colors.grey)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  ).then((_) {
                    _loadUserSettings();
                  });
                },
              ),
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.logout, color: Colors.red),
                ),
                title: const Text('Logout', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                subtitle: const Text('Sign out of your account', style: TextStyle(color: Colors.grey)),
                onTap: () {
                  Navigator.pop(context);
                  _handleLogout();
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showFollowersList() async {
    final followService = Provider.of<FollowService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);

    final List<Map<String, dynamic>> followers = [];
    for (String userId in followService.followersList) {
      final details = await followService.getUserDetails(userId);
      followers.add(details);
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FollowListScreen(
          title: 'Followers',
          users: followers,
          onFollowTap: (user) async {
            if (user['isFollowing']) {
              await followService.followUser(user['id'].toString());
            } else {
              await followService.unfollowUser(user['id'].toString());
            }
          },
        ),
      ),
    );
  }

  Future<void> _showFollowingList() async {
    final followService = Provider.of<FollowService>(context, listen: false);

    final List<Map<String, dynamic>> following = [];
    for (String userId in followService.followingList) {
      final details = await followService.getUserDetails(userId);
      following.add(details);
    }

    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FollowListScreen(
          title: 'Following',
          users: following,
          onFollowTap: (user) async {
            if (user['isFollowing']) {
              await followService.followUser(user['id'].toString());
            } else {
              await followService.unfollowUser(user['id'].toString());
            }
          },
        ),
      ),
    );
  }

  Future<void> _refreshUserData() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.loadSavedSession();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AuthService, FollowService>(
      builder: (context, authService, followService, child) {
        final user = authService.currentUser;
        final String rawUsername = user?['username'] ?? 'spotifyuser';
        final String displayUsername = rawUsername.startsWith('@')
            ? rawUsername
            : '@$rawUsername';
        final displayName = user?['fullName'] ?? rawUsername.replaceFirst('@', '');

        String userAvatar;
        if (displayName.isNotEmpty) {
          userAvatar = displayName[0].toUpperCase();
        } else if (rawUsername.isNotEmpty) {
          userAvatar = rawUsername[0].toUpperCase();
        } else {
          userAvatar = 'U';
        }

        final bio = user?['bio'] ?? '';

        final profileImagePath = user?['profileImagePath'];
        final profileImageBase64 = user?['profileImageBase64'];

        ImageProvider? profileImage;
        if (profileImageBase64 != null && profileImageBase64.isNotEmpty) {
          try {
            final bytes = base64.decode(profileImageBase64);
            profileImage = MemoryImage(bytes);
          } catch (e) {
            debugPrint('Error decoding profile image: $e');
          }
        } else if (profileImagePath != null && profileImagePath.isNotEmpty) {
          try {
            final file = File(profileImagePath);
            if (file.existsSync()) {
              profileImage = FileImage(file);
            }
          } catch (e) {
            debugPrint('Error loading profile image: $e');
          }
        }

        return Consumer2<PostProvider, ThreadProvider>(
          builder: (context, postProvider, threadProvider, child) {
            final userMusicPosts = postProvider.posts.where((post) =>
            post.username == rawUsername ||
                post.username == '@$rawUsername').toList();

            // Filter out quotes from regular posts tab
            final userThreadPosts = threadProvider.threadPosts.where((thread) =>
            (thread.username == rawUsername || thread.username == '@$rawUsername') && 
            !thread.isQuote).toList();

            List<dynamic> allUserPosts = [];
            allUserPosts.addAll(userMusicPosts);
            allUserPosts.addAll(userThreadPosts);
            allUserPosts.sort((a, b) => b.timestamp.compareTo(a.timestamp));

            // Liked posts (music + threads)
            List<dynamic> allLikedPosts = [];
            allLikedPosts.addAll(postProvider.userLikedPosts);
            allLikedPosts.addAll(threadProvider.userLikedThreads);
            allLikedPosts.sort((a, b) => b.timestamp.compareTo(a.timestamp));

            // Reposted posts + Quoted threads
            List<dynamic> allRepostedPosts = [];
            allRepostedPosts.addAll(postProvider.userReposts);
            allRepostedPosts.addAll(threadProvider.userRepostedThreads);
            
            // Add user's own quoted threads here instead of regular posts
            final userQuotedThreads = threadProvider.threadPosts.where((thread) =>
            (thread.username == rawUsername || thread.username == '@$rawUsername') && 
            thread.isQuote).toList();
            
            allRepostedPosts.addAll(userQuotedThreads);
            allRepostedPosts.sort((a, b) => b.timestamp.compareTo(a.timestamp));

            return Scaffold(
              backgroundColor: AppColors.background,
              body: NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) {
                  return [
                    SliverAppBar(
                      expandedHeight: 320,
                      floating: false,
                      pinned: true,
                      backgroundColor: AppColors.card,
                      flexibleSpace: FlexibleSpaceBar(
                        background: Stack(
                          fit: StackFit.expand,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.spotifyGreen,
                                    AppColors.background,
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 20,
                              left: 20,
                              right: 20,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      _showProfilePicturePreview(profileImage, userAvatar, displayUsername);
                                    },
                                    child: Hero(
                                      tag: 'profile-pic-$displayUsername',
                                      child: Stack(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                color: Colors.white,
                                                width: 3,
                                              ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black.withValues(alpha: 0.3),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 5),
                                                ),
                                              ],
                                            ),
                                            child: CircleAvatar(
                                              radius: 40,
                                              backgroundColor: Colors.pink,
                                              backgroundImage: profileImage,
                                              child: profileImage == null
                                                  ? Text(
                                                userAvatar,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 30,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              )
                                                  : null,
                                            ),
                                          ),
                                          if (_activityStatusEnabled)
                                            Positioned(
                                              bottom: 2,
                                              right: 2,
                                              child: Container(
                                                width: 16,
                                                height: 16,
                                                decoration: BoxDecoration(
                                                  color: AppColors.spotifyGreen,
                                                  shape: BoxShape.circle,
                                                  border: Border.all(
                                                    color: AppColors.background,
                                                    width: 2,
                                                  ),
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  displayName,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 24,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                if (_privateAccountEnabled)
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey[800],
                                                      borderRadius: BorderRadius.circular(12),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: const [
                                                        Icon(
                                                          Icons.lock,
                                                          color: Colors.grey,
                                                          size: 12,
                                                        ),
                                                        SizedBox(width: 3),
                                                        Text(
                                                          'Private',
                                                          style: TextStyle(
                                                            color: Colors.grey,
                                                            fontSize: 10,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              displayUsername,
                                              style: TextStyle(
                                                color: Colors.white.withValues(alpha: 0.8),
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () async {
                                          final result = await Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => const EditProfileScreen(),
                                            ),
                                          );
                                          if (result == true && mounted) {
                                            await _refreshUserData();
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              SnackBar(
                                                content: Row(
                                                  children: [
                                                    Icon(Icons.check_circle, color: AppColors.spotifyGreen),
                                                    const SizedBox(width: 8),
                                                    const Expanded(child: Text('Your profile has been updated!')),
                                                  ],
                                                ),
                                                backgroundColor: AppColors.card,
                                                behavior: SnackBarBehavior.floating,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                                                duration: const Duration(seconds: 2),
                                              ),
                                            );
                                          }
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: Colors.white.withValues(alpha: 0.3),
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.edit,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      GestureDetector(
                                        onTap: _showSettingsMenu,
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: Colors.white.withValues(alpha: 0.3),
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.more_horiz,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: Container(
                        color: AppColors.background,
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _buildStatColumn(
                                  '${allUserPosts.length}',
                                  'Posts',
                                  Icons.music_note,
                                  onTap: () {
                                    _tabController.animateTo(0);
                                  },
                                ),
                                Container(
                                  height: 40,
                                  width: 1,
                                  color: Colors.grey[800],
                                ),
                                _buildStatColumn(
                                  '${followService.followersCount}',
                                  'Followers',
                                  Icons.people_outline,
                                  onTap: _showFollowersList,
                                ),
                                Container(
                                  height: 40,
                                  width: 1,
                                  color: Colors.grey[800],
                                ),
                                _buildStatColumn(
                                  '${followService.followingCount}',
                                  'Following',
                                  Icons.person_outline,
                                  onTap: _showFollowingList,
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.card,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.info_outline, color: AppColors.spotifyGreen, size: 18),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Bio',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    bio.isEmpty ? 'No bio yet' : bio,
                                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SliverPersistentHeader(
                      delegate: _SliverAppBarDelegate(
                        TabBar(
                          controller: _tabController,
                          indicatorColor: AppColors.spotifyGreen,
                          indicatorWeight: 3,
                          labelColor: AppColors.spotifyGreen,
                          unselectedLabelColor: Colors.grey,
                          tabs: const [
                            Tab(text: 'POSTS'),
                            Tab(text: 'LIKES'),
                            Tab(text: 'REPOSTS'),
                          ],
                        ),
                      ),
                      pinned: true,
                    ),
                  ];
                },
                body: TabBarView(
                  controller: _tabController,
                  children: [
                    // POSTS TAB
                    _buildGenericPostsTab(allUserPosts, 'No posts yet', 'Create your first post by tapping the + button'),
                    // LIKES TAB - Shows both music and thread posts
                    _buildLikedContentTab(allLikedPosts),
                    // REPOSTS TAB
                    _buildGenericPostsTab(allRepostedPosts, 'No reposts', 'Repost content to share with your followers'),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;

  _SliverAppBarDelegate(this._tabBar);

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColors.background,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
