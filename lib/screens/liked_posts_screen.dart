// lib/screens/liked_posts_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/colors.dart';
import '../providers/post_provider.dart';
import '../providers/thread_provider.dart';
import '../widgets/thread_card.dart';
import '../models/post_model.dart';
import '../models/thread_post.dart';

class LikedPostsScreen extends StatefulWidget {
  const LikedPostsScreen({super.key});

  @override
  State<LikedPostsScreen> createState() => _LikedPostsScreenState();
}

class _LikedPostsScreenState extends State<LikedPostsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        title: const Text(
          'My Liked Posts',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer2<PostProvider, ThreadProvider>(
        builder: (context, postProvider, threadProvider, child) {
          // Get liked music posts
          final likedMusicPosts = postProvider.userLikedPosts;

          // Get liked thread posts
          final likedThreadPosts = threadProvider.userLikedThreads;

          print('Liked music posts: ${likedMusicPosts.length}');
          print('Liked thread posts: ${likedThreadPosts.length}');

          // Combine all liked posts
          List<dynamic> allLikedPosts = [];
          allLikedPosts.addAll(likedMusicPosts);
          allLikedPosts.addAll(likedThreadPosts);

          // Sort by timestamp (newest first)
          allLikedPosts.sort((a, b) => b.timestamp.compareTo(a.timestamp));

          if (allLikedPosts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 80,
                    color: Colors.grey[600],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'No liked posts yet',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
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
            itemCount: allLikedPosts.length,
            itemBuilder: (context, index) {
              final post = allLikedPosts[index];

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: post is PostModel
                    ? _buildSimpleMusicPost(post)  // REPLACED MusicPost with simple widget
                    : ThreadCard(post: post as ThreadPost),
              );
            },
          );
        },
      ),
    );
  }

  // Simple music post widget without using MusicPost
  Widget _buildSimpleMusicPost(PostModel post) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 25,
            backgroundColor: Colors.pink,
            child: Text(
              post.userAvatar,
              style: const TextStyle(color: Colors.white, fontSize: 18),
            ),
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
                ),
                const SizedBox(height: 2),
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
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),

          // Optional: Play button
          GestureDetector(
            onTap: () {
              final postProvider = Provider.of<PostProvider>(context, listen: false);
              postProvider.togglePlay(post.id, context);
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.spotifyGreen,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.black,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}