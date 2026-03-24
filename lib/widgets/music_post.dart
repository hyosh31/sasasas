// lib/widgets/music_post.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/colors.dart';
import '../models/post_model.dart';
import '../providers/post_provider.dart';
import '../services/auth_service.dart';
import '../services/follow_service.dart';
import 'comments_sheet.dart';
import 'repost_sheet.dart';
import '../screens/quote_post_screen.dart';

class MusicPost extends StatelessWidget {
  final PostModel post;

  const MusicPost({super.key, required this.post});

  // ===== CHECK IF POST IS FROM CURRENT USER =====
  bool _isOwnPost(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final currentUsername = authService.currentUser?['username'] ?? '';

    // Compare usernames (with or without @)
    final postUsername = post.username.replaceFirst('@', '');
    return postUsername == currentUsername;
  }

  void _showOptionsMenu(BuildContext context) async {
    final followService = Provider.of<FollowService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    
    // Find target user ID by username
    String? targetUserId;
    try {
      final users = await authService.getAllUsers();
      final String searchUsername = post.username.replaceFirst('@', '').toLowerCase();
      
      final targetUser = users.firstWhere(
        (u) => u['username'].toString().replaceFirst('@', '').toLowerCase() == searchUsername,
        orElse: () => {},
      );
      
      if (targetUser.isNotEmpty) {
        targetUserId = targetUser['id'].toString();
      } else {
        // Mock fallback for gym_rat and other default users
        targetUserId = searchUsername;
      }
    } catch (e) {
      targetUserId = post.username.replaceFirst('@', '').toLowerCase();
    }

    final isFollowing = followService.isFollowing(targetUserId!);

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).padding.bottom),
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
            
            if (!_isOwnPost(context))
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.spotifyGreen.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFollowing ? Icons.person_remove : Icons.person_add, 
                    color: AppColors.spotifyGreen,
                    size: 28,
                  ),
                ),
                title: Text(
                  isFollowing ? 'Unfollow @${post.username}' : 'Follow @${post.username}', 
                  style: const TextStyle(
                    color: Colors.white, 
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  )
                ),
                subtitle: Text(
                  isFollowing ? 'Stop seeing their posts' : 'See their posts in your feed',
                  style: const TextStyle(color: Colors.grey),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  if (isFollowing) {
                    await followService.unfollowUser(targetUserId!);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Unfollowed @${post.username}'), 
                          backgroundColor: Colors.grey[800],
                          behavior: SnackBarBehavior.floating,
                        )
                      );
                    }
                  } else {
                    await followService.followUser(targetUserId!);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Following @${post.username}'), 
                          backgroundColor: AppColors.spotifyGreen,
                          behavior: SnackBarBehavior.floating,
                        )
                      );
                    }
                  }
                },
              ),
            
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PostProvider>(
      builder: (context, postProvider, child) {
        if (postProvider == null) {
          return const SizedBox.shrink();
        }

        final bool isOwnPost = _isOwnPost(context);

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar with post type indicator
              Stack(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: _getAvatarColor(post.postType),
                    child: Text(
                      post.userAvatar,
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                  if (post.postType == 'MUSIC')
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: AppColors.spotifyGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.music_note,
                          color: Colors.black,
                          size: 12,
                        ),
                      ),
                    ),
                  if (post.postType == 'THREAD')
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.chat,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),

              // Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Username and timestamp with "You" badge
                    Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Text(
                                post.username,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              if (isOwnPost) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[700],
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Text(
                                    'You',
                                    style: TextStyle(color: Colors.white, fontSize: 10),
                                  ),
                                ),
                              ],
                              const SizedBox(width: 8),
                              Text(
                                _getTimeAgo(post.timestamp),
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // 3 DOTS FOR MUSIC POST TOO
                        IconButton(
                          icon: const Icon(Icons.more_horiz, color: Colors.grey, size: 20),
                          onPressed: () => _showOptionsMenu(context),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),

                    // Title and artist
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

                    // Caption (if any)
                    if (post.caption != null && post.caption!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          post.caption!,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Action buttons
                    Row(
                      children: [
                        // Play button for music posts only
                        if (post.postType == 'MUSIC')
                          IconButton(
                            icon: Icon(
                              post.isPlaying ? Icons.pause_circle : Icons.play_circle,
                              color: post.isPlaying
                                  ? AppColors.spotifyGreen
                                  : Colors.white,
                              size: 32,
                            ),
                            onPressed: () async {
                              await postProvider.togglePlay(post.id, context);
                            },
                          ),

                        // Like button
                        IconButton(
                          icon: Icon(
                            post.isLiked ? Icons.favorite : Icons.favorite_border,
                            color: isOwnPost
                                ? Colors.grey[600]  // Grey out for own posts
                                : (post.isLiked ? Colors.red : Colors.white),
                            size: 24,
                          ),
                          onPressed: isOwnPost
                              ? null  // Disable for own posts
                              : () {
                            postProvider.toggleLike(post.id);
                          },
                        ),

                        // Comment button
                        IconButton(
                          icon: const Icon(Icons.chat_bubble_outline, size: 24),
                          onPressed: () => _showCommentsSheet(context),
                        ),

                        // REPOST BUTTON - Disabled for own posts
                        IconButton(
                          icon: Icon(
                            post.isReposted ? Icons.repeat : Icons.repeat_outlined,
                            color: isOwnPost
                                ? Colors.grey[600]
                                : (post.isReposted ? AppColors.spotifyGreen : Colors.white),
                            size: 24,
                          ),
                          onPressed: isOwnPost
                              ? () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('You cannot repost your own post'),
                                backgroundColor: Colors.orange,
                                duration: const Duration(seconds: 1),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                            );
                          }
                              : () => _showRepostSheet(context),
                        ),
                      ],
                    ),

                    // Mini player indicator (for currently playing music)
                    if (post.isPlaying && post.postType == 'MUSIC')
                      Container(
                        margin: const EdgeInsets.only(top: 8),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.spotifyGreen.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.play_arrow,
                              color: AppColors.spotifyGreen,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Now Playing',
                              style: TextStyle(
                                color: AppColors.spotifyGreen,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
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
        );
      },
    );
  }

  Color _getAvatarColor(String postType) {
    switch (postType) {
      case 'MUSIC':
        return Colors.pink;
      case 'THREAD':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'now';
    }
  }

  void _showCommentsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) =>
          CommentsSheet(
            postId: post.id,
            comments: post.commentsList,
          ),
    );
  }

  void _showRepostSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => RepostSheet(
        onRepost: () {
          final postProvider = Provider.of<PostProvider>(context, listen: false);
          postProvider.toggleRepost(post.id);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✓ Reposted!'),
              backgroundColor: AppColors.spotifyGreen,
              duration: Duration(seconds: 1),
            ),
          );
        },
        onQuote: () {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => QuotePostScreen(originalPost: post),
            ),
          );
        },
      ),
    );
  }
}