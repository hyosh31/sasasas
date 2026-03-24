// lib/screens/music_explore_screen.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/colors.dart';
import '../providers/post_provider.dart';
import '../models/post_model.dart';

class MusicExploreScreen extends StatefulWidget {
  const MusicExploreScreen({super.key});

  @override
  State<MusicExploreScreen> createState() => _MusicExploreScreenState();
}

class _MusicExploreScreenState extends State<MusicExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _searchQuery = '';
  String? _selectedCategory;
  List<Map<String, dynamic>> _filteredSongs = [];

  Timer? _debounceTimer;

  // Local music data with categories
  final List<Map<String, dynamic>> _allMusic = [

    // New Releases
    {
      'title': 'Eyes Closed',
      'artist': 'Jisoo X Zayn',
      'assetPath': 'assets/music/eyes_closed.mp3',
      'category': 'New Releases',
      'coverType': 'image',
      'coverArt': 'assets/images/eyes_closed.jpg',
    },
    {
      'title': 'Wood',
      'artist': 'Taylor Swift',
      'assetPath': 'assets/music/wood.mp3',
      'category': 'New Releases',
      'coverType': 'image',
      'coverArt': 'assets/images/wood.jpg',
    },
    {
      'title': 'Homewrecker',
      'artist': 'sombr',
      'assetPath': 'assets/music/homewrecker.mp3',
      'category': 'New Releases',
      'coverType': 'image',
      'coverArt': 'assets/images/homewrecker.jpg',
    },
    {
      'title': 'Bad Enough',
      'artist': 'Madison Beer',
      'assetPath': 'assets/music/bad_enough.mp3',
      'category': 'New Releases',
      'coverType': 'image',
      'coverArt': 'assets/images/bad_enough.jpg',
    },
    {
      'title': 'The Fate of Ophelia',
      'artist': 'Taylor Swift',
      'assetPath': 'assets/music/The_Fate_of_Ophelia.mp3',
      'category': 'New Releases',
      'coverType': 'image',
      'coverArt': 'assets/images/the_fate_of_ophelia.jpg',
    },
    {
      'title': 'Die On This Hill',
      'artist': 'Sienna Spiro',
      'assetPath': 'assets/music/Die_On_This_Hill.mp3',
      'category': 'New Releases',
      'coverType': 'image',
      'coverArt': 'assets/images/die_on_this_hill.jpg',
    },

    // Pinoy Music
    {
      'title': 'Pahina',
      'artist': 'Cup of Joe',
      'assetPath': 'assets/music/p1.mp3',
      'category': 'Pinoy Music',
      'coverType': 'image',
      'coverArt': 'assets/images/p1.jpg',
    },
    {
      'title': 'Panaginip',
      'artist': 'Nicole',
      'assetPath': 'assets/music/p2.mp3',
      'category': 'Pinoy Music',
      'coverType': 'image',
      'coverArt': 'assets/images/p2.png',
    },
    {
      'title': 'Libu-Libong Buwan',
      'artist': 'Kyle Raphael',
      'assetPath': 'assets/music/p3.mp3',
      'category': 'Pinoy Music',
      'coverType': 'image',
      'coverArt': 'assets/images/p3.png',
    },
    {
      'title': 'Pag-Ibig ay Kanibalismo',
      'artist': 'Fitterkarma',
      'assetPath': 'assets/music/p4.mp3',
      'category': 'Pinoy Music',
      'coverType': 'image',
      'coverArt': 'assets/images/p4.jpg',
    },
    {
      'title': 'Naiilang',
      'artist': 'Le John',
      'assetPath': 'assets/music/p5.mp3',
      'category': 'Pinoy Music',
      'coverType': 'image',
      'coverArt': 'assets/images/p5.jpg',
    },

    // K-Pop
    {
      'title': 'Mamma Mia',
      'artist': 'Izna',
      'assetPath': 'assets/music/kp1.mp3',
      'category': 'K-Pop',
      'coverType': 'image',
      'coverArt': 'assets/images/kp1.png',
    },
    {
      'title': 'Psycho',
      'artist': 'Baby Monster',
      'assetPath': 'assets/music/kp2.mp3',
      'category': 'K-Pop',
      'coverType': 'image',
      'coverArt': 'assets/images/kp2.jpg',
    },
    {
      'title': 'Not Cute Anymore',
      'artist': 'Illit',
      'assetPath': 'assets/music/kp3.mp3',
      'category': 'K-Pop',
      'coverType': 'image',
      'coverArt': 'assets/images/kp3.jpeg',
    },
    {
      'title': 'Love Me More',
      'artist': 'Apink',
      'assetPath': 'assets/music/kp4.mp3',
      'category': 'K-Pop',
      'coverType': 'image',
      'coverArt': 'assets/images/kp4.jpg',
    },
    {
      'title': 'Rich Man',
      'artist': 'Aespa',
      'assetPath': 'assets/music/kp5.mp3',
      'category': 'K-Pop',
      'coverType': 'image',
      'coverArt': 'assets/images/kp5.png',
    },

    // Pop
    {
      'title': 'Back To Friends',
      'artist': 'sombr',
      'assetPath': 'assets/music/pop1.mp3',
      'category': 'Pop',
      'coverType': 'image',
      'coverArt': 'assets/images/pop1.jpg',
    },
    {
      'title': 'Babydoll',
      'artist': 'Dominic Fike',
      'assetPath': 'assets/music/pop2.mp3',
      'category': 'Pop',
      'coverType': 'image',
      'coverArt': 'assets/images/pop2.png',
    },
    {
      'title': 'Who Knows',
      'artist': 'Daniel Caesar',
      'assetPath': 'assets/music/pop3.mp3',
      'category': 'Pop',
      'coverType': 'image',
      'coverArt': 'assets/images/pop3.png',
    },

    {
      'title': 'Ordinary',
      'artist': 'Alex Warren',
      'assetPath': 'assets/music/pop5.mp3',
      'category': 'Pop',
      'coverType': 'image',
      'coverArt': 'assets/images/pop5.jpg',
    },

    {
      'title': 'iloveitiloveitilove',
      'artist': 'Bella Kay',
      'assetPath': 'assets/music/pop4.mp3',
      'category': 'Pop',
      'coverType': 'image',
      'coverArt': 'assets/images/pop4.png',
    },

    // Indie
    {
      'title': 'Linger',
      'artist': 'The Cranberries',
      'assetPath': 'assets/music/In1.mp3',
      'category': 'Indie',
      'coverType': 'image',
      'coverArt': 'assets/images/In1.jpg',
    },
    {
      'title': 'Heavy',
      'artist': 'The Marias',
      'assetPath': 'assets/music/In2.mp3',
      'category': 'Indie',
      'coverType': 'image',
      'coverArt': 'assets/images/In2.jpg',
    },

    {
      'title': 'Robbers',
      'artist': 'The 1975',
      'assetPath': 'assets/music/In3.mp3',
      'category': 'Indie',
      'coverType': 'image',
      'coverArt': 'assets/images/In3.jpg',
    },

    {
      'title': 'Cause You Have To',
      'artist': 'Lany',
      'assetPath': 'assets/music/In4.mp3',
      'category': 'Indie',
      'coverType': 'image',
      'coverArt': 'assets/images/In4.jpg',
    },

    {
      'title': 'End Of Beginning',
      'artist': 'Djo',
      'assetPath': 'assets/music/In5.mp3',
      'category': 'Indie',
      'coverType': 'image',
      'coverArt': 'assets/images/In5.png',
    },

    // R&B
    {
      'title': 'Since Day One',
      'artist': 'Skusta Clee ft. Flow G',
      'assetPath': 'assets/music/rb1.mp3',
      'category': 'R&B',
      'coverType': 'image',
      'coverArt': 'assets/images/rb1.png',
    },

    {
      'title': 'Luv Drug',
      'artist': 'gins&melodies',
      'assetPath': 'assets/music/rb2.mp3',
      'category': 'R&B',
      'coverType': 'image',
      'coverArt': 'assets/images/rb2.png',
    },

    {
      'title': 'Kalapastangan',
      'artist': 'Fitterkarma',
      'assetPath': 'assets/music/rb3.mp3',
      'category': 'R&B',
      'coverType': 'image',
      'coverArt': 'assets/images/rb3.jpg',
    },

    {
      'title': 'Kabisado',
      'artist': 'IV OF SPADES',
      'assetPath': 'assets/music/rb4.mp3',
      'category': 'R&B',
      'coverType': 'image',
      'coverArt': 'assets/images/rb4.jpg',
    },


    {
      'title': 'U Wanna Be',
      'artist': 'Elijah',
      'assetPath': 'assets/music/rb5.mp3',
      'category': 'R&B',
      'coverType': 'image',
      'coverArt': 'assets/images/rb5.jpg',
    },

  ];

  // Define sections/categories for the home screen
  final List<Map<String, dynamic>> _sections = [
    {'name': 'New Releases'},
    {'name': 'Pinoy Music'},
    {'name': 'K-Pop'},
    {'name': 'Pop'},
    {'name': 'Indie'},
    {'name': 'R&B'},
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase().trim();
        _selectedCategory = null;

        if (_searchQuery.isEmpty) {
          _filteredSongs = [];
        } else {
          _filteredSongs = _allMusic.where((song) {
            final title = (song['title'] ?? '').toString().toLowerCase();
            final artist = (song['artist'] ?? '').toString().toLowerCase();
            return title.contains(_searchQuery) || artist.contains(_searchQuery);
          }).toList();
        }
      });
    });
  }

  void _selectCategory(String categoryName) {
    setState(() {
      _selectedCategory = categoryName;
      _searchQuery = '';
      _searchController.clear();
      _filteredSongs = _allMusic.where((song) => song['category'] == categoryName).toList();
    });
  }

  void _goBackToHome() {
    setState(() {
      _selectedCategory = null;
      _filteredSongs = [];
      _searchQuery = '';
      _searchController.clear();
    });
  }

  // ===== UPDATED: Use playOrCreateSong method =====
  void _playSong(Map<String, dynamic> song) {
    final postProvider = Provider.of<PostProvider>(context, listen: false);

    postProvider.playOrCreateSong(
      songTitle: song['title'],
      artist: song['artist'],
      localAssetPath: song['assetPath'],
      context: context,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool showCategories = _selectedCategory == null && _searchQuery.isEmpty;
    final bool showSongs = (_selectedCategory != null || _searchQuery.isNotEmpty) && _filteredSongs.isNotEmpty;
    final bool showEmpty = (_selectedCategory != null || _searchQuery.isNotEmpty) && _filteredSongs.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: (!showCategories)
            ? IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: _goBackToHome,
        )
            : null,
        title: (!showCategories)
            ? Text(
          _selectedCategory ?? 'Search Results',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        )
            : null,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: _buildSearchBar(),
          ),
          Expanded(
            child: showCategories
                ? _buildHorizontalRows()
                : (showSongs
                ? _buildSongsGrid()
                : _buildEmptyState()),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 40,
      child: TextField(
        controller: _searchController,
        focusNode: _focusNode,
        autofocus: true,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        decoration: InputDecoration(
          hintText: 'What do you want to listen to?',
          hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
          prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 18),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
            icon: const Icon(Icons.clear, color: Colors.grey, size: 16),
            onPressed: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
                _filteredSongs = [];
                _selectedCategory = null;
              });
            },
          )
              : null,
          filled: true,
          fillColor: AppColors.card,
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(25),
            borderSide: BorderSide(color: AppColors.spotifyGreen, width: 1.5),
          ),
        ),
      ),
    );
  }

  // ===== HORIZONTAL ROWS =====
  Widget _buildHorizontalRows() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: _sections.map((section) {
          final sectionSongs = _allMusic.where((song) => song['category'] == section['name']).toList();
          if (sectionSongs.isEmpty) return const SizedBox.shrink();

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 18,
                      color: section['color'],
                    ),
                    const SizedBox(width: 8),
                    Text(
                      section['name'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _selectCategory(section['name']),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(
                        'See All',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Horizontal scroll
              SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: sectionSongs.length,
                  itemBuilder: (context, index) {
                    final song = sectionSongs[index];
                    return _buildHorizontalCard(song);
                  },
                ),
              ),
              const SizedBox(height: 12),
            ],
          );
        }).toList(),
      ),
    );
  }

  // ===== HORIZONTAL SONG CARD =====
  Widget _buildHorizontalCard(Map<String, dynamic> song) {
    final bool hasImage = song['coverType'] == 'image' &&
        song['coverArt'] != null &&
        song['coverArt'].toString().isNotEmpty;

    return GestureDetector(
      onTap: () => _playSong(song),
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Album Art
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: hasImage
                        ? DecorationImage(
                      image: AssetImage(song['coverArt']),
                      fit: BoxFit.cover,
                    )
                        : null,
                    color: !hasImage ? song['color'] : null,
                  ),
                  child: !hasImage
                      ? Center(
                    child: Text(
                      song['coverArt'] ?? '🎵',
                      style: const TextStyle(fontSize: 48),
                    ),
                  )
                      : null,
                ),
                // Play button
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: AppColors.spotifyGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow,
                      color: Colors.black,
                      size: 24,
                    ),
                  ),
                ),
                // Local badge
                if (song['assetPath'] != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.music_note, color: Colors.white, size: 10),
                          SizedBox(width: 4),
                          Text(
                            'Local',
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            // Song Title
            Text(
              song['title'],
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            // Artist
            Text(
              song['artist'],
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  // ===== GRID LAYOUT =====
  Widget _buildSongsGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _filteredSongs.length,
      itemBuilder: (context, index) {
        final song = _filteredSongs[index];
        return _buildGridCard(song);
      },
    );
  }

  // ===== GRID SONG CARD =====
  Widget _buildGridCard(Map<String, dynamic> song) {
    final bool hasImage = song['coverType'] == 'image' &&
        song['coverArt'] != null &&
        song['coverArt'].toString().isNotEmpty;

    return GestureDetector(
      onTap: () => _playSong(song),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey[800]!,
            width: 0.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Album Art
            Stack(
              children: [
                Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    image: hasImage
                        ? DecorationImage(
                      image: AssetImage(song['coverArt']),
                      fit: BoxFit.cover,
                    )
                        : null,
                    color: !hasImage ? song['color'] : null,
                  ),
                  child: !hasImage
                      ? Center(
                    child: Text(
                      song['coverArt'] ?? '🎵',
                      style: const TextStyle(fontSize: 48),
                    ),
                  )
                      : null,
                ),
                // Play button overlay
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.spotifyGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow,
                      color: Colors.black,
                      size: 24,
                    ),
                  ),
                ),
                // Local badge
                if (song['assetPath'] != null)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.music_note, color: Colors.white, size: 10),
                          SizedBox(width: 4),
                          Text(
                            'Local',
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            // Song Info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song['title'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    song['artist'],
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 11,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 36,
            color: Colors.grey[800],
          ),
          const SizedBox(height: 8),
          Text(
            'No results found',
            style: TextStyle(
              color: Colors.grey[400],
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}