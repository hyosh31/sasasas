// lib/widgets/thread_card.dart
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/thread_post.dart';
import '../utils/colors.dart';
import '../providers/thread_provider.dart';
import 'thread_comments_sheet.dart';
import 'repost_sheet.dart';
import '../services/auth_service.dart';
import '../services/follow_service.dart';
import '../screens/login_screen.dart';

class ThreadCard extends StatefulWidget {
  final ThreadPost post;

  const ThreadCard({super.key, required this.post});

  @override
  State<ThreadCard> createState() => _ThreadCardState();
}

class _ThreadCardState extends State<ThreadCard> {
  String _getTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    if (difference.inDays > 0) return '${difference.inDays}d';
    if (difference.inHours > 0) return '${difference.inHours}h';
    if (difference.inMinutes > 0) return '${difference.inMinutes}m';
    return 'now';
  }

  String _formatNumber(int number) {
    if (number >= 1000000) return '${(number / 1000000).toStringAsFixed(1)}M';
    if (number >= 1000) return '${(number / 1000).toStringAsFixed(1)}K';
    return number.toString();
  }

  // ===== CHECK IF USER IS LOGGED IN =====
  bool _isUserLoggedIn() {
    final authService = Provider.of<AuthService>(context, listen: false);
    return authService.isLoggedIn && authService.currentUser != null;
  }

  // ===== CHECK IF POST IS FROM CURRENT USER =====
  bool _isOwnPost() {
    final authService = Provider.of<AuthService>(context, listen: false);
    final currentUser = authService.currentUser;
    if (currentUser == null) return false;

    final currentUsername = currentUser['username']?.toString().replaceFirst('@', '').toLowerCase();

    // Compare usernames (with or without @)
    final postUsername = widget.post.username.replaceFirst('@', '').toLowerCase();
    return postUsername == currentUsername;
  }

  // ===== SHOW LOGIN REQUIRED SNACKBAR =====
  void _showLoginRequiredSnackBar(String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Please log in to $action'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        action: SnackBarAction(
          label: 'LOGIN',
          textColor: Colors.white,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          },
        ),
      ),
    );
  }

  void _showCommentsSheet() {
    if (!_isUserLoggedIn()) {
      _showLoginRequiredSnackBar('view comments');
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => ThreadCommentsSheet(postId: widget.post.id),
    );
  }

  void _showOptionsMenu() async {
    final followService = Provider.of<FollowService>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);
    final threadProvider = Provider.of<ThreadProvider>(context, listen: false);

    final bool isOwn = _isOwnPost();

    // Find target user ID by username
    String? targetUserId;
    try {
      final users = await authService.getAllUsers();
      final String searchUsername = widget.post.username.replaceFirst('@', '').toLowerCase();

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
      targetUserId = widget.post.username.replaceFirst('@', '').toLowerCase();
    }

    if (!mounted) return;

    final isFollowing = followService.isFollowing(targetUserId!);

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

            if (isOwn)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 28,
                  ),
                ),
                title: const Text(
                    'Delete Post',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    )
                ),
                subtitle: const Text(
                  'Permanently remove this thread',
                  style: TextStyle(color: Colors.grey),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteConfirmation(threadProvider);
                },
              )
            else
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
                    isFollowing ? 'Unfollow @${widget.post.username}' : 'Follow @${widget.post.username}',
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
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Unfollowed @${widget.post.username}'),
                            backgroundColor: Colors.grey[800],
                            behavior: SnackBarBehavior.floating,
                          )
                      );
                    }
                  } else {
                    await followService.followUser(targetUserId!);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Following @${widget.post.username}'),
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

  void _showDeleteConfirmation(ThreadProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Post?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This action cannot be undone. Are you sure you want to delete this thread?',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () {
              provider.deleteThread(widget.post.id);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Post deleted'),
                  backgroundColor: Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ===== HANDLE REPOST =====
  void _handleRepost() {
    final threadProvider = Provider.of<ThreadProvider>(context, listen: false);
    threadProvider.toggleRepost(widget.post.id);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('✓ Reposted!'),
        backgroundColor: AppColors.spotifyGreen,
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pop(context);
  }

  // ===== HANDLE QUOTE FOR THREADS =====
  void _handleThreadQuote() {
    Navigator.pop(context); // Close repost sheet

    showDialog(
      context: context,
      builder: (context) => _buildThreadQuoteDialog(),
    );
  }

  // ===== THREAD QUOTE DIALOG =====
  Widget _buildThreadQuoteDialog() {
    final TextEditingController quoteController = TextEditingController();

    return AlertDialog(
      backgroundColor: AppColors.card,
      title: const Text(
        'Quote Thread',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: quoteController,
            style: const TextStyle(color: Colors.white),
            maxLines: 3,
            maxLength: 280,
            decoration: InputDecoration(
              hintText: "What's on your mind?",
              hintStyle: const TextStyle(color: Colors.grey),
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
            autofocus: true,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey[800]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '@${widget.post.username}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.post.content.length > 100
                      ? '${widget.post.content.substring(0, 100)}...'
                      : widget.post.content,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: TextStyle(color: Colors.grey[400])),
        ),
        ElevatedButton(
          onPressed: () {
            if (quoteController.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please add a comment'),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }
            _submitThreadQuote(quoteController.text.trim());
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.spotifyGreen,
          ),
          child: const Text('Post'),
        ),
      ],
    );
  }

  // ===== SUBMIT THREAD QUOTE =====
  void _submitThreadQuote(String quoteText) {
    final authService = Provider.of<AuthService>(context, listen: false);
    final threadProvider = Provider.of<ThreadProvider>(context, listen: false);

    final currentUser = authService.currentUser;
    final username = currentUser?['username'] ?? '@anonymous';

    String userAvatar;
    if (username.length > 1) {
      if (username.startsWith('@')) {
        userAvatar = username.length > 1 ? username[1].toUpperCase() : 'U';
      } else {
        userAvatar = username[0].toUpperCase();
      }
    } else {
      userAvatar = 'U';
    }

    final quotedContent = '$quoteText\n\n🔁 Replying to @${widget.post.username}: "${widget.post.content}"';

    threadProvider.createThread(
      content: quotedContent,
      username: username.startsWith('@') ? username : '@$username',
      userAvatar: userAvatar,
      images: widget.post.images,
      isQuote: true,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('✓ Thread quoted!'),
        backgroundColor: AppColors.spotifyGreen,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ===== SHOW REPOST OPTIONS - WITH LOGIN CHECK =====
  void _showRepostOptions() {
    if (!_isUserLoggedIn()) {
      _showLoginRequiredSnackBar('repost');
      return;
    }

    if (_isOwnPost()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('You cannot repost your own post'),
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => RepostSheet(
        onRepost: _handleRepost,
        onQuote: _handleThreadQuote,
      ),
    );
  }

  // ===== NEW: SHOW FULL SCREEN IMAGE VIEW =====
  void _showFullScreenImage(String imagePath, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FullScreenImageView(
          images: widget.post.images!,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThreadProvider>(
      builder: (context, threadProvider, child) {
        // Get updated post
        ThreadPost updatedPost;
        try {
          updatedPost = threadProvider.threadPosts.firstWhere(
                (p) => p.id == widget.post.id,
          );
        } catch (e) {
          updatedPost = widget.post;
        }

        final bool isOwnPost = _isOwnPost();
        final bool isLoggedIn = _isUserLoggedIn();

        return Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey[800]!, width: 0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.primaries[widget.post.username.length % Colors.primaries.length],
                  child: Text(
                    widget.post.username.isNotEmpty
                        ? widget.post.username.replaceFirst('@', '')[0].toUpperCase()
                        : 'U',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            widget.post.username,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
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
                        ],
                      ),
                      Text(
                        _getTimeAgo(widget.post.timestamp),
                        style: TextStyle(color: Colors.grey[400], fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: IconButton(
                    icon: const Icon(Icons.more_horiz, color: Colors.grey, size: 24),
                    onPressed: _showOptionsMenu,
                    splashRadius: 20,
                  ),
                ),
              ]),

              const SizedBox(height: 12),
              Text(widget.post.content, style: const TextStyle(color: Colors.white)),

              // ===== CLICKABLE IMAGES SECTION =====
              if (widget.post.images != null && widget.post.images!.isNotEmpty) ...[
                const SizedBox(height: 12),
                // Single image - full width
                if (widget.post.images!.length == 1)
                  GestureDetector(
                    onTap: () => _showFullScreenImage(widget.post.images![0], 0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: _buildImage(widget.post.images![0], fullWidth: true),
                    ),
                  )
                // Multiple images - grid layout
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: widget.post.images!.length == 2 ? 2 : 3,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4,
                      childAspectRatio: 1,
                    ),
                    itemCount: widget.post.images!.length,
                    itemBuilder: (context, index) {
                      final imagePath = widget.post.images![index];
                      return GestureDetector(
                        onTap: () => _showFullScreenImage(imagePath, index),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: _buildImage(imagePath, fullWidth: false),
                        ),
                      );
                    },
                  ),
              ],

              const SizedBox(height: 12),

              // Action Buttons
              Row(children: [
                // lib/widgets/thread_card.dart - Update the like button section

                Expanded(
                  child: GestureDetector(
                    onTap: isOwnPost
                        ? null  // Disable for own posts
                        : () {
                      if (!isLoggedIn) {
                        _showLoginRequiredSnackBar('like');
                        return;
                      }
                      threadProvider.toggleLike(widget.post.id);
                    },
                    child: Row(children: [
                      Icon(
                        updatedPost.isLiked ? Icons.favorite : Icons.favorite_border,
                        color: isOwnPost
                            ? Colors.grey[600]
                            : (updatedPost.isLiked ? Colors.red : Colors.grey[400]),
                        size: 22,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatNumber(updatedPost.likeCount),
                        style: TextStyle(
                          color: isOwnPost
                              ? Colors.grey[600]
                              : (updatedPost.isLiked ? Colors.red : Colors.grey[400]),
                        ),
                      ),
                    ]),
                  ),
                ),

                Expanded(
                  child: GestureDetector(
                    onTap: _showCommentsSheet,
                    child: Row(children: [
                      Icon(Icons.chat_bubble_outline, color: Colors.grey[400], size: 22),
                      const SizedBox(width: 4),
                      Text(
                        _formatNumber(updatedPost.replyCount),
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                    ]),
                  ),
                ),

                Expanded(
                  child: GestureDetector(
                    onTap: _showRepostOptions,
                    child: Row(children: [
                      Icon(
                        updatedPost.isReposted ? Icons.repeat : Icons.repeat_outlined,
                        color: isOwnPost
                            ? Colors.grey[600]
                            : (updatedPost.isReposted ? AppColors.spotifyGreen : Colors.grey[400]),
                        size: 22,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatNumber(updatedPost.repostCount),
                        style: TextStyle(
                          color: isOwnPost
                              ? Colors.grey[600]
                              : (updatedPost.isReposted ? AppColors.spotifyGreen : Colors.grey[400]),
                        ),
                      ),
                    ]),
                  ),
                ),
              ]),

              if (updatedPost.replyCount > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: GestureDetector(
                    onTap: _showCommentsSheet,
                    child: Text(
                      'View all ${updatedPost.replyCount} replies',
                      style: TextStyle(color: AppColors.spotifyGreen, fontSize: 13),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  // Modified _buildImage with optional fullWidth parameter
  Widget _buildImage(String path, {bool fullWidth = false}) {
    double? height = fullWidth ? 250 : null;

    if (path.startsWith('http')) {
      return Image.network(
        path,
        height: height,
        width: fullWidth ? double.infinity : null,
        fit: fullWidth ? BoxFit.cover : BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildErrorPlaceholder(),
      );
    } else if (kIsWeb) {
      return Image.network(
        path,
        height: height,
        width: fullWidth ? double.infinity : null,
        fit: fullWidth ? BoxFit.cover : BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildErrorPlaceholder(),
      );
    } else {
      return Image.file(
        File(path),
        height: height,
        width: fullWidth ? double.infinity : null,
        fit: fullWidth ? BoxFit.cover : BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildErrorPlaceholder(),
      );
    }
  }

  Widget _buildErrorPlaceholder() {
    return Container(
      height: 200,
      color: Colors.grey[900],
      child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
    );
  }
}

// ===== NEW: FULL SCREEN IMAGE VIEW WIDGET =====
class FullScreenImageView extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const FullScreenImageView({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<FullScreenImageView> createState() => _FullScreenImageViewState();
}

class _FullScreenImageViewState extends State<FullScreenImageView> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black.withOpacity(0.8),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: widget.images.length > 1
            ? Text(
          '${_currentIndex + 1} / ${widget.images.length}',
          style: const TextStyle(color: Colors.white),
        )
            : null,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: widget.images.length,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final imagePath = widget.images[index];
              return Center(
                child: GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: _buildFullScreenImage(imagePath),
                  ),
                ),
              );
            },
          ),
          // Indicator dots for multiple images
          if (widget.images.length > 1)
            Positioned(
              bottom: 20,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  widget.images.length,
                      (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentIndex == index
                          ? AppColors.spotifyGreen
                          : Colors.grey[600],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFullScreenImage(String path) {
    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _buildErrorPlaceholder(),
      );
    } else if (kIsWeb) {
      return Image.network(
        path,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _buildErrorPlaceholder(),
      );
    } else {
      return Image.file(
        File(path),
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _buildErrorPlaceholder(),
      );
    }
  }

  Widget _buildErrorPlaceholder() {
    return Container(
      color: Colors.grey[900],
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.broken_image, color: Colors.grey, size: 64),
            SizedBox(height: 16),
            Text(
              'Failed to load image',
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}