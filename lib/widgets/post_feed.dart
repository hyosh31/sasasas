import 'package:flutter/material.dart';
import 'post_card.dart';

class PostFeed extends StatelessWidget {
  const PostFeed({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 6,
      itemBuilder: (_, index) => const PostCard(),
    );
  }
}