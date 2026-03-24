// lib/widgets/music_player_bar.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/post_model.dart';
import '../utils/colors.dart';
import '../providers/post_provider.dart';

class MusicPlayerBar extends StatelessWidget {
  const MusicPlayerBar({super.key});

  // Helper function to get album art from LocalMusicService
  Widget _buildAlbumArt(PostModel song, BuildContext context) {
    try {
      final postProvider = Provider.of<PostProvider>(context, listen: false);
      final allMusic = postProvider.getAllLocalMusic();

      Map<String, dynamic>? musicData;
      for (var music in allMusic) {
        if (music['title'] == song.songTitle && music['artist'] == song.artist) {
          musicData = music;
          break;
        }
      }

      bool hasImage = false;
      String? imagePath;

      if (musicData != null) {
        if (musicData['coverType'] == 'image' &&
            musicData['coverArt'] != null &&
            musicData['coverArt'].toString().isNotEmpty &&
            !musicData['coverArt'].toString().contains('🎵')) {
          hasImage = true;
          imagePath = musicData['coverArt'];
        }
      }

      return Container(
        width: 50,
        height: 50,
        margin: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          image: hasImage && imagePath != null
              ? DecorationImage(
            image: AssetImage(imagePath),
            fit: BoxFit.cover,
          )
              : null,
          gradient: !hasImage
              ? LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.pink.shade400,
              Colors.purple.shade400,
            ],
          )
              : null,
        ),
        child: !hasImage
            ? Center(
          child: Text(
            song.songTitle.isNotEmpty ? song.songTitle[0].toUpperCase() : '🎵',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        )
            : null,
      );
    } catch (e) {
      return Container(
        width: 50,
        height: 50,
        margin: const EdgeInsets.only(left: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.pink.shade400,
        ),
        child: Center(
          child: Text(
            song.songTitle.isNotEmpty ? song.songTitle[0].toUpperCase() : '🎵',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PostProvider>(
      builder: (context, postProvider, child) {
        final currentSong = postProvider.currentPlayingPost;

        if (currentSong == null) {
          return const SizedBox.shrink();
        }

        // Hanapin ang updated post sa posts list para makuha ang tamang like state
        PostModel? livePost;
        try {
          livePost = postProvider.posts.firstWhere(
                (post) => post.id == currentSong.id,
          );
        } catch (e) {
          livePost = currentSong;
        }

        final bool isLiked = livePost?.isLiked ?? false;

        return Container(
          height: 80,
          decoration: BoxDecoration(
            color: AppColors.background,
            border: Border(
              top: BorderSide(
                color: AppColors.spotifyGreen.withValues(alpha: 0.3),
                width: 1,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              _buildAlbumArt(livePost ?? currentSong, context),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        livePost?.songTitle ?? currentSong.songTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        livePost?.artist ?? currentSong.artist,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            _formatDuration(postProvider.currentPosition),
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 10,
                            ),
                          ),
                          Expanded(
                            child: SliderTheme(
                              data: const SliderThemeData(
                                trackHeight: 3,
                                thumbShape: RoundSliderThumbShape(
                                  enabledThumbRadius: 6,
                                ),
                                overlayShape: RoundSliderOverlayShape(
                                  overlayRadius: 12,
                                ),
                                activeTrackColor: AppColors.spotifyGreen,
                                inactiveTrackColor: Colors.grey,
                                thumbColor: AppColors.spotifyGreen,
                              ),
                              child: Slider(
                                value: postProvider.currentProgress,
                                onChanged: (value) async {
                                  await postProvider.seekTo(value);
                                },
                              ),
                            ),
                          ),
                          Text(
                            _formatDuration(postProvider.totalDuration),
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.skip_previous,
                      color: Colors.white,
                      size: 24,
                    ),
                    onPressed: () async {
                      await postProvider.skipToPrevious();
                    },
                  ),
                  IconButton(
                    icon: Icon(
                      postProvider.isPlaying
                          ? Icons.pause_circle_filled
                          : Icons.play_circle_filled,
                      color: AppColors.spotifyGreen,
                      size: 32,
                    ),
                    onPressed: () async {
                      await postProvider.playPause();
                    },
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.skip_next,
                      color: Colors.white,
                      size: 24,
                    ),
                    onPressed: () async {
                      await postProvider.skipToNext();
                    },
                  ),
                  StatefulBuilder(
                    builder: (context, setState) {
                      PostModel? latestPost;
                      try {
                        latestPost = postProvider.posts.firstWhere(
                              (p) => p.id == currentSong.id,
                        );
                      } catch (e) {
                        latestPost = currentSong;
                      }

                      final bool isLiked = latestPost?.isLiked ?? false;

                      return IconButton(
                        icon: Icon(
                          isLiked ? Icons.favorite : Icons.favorite_border,
                          color: isLiked ? Colors.red : Colors.grey[400],
                          size: 22,
                        ),
                        onPressed: () {
                          // Toggle like on the actual post
                          postProvider.toggleLike(currentSong.id);

                          // Force rebuild
                          setState(() {});

                          // Show feedback
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isLiked ? 'Removed from liked' : 'Added to liked',
                              ),
                              backgroundColor: isLiked ? Colors.grey[800] : Colors.teal.shade200,
                              duration: const Duration(milliseconds: 500),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(width: 4),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.grey,
                      size: 20,
                    ),
                    onPressed: () async {
                      await postProvider.stop();
                    },
                  ),
                ],
              ),
              const SizedBox(width: 8),
            ],
          ),
        );
      },
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}