// lib/screens/home_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/thread_card.dart';
import '../widgets/bottom_nav.dart';
import '../widgets/music_player_bar.dart';
import '../utils/colors.dart';
import '../providers/post_provider.dart';
import '../providers/thread_provider.dart';
import '../models/post_model.dart';
import '../models/thread_post.dart';
import 'liked_posts_screen.dart';
import 'notifications_screen.dart';
import 'create_post_screen.dart';
import 'profile_screen.dart';
import 'music_explore_screen.dart';
import 'search_page.dart';
import '../services/auth_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int selectedNav = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 0);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authService = Provider.of<AuthService>(context, listen: false);
      final threadProvider = Provider.of<ThreadProvider>(context, listen: false);
      threadProvider.initAuthService(authService);
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) {
                  return [
                    SliverAppBar(
                      floating: true,
                      pinned: true,
                      backgroundColor: AppColors.background,
                      elevation: 0,
                      title: const Text(
                        'SpotiThreads',
                        style: TextStyle(
                          color: AppColors.spotifyGreen,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                      bottom: TabBar(
                        controller: _tabController,
                        indicatorColor: AppColors.spotifyGreen,
                        labelColor: AppColors.spotifyGreen,
                        unselectedLabelColor: Colors.grey,
                        tabs: const [
                          Tab(text: 'THREADS'),
                          Tab(text: 'MUSIC'),
                        ],
                      ),
                    ),
                  ];
                },
                body: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildThreadsTab(),
                    const MusicExploreScreen(),
                  ],
                ),
              ),
            ),
            const MusicPlayerBar(),
          ],
        ),
      ),
      bottomNavigationBar: BottomNav(
        selectedIndex: selectedNav,
        onChanged: (index) {
          setState(() {
            selectedNav = index;

            switch (index) {
              case 0:
                break;
              case 1:
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const NotificationsScreen(),
                  ),
                ).then((_) {
                  setState(() {
                    selectedNav = 0;
                  });
                });
                break;
              case 2:
                _showAddPost();
                break;
              case 3:
                _showProfile();
                break;
            }
          });
        },
      ),
    );
  }

  Widget _buildThreadsTab() {
    return Consumer<ThreadProvider>(
      builder: (context, threadProvider, child) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SearchPage(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: AppColors.spotifyGreen.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.search, color: Colors.grey[400]),
                        const SizedBox(width: 8),
                        Text(
                          'Search threads...',
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (threadProvider.threadPosts.isEmpty)
              SliverFillRemaining(
                child: _buildEmptyState('No threads yet'),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ThreadCard(post: threadProvider.threadPosts[index]),
                    );
                  },
                  childCount: threadProvider.threadPosts.length,
                ),
              ),
          ],
        );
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
            size: 80,
            color: Colors.grey[800],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first post by tapping the + button',
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddPost() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CreatePostScreen(),
      ),
    ).then((_) {
      setState(() {
        selectedNav = 0;
      });
    });
  }

  void _showProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProfileScreen(),
      ),
    ).then((_) {
      setState(() {
        selectedNav = 0;
      });
    });
  }
}
