import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // ── Palette ────────────────────────────────────────────────────
  static const Color deepNight = Color(0xFF0F1629);
  static const Color midnightBlue = Color(0xFF0F1629);
  static const Color cardDark = Color(0xFF141B2D);
  static const Color cardMid = Color(0xFF1A2340);
  static const Color golden = Color(0xFFD4A843);
  static const Color goldenLight = Color(0xFFE8C97A);
  static const Color goldenGlow = Color(0xFFFFD966);
  static const Color tealAccent = Color(0xFF4ECDC4);
  static const Color roseGold = Color(0xFFE8A598);
  static const Color textPrimary = Color(0xFFF0E8D5);
  static const Color textSecondary = Color(0xFF8A9BC0);
  static const Color textMuted = Color(0xFF4A5568);
  static const Color divider = Color(0xFF1E2B45);

  // Language colors
  static const Color englishColor = Color(0xFF4ECDC4);
  static const Color tamilColor = Color(0xFFFF6B6B);
  static const Color urduColor = Color(0xFFD4A843);

  // ── Typography ─────────────────────────────────────────────────
  static TextTheme get textTheme => TextTheme(
        displayLarge: GoogleFonts.cormorantGaramond(
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
        displayMedium: GoogleFonts.cormorantGaramond(
          fontSize: 26,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        headlineMedium: GoogleFonts.cormorantGaramond(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        titleLarge: GoogleFonts.nunito(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: textPrimary,
        ),
        titleMedium: GoogleFonts.nunito(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: textPrimary,
        ),
        bodyLarge: GoogleFonts.nunito(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: textSecondary,
          height: 1.6,
        ),
        bodyMedium: GoogleFonts.nunito(
          fontSize: 13,
          color: textSecondary,
          height: 1.5,
        ),
        labelLarge: GoogleFonts.nunito(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: textMuted,
          letterSpacing: 1.5,
        ),
      );

  // ── Theme Data ─────────────────────────────────────────────────
  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: deepNight,
        colorScheme: const ColorScheme.dark(
          primary: golden,
          secondary: tealAccent,
          surface: cardDark,
          onPrimary: deepNight,
          onSecondary: deepNight,
          onSurface: textPrimary,
        ),
        textTheme: textTheme,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: GoogleFonts.cormorantGaramond(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
          iconTheme: const IconThemeData(color: textPrimary),
        ),
        cardTheme: const CardThemeData(
          color: cardDark,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: midnightBlue,
          selectedItemColor: golden,
          unselectedItemColor: textMuted,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
        ),
        dividerTheme: const DividerThemeData(
          color: divider,
          thickness: 1,
        ),
        sliderTheme: const SliderThemeData(
          activeTrackColor: golden,
          thumbColor: golden,
          inactiveTrackColor: cardMid,
          trackHeight: 3,
          thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
          overlayShape: RoundSliderOverlayShape(overlayRadius: 14),
        ),
      );

  // ── Language helpers ───────────────────────────────────────────
  static Color languageColor(String language) {
    switch (language) {
      case 'english':
        return englishColor;
      case 'tamil':
        return tamilColor;
      case 'urdu':
        return urduColor;
      default:
        return golden;
    }
  }

  static String languageLabel(String language) {
    switch (language) {
      case 'english':
        return 'EN';
      case 'tamil':
        return 'தமிழ்';
      case 'urdu':
        return 'اردو';
      default:
        return language.toUpperCase();
    }
  }

  static String languageFlag(String language) {
    switch (language) {
      case 'english':
        return '🇬🇧';
      case 'tamil':
        return '🇮🇳';
      case 'urdu':
        return '🇵🇰';
      default:
        return '🌍';
    }
  }
}