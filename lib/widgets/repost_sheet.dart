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
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[600],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Text('Repost', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),

          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.spotifyGreen.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.repeat, color: AppColors.spotifyGreen, size: 24),
            ),
            title: const Text('Repost', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: const Text('Share this post to your feed', style: TextStyle(color: Colors.grey)),
            onTap: () {
              print('>>> REPOST SHEET: Repost option tapped');
              onRepost();
              // Navigator.pop(context) will be called in onRepost
            },
          ),

          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.spotifyGreen.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.spotifyGreen.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.format_quote, color: AppColors.spotifyGreen, size: 24),
              ),
              title: const Text('Quote Post', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: const Text('Add a comment before reposting', style: TextStyle(color: Colors.grey)),
              onTap: () {
                print('>>> REPOST SHEET: Quote option tapped');
                onQuote();
                // Navigator.pop(context) will be called in onQuote
              },
            ),
          ),
        ],
      ),
    );
  }
}