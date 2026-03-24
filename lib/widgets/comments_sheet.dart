// lib/widgets/comments_sheet.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/colors.dart';
import '../models/post_model.dart';
import '../providers/post_provider.dart';
import '../services/auth_service.dart';

class CommentsSheet extends StatefulWidget {
  final String postId;
  final List<Comment> comments;

  const CommentsSheet({
    super.key,
    required this.postId,
    required this.comments,
  });

  @override
  State<CommentsSheet> createState() => _CommentsSheetState();
}

class _CommentsSheetState extends State<CommentsSheet> {
  final TextEditingController _commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleSubmitComment() {
    if (_commentController.text.trim().isEmpty) {
      print('Empty comment, not submitting');
      return;
    }

    print('=== HANDLE SUBMIT COMMENT ===');

    final postProvider = Provider.of<PostProvider>(context, listen: false);
    final authService = Provider.of<AuthService>(context, listen: false);

    final currentUser = authService.currentUser;
    print('Current user: $currentUser');

    final username = currentUser?['username'] ?? '@anonymous';
    print('Username to use: $username');

    // Get fresh post data
    final freshPost = postProvider.posts.firstWhere(
          (p) => p.id == widget.postId,
      orElse: () => PostModel(
        id: widget.postId,
        username: '',
        userAvatar: '',
        songTitle: '',
        artist: '',
        timestamp: DateTime.now(),
        commentsList: [],
      ),
    );

    print('Before adding - Comments count: ${freshPost.commentsList.length}');

    // FIXED: Changed from addcomment to addComment
    postProvider.addComment (
      widget.postId,
      _commentController.text.trim(),
      username: username,
    );

    // Clear the text field
    _commentController.clear();

    // Force rebuild after a short delay
    Future.delayed(const Duration(milliseconds: 200), () {
      print('Forcing rebuild after comment');
      if (mounted) {
        setState(() {});
      }
    });

    // Scroll to bottom
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    print('=== BUILDING COMMENTS SHEET ===');

    return Consumer2<AuthService, PostProvider>(
      builder: (context, authService, postProvider, child) {
        final currentUser = authService.currentUser;
        final username = currentUser?['username'] ?? '@anonymous';

        // Kunin ang latest comments mula sa provider
        final updatedPost = postProvider.posts.firstWhere(
              (p) => p.id == widget.postId,
          orElse: () => PostModel(
            id: widget.postId,
            username: '',
            userAvatar: '',
            songTitle: '',
            artist: '',
            timestamp: DateTime.now(),
            commentsList: widget.comments,
          ),
        );

        final comments = updatedPost.commentsList;
        print('Comments count in build: ${comments.length}');

        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[600],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Text(
                      'Comments',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.spotifyGreen.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${comments.length} comments',
                        style: TextStyle(
                          color: AppColors.spotifyGreen,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Comments list
              Expanded(
                child: comments.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline,
                        size: 48,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No comments yet',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Be the first to comment',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 18,
                            backgroundColor: Colors.pink,
                            child: Text(
                              comment.userAvatar,
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      comment.username,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      'now',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  comment.text,
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Comment input
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  border: Border(
                    top: BorderSide(color: Colors.grey[800]!),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Colors.pink,
                      child: Text(
                        username.length > 1 && username.startsWith('@')
                            ? username[1].toUpperCase()
                            : (username.isNotEmpty ? username[0].toUpperCase() : 'U'),
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Write a comment...',
                          hintStyle: const TextStyle(color: Colors.grey),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: AppColors.card,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                        ),
                        onSubmitted: (_) => _handleSubmitComment(),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.spotifyGreen,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.black),
                        onPressed: _handleSubmitComment,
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
}