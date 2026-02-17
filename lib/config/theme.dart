import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Professional theme system for مبسط LAW
/// Inspired by premium legal-tech apps with Saudi identity
class AppTheme {
  AppTheme._();

  // ─── Brand Colors ─────────────────────────────────────────────
  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color primaryGreenLight = Color(0xFF22C55E);
  static const Color primaryGreenDark = Color(0xFF15803D);
  static const Color accent = Color(0xFF34D399);
  static const Color accentGold = Color(0xFFD4AF37);

  // ─── Dark Theme Surface System ────────────────────────────────
  static const Color surfaceDark = Color(0xFF050D09);
  static const Color surface1Dark = Color(0xFF0A1A10);
  static const Color surface2Dark = Color(0xFF0F2517);
  static const Color surface3Dark = Color(0xFF14301E);
  static const Color cardDark = Color(0xFF0D1F14);
  static const Color cardHoverDark = Color(0xFF122A1B);
  static const Color borderDark = Color(0xFF1A3A24);
  static const Color borderSubtleDark = Color(0xFF132D1B);

  // ─── Semantic Colors ──────────────────────────────────────────
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color success = Color(0xFF10B981);
  static const Color info = Color(0xFF3B82F6);

  // ─── Gradient Definitions ─────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryGreen, Color(0xFF34D399)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF0EA5E9), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [surfaceDark, Color(0xFF071510)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x15FFFFFF), Color(0x08FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── Shadow Definitions ───────────────────────────────────────
  static List<BoxShadow> get glowShadow => [
        BoxShadow(
          color: primaryGreen.withOpacity(0.25),
          blurRadius: 20,
          spreadRadius: -4,
          offset: const Offset(0, 8),
        ),
        BoxShadow(
          color: primaryGreen.withOpacity(0.1),
          blurRadius: 40,
          spreadRadius: -8,
          offset: const Offset(0, 16),
        ),
      ];

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.3),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get subtleShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.15),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ];

  // ─── Glass Morphism ───────────────────────────────────────────
  static BoxDecoration glassDecoration({
    double borderRadius = 16,
    Color? borderColor,
  }) {
    return BoxDecoration(
      gradient: glassGradient,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor ?? Colors.white.withOpacity(0.08),
        width: 1,
      ),
    );
  }

  // ─── Dark Theme ───────────────────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: primaryGreen,
        onPrimary: Colors.white,
        primaryContainer: primaryGreenDark,
        secondary: accent,
        onSecondary: Colors.white,
        tertiary: accentGold,
        surface: surfaceDark,
        onSurface: Colors.white,
        surfaceContainerHighest: surface3Dark,
        outline: borderDark,
        outlineVariant: borderSubtleDark,
        error: error,
      ),
      scaffoldBackgroundColor: surfaceDark,
      canvasColor: surfaceDark,
      cardTheme: CardTheme(
        color: cardDark,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderSubtleDark),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: _tajawal(18, FontWeight.w700, Colors.white),
        iconTheme: const IconThemeData(color: Colors.white70, size: 22),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: surface1Dark,
        surfaceTintColor: Colors.transparent,
        width: 300,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(left: Radius.circular(24)),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface1Dark,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface2Dark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: borderDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: borderDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(
            color: primaryGreen.withOpacity(0.6),
            width: 1.5,
          ),
        ),
        hintStyle: _tajawal(14, FontWeight.w400, Colors.white24),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryGreen,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: _tajawal(15, FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryGreen,
          textStyle: _tajawal(14, FontWeight.w600),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: Colors.white60),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface2Dark,
        side: const BorderSide(color: borderDark),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        labelStyle: _tajawal(12, FontWeight.w500, Colors.white70),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      dividerTheme: DividerThemeData(
        color: borderDark.withOpacity(0.5),
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface3Dark,
        contentTextStyle: _tajawal(14, FontWeight.w500, Colors.white),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryGreen,
        linearTrackColor: borderDark,
      ),
      textTheme: _buildTextTheme(Colors.white),
      fontFamily: GoogleFonts.tajawal().fontFamily,
    );
  }

  // ─── Light Theme ──────────────────────────────────────────────
  static ThemeData get lightTheme {
    const bg = Color(0xFFF7FAF8);
    const card = Colors.white;
    const border = Color(0xFFE2E8F0);
    const text = Color(0xFF0F172A);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: primaryGreen,
        onPrimary: Colors.white,
        secondary: Color(0xFF059669),
        surface: bg,
        onSurface: text,
        outline: border,
        error: error,
      ),
      scaffoldBackgroundColor: bg,
      cardTheme: CardTheme(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: border),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        titleTextStyle: _tajawal(18, FontWeight.w700, text),
      ),
      textTheme: _buildTextTheme(text),
      fontFamily: GoogleFonts.tajawal().fontFamily,
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────
  static TextStyle _tajawal(double size, FontWeight weight,
      [Color color = Colors.white]) {
    return GoogleFonts.tajawal(
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  static TextTheme _buildTextTheme(Color color) {
    return TextTheme(
      displayLarge: GoogleFonts.tajawal(
          fontSize: 40, fontWeight: FontWeight.w900, color: color, height: 1.2),
      displayMedium: GoogleFonts.tajawal(
          fontSize: 32, fontWeight: FontWeight.w800, color: color, height: 1.2),
      displaySmall: GoogleFonts.tajawal(
          fontSize: 28, fontWeight: FontWeight.w700, color: color, height: 1.3),
      headlineLarge: GoogleFonts.tajawal(
          fontSize: 24, fontWeight: FontWeight.w700, color: color, height: 1.3),
      headlineMedium: GoogleFonts.tajawal(
          fontSize: 20, fontWeight: FontWeight.w600, color: color, height: 1.3),
      headlineSmall: GoogleFonts.tajawal(
          fontSize: 18, fontWeight: FontWeight.w600, color: color, height: 1.4),
      titleLarge: GoogleFonts.tajawal(
          fontSize: 18, fontWeight: FontWeight.w600, color: color),
      titleMedium: GoogleFonts.tajawal(
          fontSize: 16, fontWeight: FontWeight.w500, color: color),
      titleSmall: GoogleFonts.tajawal(
          fontSize: 14, fontWeight: FontWeight.w500, color: color),
      bodyLarge: GoogleFonts.tajawal(
          fontSize: 16, fontWeight: FontWeight.w400, color: color, height: 1.7),
      bodyMedium: GoogleFonts.tajawal(
          fontSize: 14, fontWeight: FontWeight.w400, color: color, height: 1.6),
      bodySmall: GoogleFonts.tajawal(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: color.withOpacity(0.7),
          height: 1.5),
      labelLarge: GoogleFonts.tajawal(
          fontSize: 14, fontWeight: FontWeight.w600, color: color),
      labelMedium: GoogleFonts.tajawal(
          fontSize: 12, fontWeight: FontWeight.w500, color: color),
      labelSmall: GoogleFonts.tajawal(
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: color.withOpacity(0.6)),
    );
  }

  // ─── Tier Badge Colors ────────────────────────────────────────
  static Color tierColor(String tier) {
    switch (tier) {
      case 'premium':
        return const Color(0xFFD4AF37);
      case 'advanced':
        return primaryGreen;
      case 'standard':
        return const Color(0xFF6B7280);
      default:
        return Colors.white38;
    }
  }

  static String tierLabel(String tier) {
    switch (tier) {
      case 'premium':
        return 'مميز';
      case 'advanced':
        return 'متقدم';
      case 'standard':
        return 'قياسي';
      default:
        return '';
    }
  }
}
