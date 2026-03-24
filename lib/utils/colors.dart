import 'package:flutter/material.dart';

class AppColors {
  // Solid colors
  static const Color background = Color(0xFF001A0C); // dark green
  static const Color spotifyGreen = Color(0xFF1DB954);
  static const Color card = Color(0xFF063D1E);
  static const Color textPrimary = Colors.white;
  static const Color textSecondary = Colors.grey;

  // Background gradient
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [
      Color(0xFF001A0C), // dark green top
      Color(0xFF013A1A), // medium green middle
      Color(0xFF197C3F), // bright green bottom
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Button / accent colors
  static const LinearGradient spotifyGradient = LinearGradient(
    colors: [
      Color(0xFF1DB954),
      Color(0xFF16A34A),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
