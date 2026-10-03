import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Colors
  static const Color forestGreen = Color(0xFF2E7D32);
  static const Color leafGreen = Color(0xFF66BB6A);
  static const Color backgroundLight = Color(0xFFF1F8E9); // Very light green tint
  static const Color textDark = Color(0xFF1B5E20);

  // Text Styles
  static TextTheme get textTheme => GoogleFonts.outfitTextTheme().copyWith(
        displayLarge: GoogleFonts.outfit(
          color: textDark,
          fontWeight: FontWeight.bold,
          fontSize: 32,
        ),
        titleLarge: GoogleFonts.outfit(
          color: textDark,
          fontWeight: FontWeight.w600,
          fontSize: 20,
        ),
        bodyMedium: GoogleFonts.outfit(
          color: Colors.black87,
          fontSize: 16,
        ),
      );

  // Theme Data
  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: forestGreen,
      scaffoldBackgroundColor: backgroundLight,
      colorScheme: ColorScheme.fromSeed(
        seedColor: forestGreen,
        primary: forestGreen,
        secondary: leafGreen,
        surface: Colors.white.withOpacity(0.8),
      ),
      textTheme: textTheme,
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.outfit(
          color: textDark,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: const IconThemeData(color: textDark),
      ),
    );
  }

  // Glassmorphism Utilities
  static BoxDecoration glassDecoration({
    double opacity = 0.2,
    double start = 0.1, 
    double end = 0.3,
    double blur = 10,
    Color color = Colors.white,
    BorderRadius? borderRadius,
  }) {
    return BoxDecoration(
      color: color.withOpacity(opacity),
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      border: Border.all(
        color: Colors.white.withOpacity(0.5),
        width: 1.5,
      ),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color.withOpacity(start),
          color.withOpacity(end),
        ],
      ),
    );
  }
}
