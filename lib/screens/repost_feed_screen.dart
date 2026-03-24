// lib/screens/notifications_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/colors.dart';
import '../providers/post_provider.dart';
import '../providers/thread_provider.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // Mark all as read when opening
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final postProvider = Provider.of<PostProvider>(context, listen: false);
      final threadProvider = Provider.of<ThreadProvider>(context, listen: false);
      postProvider.markAllNotificationsAsRead();
      threadProvider.markAllThreadNotificationsAsRead();
    });
  }

  String _getTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    if (difference.inDays > 0) return '${difference.inDays}d ago';
    if (difference.inHours > 0) return '${difference.inHours}h ago';
    if (difference.inMinutes > 0) return '${difference.inMinutes}m ago';
    return 'just now';
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'like':
        return Icons.favorite;
      case 'repost':
        return Icons.repeat;
      case 'comment':
        return Icons.chat_bubble_outline;
      case 'follow':
        return Icons.person_add;
      default:
        return Icons.notifications;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'like':
        return Colors.red;
      case 'repost':
        return AppColors.spotifyGreen;
      case 'comment':
        return Colors.blue;
      case 'follow':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _getNotificationText(Map<String, dynamic> notification) {
    final String username = notification['username'];
    final String type = notification['type'];

    switch (type) {
      case 'like':
        return '$username liked your post';
      case 'repost':
        return '$username reposted your post';
      case 'comment':
        return '$username commented: "${notification['commentText']}"';
      case 'follow':
        return '$username started following you';
      default:
        return '$username interacted with your post';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<PostProvider, ThreadProvider>(
      builder: (context, postProvider, threadProvider, child) {
        // Get all notifications
        final musicNotifications = postProvider.notifications;
        final threadNotifications = threadProvider.threadNotifications;

        // Combine and sort
        List<Map<String, dynamic>> allNotifications = [];
        allNotifications.addAll(musicNotifications);
        allNotifications.addAll(threadNotifications);
        allNotifications.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.card,
            title: const Text(
              'Notifications',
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
          body: allNotifications.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.notifications_none,
                  size: 80,
                  color: Colors.grey[600],
                ),
                const SizedBox(height: 20),
                Text(
                  'No notifications yet',
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'When someone likes, reposts, comments, or follows you,\nthey will appear here',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: allNotifications.length,
            itemBuilder: (context, index) {
              final notification = allNotifications[index];
              final bool isUnread = notification['isRead'] == false;
              final icon = _getNotificationIcon(notification['type']);
              final iconColor = _getNotificationColor(notification['type']);

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isUnread
                      ? AppColors.spotifyGreen.withValues(alpha: 0.1)
                      : AppColors.card,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: isUnread
                        ? AppColors.spotifyGreen.withValues(alpha: 0.3)
                        : Colors.grey[900]!,
                  ),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    radius: 22,
                    backgroundColor: iconColor.withValues(alpha: 0.2),
                    child: Icon(
                      icon,
                      color: iconColor,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    _getNotificationText(notification),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      if (notification['postContent'] != null &&
                          notification['postContent'].toString().isNotEmpty)
                        Text(
                          notification['postContent'],
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontSize: 13,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: 4),
                      Text(
                        _getTimeAgo(notification['timestamp']),
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  onTap: () {
                    // Mark as read when tapped
                    if (notification['type'] == 'like' ||
                        notification['type'] == 'repost' ||
                        notification['type'] == 'comment' ||
                        notification['type'] == 'follow') {
                      if (notification['postType'] == 'THREAD') {
                        threadProvider.markThreadNotificationAsRead(notification['id']);
                      } else {
                        postProvider.markNotificationAsRead(notification['id']);
                      }
                    }
                    // TODO: Navigate to the post/profile
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}