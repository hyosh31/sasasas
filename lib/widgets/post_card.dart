import 'package:flutter/material.dart';

class PostCard extends StatelessWidget {
  const PostCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade800)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: const [
              CircleAvatar(
                backgroundImage:
                NetworkImage("https://i.pravatar.cc/100"),
              ),
              SizedBox(width: 10),
              Text("shyn_wrd", style: TextStyle(color: Colors.white)),
              SizedBox(width: 5),
              Text("11h", style: TextStyle(color: Colors.grey)),
              Spacer(),
              Icon(Icons.more_horiz, color: Colors.white),
            ],
          ),

          const SizedBox(height: 10),

          const Text(
            "I'm so tired. #fypage #relatable",
            style: TextStyle(color: Colors.white),
          ),

          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(15),
            child: Image.network(
              "https://picsum.photos/400/200",
              fit: BoxFit.cover,
            ),
          ),

          const SizedBox(height: 10),

          const Row(
            children: [
              Icon(Icons.favorite_border, color: Colors.white),
              SizedBox(width: 6),
              Text("", style: TextStyle(color: Colors.white)),
              SizedBox(width: 16),
              Icon(Icons.chat_bubble_outline, color: Colors.white),
              SizedBox(width: 6),
              Text("", style: TextStyle(color: Colors.white)),
              SizedBox(width: 16),
              Icon(Icons.repeat, color: Colors.white),
              SizedBox(width: 6),
              Text("", style: TextStyle(color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }
}