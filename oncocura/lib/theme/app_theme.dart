import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Primary Palette — Deep Medical Teal
  static const Color primary = Color(0xFF006A6A);
  static const Color primaryLight = Color(0xFF4DB6AC);
  static const Color primaryDark = Color(0xFF004D4D);
  static const Color primaryContainer = Color(0xFFE0F4F4);

  // Accent
  static const Color accent = Color(0xFF00BFA5);
  static const Color accentWarm = Color(0xFFFF6B6B);
  static const Color accentAmber = Color(0xFFFFAB40);

  // Semantic
  static const Color success = Color(0xFF2ECC71);
  static const Color warning = Color(0xFFF39C12);
  static const Color error = Color(0xFFE74C3C);
  static const Color info = Color(0xFF3498DB);

  // Neutral
  static const Color background = Color(0xFFF0F7F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5FAFA);
  static const Color divider = Color(0xFFD0E8E8);
  static const Color textPrimary = Color(0xFF1A2E2E);
  static const Color textSecondary = Color(0xFF5E7A7A);
  static const Color textLight = Color(0xFF8FAAA9);

  // Role Colors
  static const Color doctorColor = Color(0xFF2E7D32);
  static const Color nurseColor = Color(0xFF1565C0);
  static const Color receptionColor = Color(0xFFE65100);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryDark, primary, Color(0xFF2A8080)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF003D3D), primaryDark, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    stops: [0.0, 0.4, 1.0],
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [surface, Color(0xFFF5FAFA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static BoxDecoration get cardDecoration => BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      );

  static BoxDecoration get elevatedCardDecoration => BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.18),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      );

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.light,
          primary: primary,
          secondary: accent,
          surface: surface,
          background: background,
          error: error,
        ),
        scaffoldBackgroundColor: background,
        textTheme: GoogleFonts.nunitoTextTheme().copyWith(
          displayLarge: GoogleFonts.nunito(
            fontSize: 32, fontWeight: FontWeight.w900,
            color: textPrimary, letterSpacing: -0.5,
          ),
          displayMedium: GoogleFonts.nunito(
            fontSize: 26, fontWeight: FontWeight.w900,
            color: textPrimary, letterSpacing: -0.3,
          ),
          headlineLarge: GoogleFonts.nunito(
            fontSize: 22, fontWeight: FontWeight.w800,
            color: textPrimary,
          ),
          headlineMedium: GoogleFonts.nunito(
            fontSize: 18, fontWeight: FontWeight.w800,
            color: textPrimary,
          ),
          titleLarge: GoogleFonts.nunito(
            fontSize: 16, fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
          titleMedium: GoogleFonts.nunito(
            fontSize: 14, fontWeight: FontWeight.w700,
            color: textPrimary,
          ),
          bodyLarge: GoogleFonts.nunito(
            fontSize: 15, fontWeight: FontWeight.w600,
            color: textPrimary,
          ),
          bodyMedium: GoogleFonts.nunito(
            fontSize: 13, fontWeight: FontWeight.w500,
            color: textSecondary,
          ),
          bodySmall: GoogleFonts.nunito(
            fontSize: 11, fontWeight: FontWeight.w600,
            color: textLight,
          ),
          labelLarge: GoogleFonts.nunito(
            fontSize: 14, fontWeight: FontWeight.w800,
            color: surface, letterSpacing: 0.3,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: surface,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: GoogleFonts.nunito(
              fontSize: 16, fontWeight: FontWeight.w800,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: primaryContainer,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: primary, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        cardTheme: const CardThemeData(
          color: surface,
          elevation: 0,
          margin: EdgeInsets.zero,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: primaryDark,
          foregroundColor: surface,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: GoogleFonts.nunito(
            fontSize: 20, fontWeight: FontWeight.w800,
            color: surface,
          ),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: surface,
          selectedItemColor: primary,
          unselectedItemColor: textLight,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
        ),
        chipTheme: ChipThemeData(
          backgroundColor: primaryContainer,
          labelStyle: GoogleFonts.nunito(
            fontSize: 11, fontWeight: FontWeight.w700,
            color: primary,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      );
}
