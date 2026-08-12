import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color brandPrimary = Color(0xFF1E40AF);    // Deep Sapphire Blue
  static const Color brandSecondary = Color(0xFF3B82F6);  // Electric Blue
  static const Color brandAccent = Color(0xFF93C5FD);     // Sky Glass Accent
  static const Color brandDarkBlue = Color(0xFF0F172A);   // Midnight Blue
  static const Color brandSuccess = Color(0xFF10B981);
  static const Color brandDanger = Color(0xFFEF4444);

  // Light theme colors
  static const Color lightAppBgStart = Color(0xFFEEF6FF);
  static const Color lightAppBgEnd = Color(0xFFDBEAFE);
  static const Color lightGlassBg = Color.fromRGBO(255, 255, 255, 0.75);
  static const Color lightGlassBorder = Color.fromRGBO(30, 64, 175, 0.2);
  static const Color lightTextMain = Color(0xFF0F172A);
  static const Color lightTextMuted = Color(0xFF475569);

  // Deep Blue Glass Dark theme colors
  static const Color darkAppBgStart = Color(0xFF020617);
  static const Color darkAppBgEnd = Color(0xFF091E42);
  static const Color darkGlassBg = Color.fromRGBO(15, 23, 42, 0.85);
  static const Color darkGlassBorder = Color.fromRGBO(59, 130, 246, 0.3);
  static const Color darkTextMain = Color(0xFFF8FAFC);
  static const Color darkTextMuted = Color(0xFF94A3B8);

  // Deep Blue Glass Card Background Gradients
  static const LinearGradient blueGlassHeaderGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF1E40AF), // Deep Sapphire Blue
      Color(0xFF3B82F6), // Electric Blue
    ],
  );

  static const LinearGradient lightAppBgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE), Color(0xFFBFDBFE)],
  );

  static const LinearGradient darkAppBgGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF020617), Color(0xFF0B192C), Color(0xFF1E3E62)],
  );

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: brandPrimary,
    scaffoldBackgroundColor: lightAppBgStart,
    colorScheme: const ColorScheme.light(
      primary: brandPrimary,
      secondary: brandSecondary,
      surface: lightGlassBg,
      error: brandDanger,
    ),
    textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme).copyWith(
      bodyLarge: const TextStyle(color: lightTextMain),
      bodyMedium: const TextStyle(color: lightTextMain),
      titleLarge: const TextStyle(color: lightTextMain, fontWeight: FontWeight.bold),
    ),
    cardTheme: CardThemeData(
      color: lightGlassBg,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: lightGlassBorder),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      iconTheme: const IconThemeData(color: brandPrimary),
      titleTextStyle: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: brandPrimary,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.6),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: lightGlassBorder, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: lightGlassBorder, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: brandSecondary, width: 2),
      ),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: brandSecondary,
    scaffoldBackgroundColor: darkAppBgStart,
    colorScheme: const ColorScheme.dark(
      primary: brandSecondary,
      secondary: brandAccent,
      surface: darkGlassBg,
      error: brandDanger,
    ),
    textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
      bodyLarge: const TextStyle(color: darkTextMain),
      bodyMedium: const TextStyle(color: darkTextMain),
      titleLarge: const TextStyle(color: darkTextMain, fontWeight: FontWeight.bold),
    ),
    cardTheme: CardThemeData(
      color: darkGlassBg,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: darkGlassBorder),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      iconTheme: const IconThemeData(color: darkTextMain),
      titleTextStyle: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: darkTextMain,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF0F172A).withValues(alpha: 0.7),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: darkGlassBorder, width: 1.2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: darkGlassBorder, width: 1.2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: brandSecondary, width: 2),
      ),
    ),
  );
}
