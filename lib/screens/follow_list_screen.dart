// lib/screens/follow_list_screen.dart
import 'package:flutter/material.dart';
import '../utils/colors.dart';

class FollowListScreen extends StatefulWidget {
  final String title;
  final List<Map<String, dynamic>> users;
  final Function(Map<String, dynamic>) onFollowTap;

  const FollowListScreen({
    super.key,
    required this.title,
    required this.users,
    required this.onFollowTap,
  });

  @override
  State<FollowListScreen> createState() => _FollowListScreenState();
}

class _FollowListScreenState extends State<FollowListScreen> with SingleTickerProviderStateMixin {
  late List<Map<String, dynamic>> _displayedUsers;
  final TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _displayedUsers = List.from(widget.users);
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _searchController.addListener(_filterUsers);
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterUsers);
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _filterUsers() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _displayedUsers = List.from(widget.users);
      } else {
        _displayedUsers = widget.users.where((user) {
          final username = (user['username'] ?? '').toString().toLowerCase();
          final displayName = (user['fullName'] ?? user['displayName'] ?? '').toString().toLowerCase();
          
          return username.contains(query) || displayName.contains(query);
        }).toList();
      }
    });
  }

  void _handleFollow(Map<String, dynamic> user) {
    setState(() {
      // Ensure it's a boolean even if null
      user['isFollowing'] = !(user['isFollowing'] ?? false);
    });
    widget.onFollowTap(user);

    _animationController.forward().then((_) {
      _animationController.reverse();
    });

    final bool isFollowingNow = user['isFollowing'] ?? false;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isFollowingNow
              ? 'Following @${user['username']}'
              : 'Unfollowed @${user['username']}',
        ),
        backgroundColor: isFollowingNow ? AppColors.spotifyGreen : Colors.grey[800],
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.card,
        title: Text(
          widget.title,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search ${widget.title.toLowerCase()}...',
                hintStyle: const TextStyle(color: Colors.grey),
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide(color: AppColors.spotifyGreen, width: 2),
                ),
              ),
            ),
          ),
        ),
      ),
      body: _displayedUsers.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 80,
              color: Colors.grey[800],
            ),
            const SizedBox(height: 16),
            Text(
              'No ${widget.title.toLowerCase()} found',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.isEmpty
                  ? 'Start following people to see them here'
                  : 'Try a different search term',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _displayedUsers.length,
        itemBuilder: (context, index) {
          final user = _displayedUsers[index];
          return _buildUserTile(user);
        },
      ),
    );
  }

  Widget _buildUserTile(Map<String, dynamic> user) {
    final String username = user['username'] ?? '';
    final String displayName = user['fullName'] ?? user['displayName'] ?? username;
    final String avatar = displayName.isNotEmpty ? displayName[0].toUpperCase() : (username.isNotEmpty ? username[0].toUpperCase() : 'U');
    final bool isFollowing = user['isFollowing'] ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.grey[900]!,
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: Colors.primaries[username.length % Colors.primaries.length],
          child: Text(
            avatar,
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
        title: Text(
          displayName,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        subtitle: Text(
          username.startsWith('@') ? username : '@$username',
          style: TextStyle(color: Colors.grey[400]),
        ),
        trailing: GestureDetector(
          onTap: () => _handleFollow(user),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isFollowing
                  ? Colors.transparent
                  : AppColors.spotifyGreen,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isFollowing
                    ? AppColors.spotifyGreen
                    : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Text(
              isFollowing ? 'Following' : 'Follow',
              style: TextStyle(
                color: isFollowing
                    ? AppColors.spotifyGreen
                    : Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}