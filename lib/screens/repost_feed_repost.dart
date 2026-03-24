// lib/screens/repost_feed_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/colors.dart';
import '../providers/post_provider.dart';
import '../providers/thread_provider.dart';
import '../widgets/music_post.dart';
import '../widgets/thread_card.dart';
import '../models/post_model.dart';
import '../models/thread_post.dart';

class RepostFeedScreen extends StatefulWidget {
  const RepostFeedScreen({super.key});

  @override
  State<RepostFeedScreen> createState() => _RepostFeedScreenState();
}

class _RepostFeedScreenState extends State<RepostFeedScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        title: const Text(
          'My Reposts',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer2<PostProvider, ThreadProvider>(
        builder: (context, postProvider, threadProvider, child) {
          // Get reposted music posts
          final repostedMusicPosts = postProvider.userReposts;

          // Get reposted thread posts
          final repostedThreadPosts = threadProvider.threadPosts
              .where((post) => post.isReposted)
              .toList();

          // Combine all reposted posts
          List<dynamic> allReposts = [];
          allReposts.addAll(repostedMusicPosts);
          allReposts.addAll(repostedThreadPosts);

          // Sort by timestamp (newest first)
          allReposts.sort((a, b) => b.timestamp.compareTo(a.timestamp));

          if (allReposts.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: _refreshReposts,
            color: AppColors.spotifyGreen,
            backgroundColor: AppColors.card,
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: allReposts.length,
              itemBuilder: (context, index) {
                final post = allReposts[index];

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Stack(
                    children: [
                      // Repost indicator
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.spotifyGreen.withValues(alpha: 0.2),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(15),
                              topRight: Radius.circular(15),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.repeat,
                                color: AppColors.spotifyGreen,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'You reposted',
                                style: TextStyle(
                                  color: AppColors.spotifyGreen,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // The actual post with top padding
                      Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: post is PostModel
                            ? MusicPost(post: post)
                            : ThreadCard(post: post as ThreadPost),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(
              color: AppColors.card,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.repeat,
              size: 80,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No reposts yet',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'When you repost music or threads, they will appear here',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshReposts() async {
    await Future.delayed(const Duration(seconds: 1));
  }
}