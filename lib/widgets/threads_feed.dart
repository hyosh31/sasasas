// lib/widgets/threads_feed.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/thread_post.dart';
import '../screens/search_page.dart';
import '../widgets/thread_card.dart';
import '../utils/colors.dart';
import '../models/post_model.dart';
import '../providers/post_provider.dart';
import '../providers/thread_provider.dart';
import '../widgets/music_post.dart';
import '../services/auth_service.dart';

class ThreadsFeed extends StatefulWidget {
  const ThreadsFeed({Key? key}) : super(key: key);

  @override
  State<ThreadsFeed> createState() => _ThreadsFeedState();
}

class _ThreadsFeedState extends State<ThreadsFeed> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Changed from length 3 to length 2 (THREADS and MUSIC only)
    // Set initial index to 0 for THREADS
    _tabController = TabController(length: 2, vsync: this, initialIndex: 0);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // Simple App Bar - logo sa top right
            SliverAppBar(
              floating: true,
              pinned: true,
              backgroundColor: AppColors.background,
              elevation: 0,
              title: const SizedBox.shrink(),
              actions: [
                Container(
                  margin: const EdgeInsets.only(right: 16),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.spotifyGreen,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.music_note,
                    color: Colors.black,
                    size: 24,
                  ),
                ),
              ],
            ),

            // Filter Tabs: THREADS and MUSIC only - SWAPPED ORDER
            SliverToBoxAdapter(
              child: Container(
                color: AppColors.background,
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                child: Row(
                  children: [
                    // THREADS first
                    _buildFilterChip('THREADS', 0),
                    const SizedBox(width: 12),
                    // MUSIC second
                    _buildFilterChip('MUSIC', 1),
                    const Spacer(),
                    // Search icon
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SearchPage()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.spotifyGreen,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.search,
                          color: Colors.black,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ];
        },
        body: RefreshIndicator(
          onRefresh: _refreshFeed,
          color: AppColors.spotifyGreen,
          backgroundColor: AppColors.card,
          child: Consumer2<PostProvider, ThreadProvider>(
            builder: (context, postProvider, threadProvider, child) {
              return TabBarView(
                controller: _tabController,
                children: [
                  // THREADS Tab - Thread posts only (index 0)
                  _buildThreadsTab(threadProvider),

                  // MUSIC Tab - Music posts only (index 1)
                  _buildMusicTab(postProvider),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, int index) {
    final isSelected = _tabController.index == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _tabController.animateTo(index);
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.spotifyGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.grey[800]!,
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  // MUSIC Tab - Music posts only
  Widget _buildMusicTab(PostProvider postProvider) {
    if (postProvider.posts.isEmpty) {
      return _buildEmptyState('No music posts yet');
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: postProvider.posts.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: MusicPost(post: postProvider.posts[index]),
        );
      },
    );
  }

  // THREADS Tab - Thread posts only
  Widget _buildThreadsTab(ThreadProvider threadProvider) {
    if (threadProvider.threadPosts.isEmpty) {
      return _buildEmptyState('No threads yet');
    }

    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: threadProvider.threadPosts.length,
      itemBuilder: (context, index) {
        return ThreadCard(post: threadProvider.threadPosts[index]);
      },
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.hourglass_empty,
            size: 64,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshFeed() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
  }
}