// lib/widgets/bottom_nav.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/colors.dart';
import '../providers/post_provider.dart';
import '../providers/thread_provider.dart';

class BottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onChanged;

  const BottomNav({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer2<PostProvider, ThreadProvider>(
      builder: (context, postProvider, threadProvider, child) {
        final musicNotifCount = postProvider.getUnreadNotificationCount();
        final threadNotifCount = threadProvider.getUnreadThreadNotificationCount();
        final totalNotifCount = musicNotifCount + threadNotifCount;

        return Container(
          height: 65,
          decoration: BoxDecoration(
            color: AppColors.card,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
            border: Border(
              top: BorderSide(
                color: AppColors.spotifyGreen.withOpacity(0.3),
                width: 0.5,
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Home
              _buildNavItem(Icons.home, 0, 'Home'),

              // Notifications with badge
              Stack(
                clipBehavior: Clip.none,
                children: [
                  _buildNavItem(Icons.favorite, 1, 'Notifications'),
                  if (totalNotifCount > 0)
                    Positioned(
                      top: 2,
                      right: -2,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 18,
                          minHeight: 18,
                        ),
                        child: Text(
                          totalNotifCount > 9 ? '9+' : '$totalNotifCount',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),

              // Add Post
              _buildNavItem(Icons.add_circle, 2, 'Add'),

              // Profile
              _buildNavItem(Icons.person, 3, 'Profile'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNavItem(IconData icon, int index, String label) {
    return GestureDetector(
      onTap: () => onChanged(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 28,
            color: selectedIndex == index
                ? AppColors.spotifyGreen
                : Colors.grey[400],
          ),
          if (selectedIndex == index)
            Container(
              width: 4,
              height: 4,
              margin: const EdgeInsets.only(top: 2),
              decoration: const BoxDecoration(
                color: AppColors.spotifyGreen,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}