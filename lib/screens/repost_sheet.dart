// lib/widgets/repost_sheet.dart
import 'package:flutter/material.dart';
import '../utils/colors.dart';

class RepostSheet extends StatelessWidget {
  final VoidCallback onRepost;
  final VoidCallback onQuote;

  const RepostSheet({
    super.key,
    required this.onRepost,
    required this.onQuote,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[600],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),

          // Title
          const Text(
            'Repost',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Share this with your followers',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),

          // Repost option
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.spotifyGreen.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.repeat,
                color: AppColors.spotifyGreen,
                size: 24,
              ),
            ),
            title: const Text(
              'Repost',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            subtitle: const Text(
              'Share this post to your feed',
              style: TextStyle(color: Colors.grey),
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.spotifyGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '1 click',
                style: TextStyle(
                  color: AppColors.spotifyGreen,
                  fontSize: 10,
                ),
              ),
            ),
            onTap: () {
              print('Repost option tapped'); // Debug
              onRepost();
            },
          ),

          // Quote Post option - HIGHLIGHTED
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.spotifyGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.spotifyGreen.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.spotifyGreen.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.format_quote,
                  color: AppColors.spotifyGreen,
                  size: 24,
                ),
              ),
              title: const Text(
                'Quote Post',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              subtitle: const Text(
                'Add a comment before reposting',
                style: TextStyle(color: Colors.grey),
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.spotifyGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'NOTE',
                  style: TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              onTap: () {
                print('Quote Post option tapped'); // Debug
                onQuote();
              },
            ),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }
}