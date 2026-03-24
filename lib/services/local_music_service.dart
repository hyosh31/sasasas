import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';
import 'dart:convert';

class LocalMusicService {
  // List of local music files with metadata
  final List<Map<String, dynamic>> _localMusicCatalog = [

    // Eyes Closed
    {
      'id': 'new1',
      'title': 'Eyes Closed',
      'artist': 'Jisoo X Zayn',
      'assetPath': 'assets/music/eyes_closed.mp3',
      'coverArt': 'assets/images/eyes_closed.jpg',
      'coverType': 'image',
      'category': 'New Releases',

    },

    {
      'id': 'new2',
      'title': 'Wood',
      'artist': 'Taylor Swift',
      'assetPath': 'assets/music/wood.mp3',
      'coverArt': 'assets/images/wood.jpg',
      'coverType': 'image',
      'category': 'New Releases',
    },

    {
      'id': 'new3',
      'title': 'Homewrecker',
      'artist': 'sombr',
      'assetPath': 'assets/music/homewrecker.mp3',
      'coverArt': 'assets/images/homewrecker.jpg',
      'coverType': 'image',
      'category': 'New Releases',
    },

    {
      'id': 'new4',
      'title': 'Bad Enough',
      'artist': 'Madison Beer',
      'assetPath': 'assets/music/bad_enough.mp3',
      'coverArt': 'assets/images/bad_enough.jpg',
      'coverType': 'image',
      'category': 'New Releases',
    },

    {
      'id': 'new5',
      'title': 'The Fate of Ophelia',
      'artist': 'Taylor Swift',
      'assetPath': 'assets/music/The_Fate_of_Ophelia.mp3',
      'coverArt': 'assets/images/the_fate_of_ophelia.jpg',
      'coverType': 'image',
      'category': 'New Releases',
    },

    {
      'id': 'new6',
      'title': 'Die On This Hill',
      'artist': 'Sienna Spiro',
      'assetPath': 'assets/music/Die_On_This_Hill.mp3',
      'coverArt': 'assets/images/die_on_this_hill.jpg',
      'coverType': 'image',
      'category': 'New Releases',
    },

    // Pinoy Music
    {
      'id': 'p1',
      'title': 'Pahina',
      'artist': 'Cup of Joe',
      'assetPath': 'assets/music/p1.mp3',
      'coverArt': 'assets/images/p1.jpg',
      'coverType': 'image',
      'category': 'Pinoy Music',
    },

    {
      'id': 'p2',
      'title': 'Panaginip',
      'artist': 'Nicole',
      'assetPath': 'assets/music/p2.mp3',
      'coverArt': 'assets/images/p2.png',
      'coverType': 'image',
      'category': 'Pinoy Music',
    },

    {
      'id': 'p3',
      'title': 'Libu-Libong Buwan',
      'artist': 'Kyle Raphael',
      'assetPath': 'assets/music/p3.mp3',
      'coverArt': 'assets/images/p3.png',
      'coverType': 'image',
      'category': 'Pinoy Music',
    },

    {
      'id': 'p4',
      'title': 'Pag-Ibig ay Kanibalismo',
      'artist': 'Fitterkarma',
      'assetPath': 'assets/music/p4.mp3',
      'coverArt': 'assets/images/p4.jpg',
      'coverType': 'image',
      'category': 'Pinoy Music',
    },

    {
      'id': 'p5',
      'title': 'Naiilang',
      'artist': 'Le John',
      'assetPath': 'assets/music/p5.mp3',
      'coverArt': 'assets/images/p5.jpg',
      'coverType': 'image',
      'category': 'Pinoy Music',
    },

    // K-pop
    {
      'id': 'kp1',
      'title': 'Mamma Mia',
      'artist': 'Izna',
      'assetPath': 'assets/music/kp1.mp3',
      'coverArt': 'assets/images/kp1.png',
      'coverType': 'image',
      'category': 'K-Pop',
    },

    {
      'id': 'kp2',
      'title': 'Psycho',
      'artist': 'Baby Monster',
      'assetPath': 'assets/music/kp2.mp3',
      'coverArt': 'assets/images/kp2.jpg',
      'coverType': 'image',
      'category': 'K-Pop',
    },

    {
      'id': 'kp3',
      'title': 'Not Cute Anymore',
      'artist': 'Illit',
      'assetPath': 'assets/music/kp3.mp3',
      'coverArt': 'assets/images/kp3.jpeg',
      'coverType': 'image',
      'category': 'K-Pop',
    },

    {
      'id': 'kp4',
      'title': 'Love Me More',
      'artist': 'Apink',
      'assetPath': 'assets/music/kp4.mp3',
      'coverArt': 'assets/images/kp4.jpg',
      'coverType': 'image',
      'category': 'K-Pop',

    },

    {
      'id': 'kp5',
      'title': 'Rich Man',
      'artist': 'Aespa',
      'assetPath': 'assets/music/kp5.mp3',
      'coverArt': 'assets/images/kp5.png',
      'coverType': 'image',
      'category': 'K-Pop',
    },

    //Pop
    {
      'id': 'pop1',
      'title': 'Back To Friends',
      'artist': 'sombr',
      'assetPath': 'assets/music/pop1.mp3',
      'coverArt': 'assets/images/pop1.jpg',
      'coverType': 'image',
      'category': 'Pop',
    },

    {
      'id': 'pop2',
      'title': 'Babydoll',
      'artist': 'Dominic Fike',
      'assetPath': 'assets/music/pop2.mp3',
      'coverArt': 'assets/images/pop2.png',
      'coverType': 'image',
      'category': 'Pop',
    },

    {
      'id': 'pop3',
      'title': 'Who Knows',
      'artist': 'Daniel Caesar',
      'assetPath': 'assets/music/pop3.mp3',
      'coverArt': 'assets/images/pop3.png',
      'coverType': 'image',
      'category': 'Pop',
    },

    {
      'id': 'pop5',
      'title': 'Ordinary',
      'artist': 'Alex Warren',
      'assetPath': 'assets/music/pop5.mp3',
      'coverArt': 'assets/images/pop5.jpg',
      'coverType': 'image',
      'category': 'Pop',
    },

    {
      'id': 'pop4',
      'title': 'iloveitiloveitilove',
      'artist': 'Bella Kay',
      'assetPath': 'assets/music/pop4.mp3',
      'coverArt': 'assets/images/pop4.png',
      'coverType': 'image',
      'category': 'Pop',
    },

    // Indie
    {
      'id': 'In1',
      'title': 'Linger',
      'artist': 'The Cranberries',
      'assetPath': 'assets/music/In1.mp3',
      'coverArt': 'assets/images/In1.jpg',
      'coverType': 'image',
      'category': 'Indie',
    },

    {
      'id': 'In2',
      'title': 'Heavy',
      'artist': 'The Marias',
      'assetPath': 'assets/music/In2.mp3',
      'coverArt': 'assets/images/In2.jpg',
      'coverType': 'image',
      'category': 'Indie',
    },

    {
      'id': 'In3',
      'title': 'Robbers',
      'artist': 'The 1975',
      'assetPath': 'assets/music/In3.mp3',
      'coverArt': 'assets/images/In3.jpg',
      'coverType': 'image',
      'category': 'Indie',
    },

    {
      'id': 'In4',
      'title': 'Cause You Have To',
      'artist': 'Lany',
      'assetPath': 'assets/music/In4.mp3',
      'coverArt': 'assets/images/In4.jpg',
      'coverType': 'image',
      'category': 'Indie',
    },

    {
      'id': 'In5',
      'title': 'End Of Beginning',
      'artist': 'Djo',
      'assetPath': 'assets/music/In5.mp3',
      'coverArt': 'assets/images/In5.png',
      'coverType': 'image',
      'category': 'Indie',
    },

    // R&B
    {
      'id': 'rb1',
      'title': 'Since Day One',
      'artist': 'Skusta Clee ft. Flow G',
      'assetPath': 'assets/music/rb1.mp3',
      'coverArt': 'assets/images/rb1.png',
      'coverType': 'image',
      'category': 'R&B',
    },

    {
      'id': 'rb2',
      'title': 'Luv Drug',
      'artist': 'gins&melodies',
      'assetPath': 'assets/music/rb2.mp3',
      'coverArt': 'assets/images/rb2.png',
      'coverType': 'image',
      'category': 'R&B',
    },

    {
      'id': 'rb3',
      'title': 'Kalapastangan',
      'artist': 'Fitterkarma',
      'assetPath': 'assets/music/rb3.mp3',
      'coverArt': 'assets/images/rb3.jpg',
      'coverType': 'image',
      'category': 'R&B',
    },

    {
      'id': 'rb4',
      'title': 'Kabisado',
      'artist': 'IV OF SPADES',
      'assetPath': 'assets/music/rb4.mp3',
      'coverArt': 'assets/images/rb4.jpg',
      'coverType': 'image',
      'category': 'R&B',
    },

    {
      'id': 'rb5',
      'title': 'U Wanna Be',
      'artist': 'Elijah',
      'assetPath': 'assets/music/rb5.mp3',
      'coverArt': 'assets/images/rb5.jpg',
      'coverType': 'image',
      'category': 'R&B',
    },
  ];

  // Get all local music
  List<Map<String, dynamic>> getAllMusic() {
    return _localMusicCatalog;
  }

  // Search local music
  List<Map<String, dynamic>> searchMusic(String query) {
    if (query.isEmpty) return [];

    final lowerQuery = query.toLowerCase();

    return _localMusicCatalog.where((song) {
      final title = song['title'].toString().toLowerCase();
      final artist = song['artist'].toString().toLowerCase();
      final album = song['album'].toString().toLowerCase();
      final genre = song['genre'].toString().toLowerCase();

      return title.contains(lowerQuery) ||
          artist.contains(lowerQuery) ||
          album.contains(lowerQuery) ||
          genre.contains(lowerQuery);
    }).toList();
  }

  // Get music by ID
  Map<String, dynamic>? getMusicById(String id) {
    try {
      return _localMusicCatalog.firstWhere((song) => song['id'] == id);
    } catch (e) {
      return null;
    }
  }

  // Get music count
  int getMusicCount() {
    return _localMusicCatalog.length;
  }

}