import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Professional theme system matching the Next.js مبسط LAW design
/// HSL-based color tokens mirroring globals.css dark theme
class AppTheme {
  AppTheme._();

  // ─── Brand Colors (matching Next.js CSS tokens) ───────────────
  // --primary: hsl(145 65% 26%) → light
  // --primary: hsl(145 55% 62%) → dark primary text
  static const Color primaryGreen = Color(0xFF16A34A);
  static const Color primaryGreenLight = Color(0xFF22C55E);
  static const Color primaryGreenDark = Color(0xFF15803D);
  static const Color accent = Color(0xFF34D399);
  static const Color accentGold = Color(0xFFD4AF37);
  static const Color emerald500 = Color(0xFF10B981);
  static const Color teal500 = Color(0xFF14B8A6);

  // ─── Dark Surface System (matching --background, --card, etc.) ─
  // --background: hsl(150 25% 7%)  ≈ #0C1610
  // --card: hsl(150 20% 10%)       ≈ #141F18
  // --muted: hsl(150 20% 14%)      ≈ #1C2B22
  // --border: hsl(150 18% 18%)     ≈ #253529
  static const Color surfaceDark = Color(0xFF0A1410);
  static const Color surface1Dark = Color(0xFF0F1D14);
  static const Color surface2Dark = Color(0xFF142518);
  static const Color surface3Dark = Color(0xFF1C2E22);
  static const Color cardDark = Color(0xFF121E16);
  static const Color cardHoverDark = Color(0xFF182A1E);
  static const Color borderDark = Color(0xFF253529);
  static const Color borderSubtleDark = Color(0xFF1A2C20);

  // ─── Muted Text ───────────────────────────────────────────────
  // --muted-foreground: hsl(145 15% 58%) ≈ ~#8AA896
  static const Color mutedForeground = Color(0xFF8AA896);

  // ─── Semantic Colors ──────────────────────────────────────────
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color success = Color(0xFF10B981);
  static const Color info = Color(0xFF3B82F6);

  // ─── Quick Action Card Colors (matching Next.js gradient system) ─
  static const Color emeraldAction = Color(0xFF10B981);
  static const Color blueAction = Color(0xFF3B82F6);
  static const Color violetAction = Color(0xFF8B5CF6);
  static const Color amberAction = Color(0xFFF59E0B);
  static const Color redAction = Color(0xFFEF4444);
  static const Color cyanAction = Color(0xFF06B6D4);

  // ─── Gradient Definitions ─────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF10B981), Color(0xFF14B8A6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF0EA5E9), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glassGradient = LinearGradient(
    colors: [Color(0x12FFFFFF), Color(0x06FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ─── Shadow System ────────────────────────────────────────────
  static List<BoxShadow> get glowShadow => [
        BoxShadow(
          color: primaryGreen.withOpacity(0.2),
          blurRadius: 24,
          spreadRadius: -4,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.25),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get subtleShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.12),
          blurRadius: 6,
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
        color: borderColor ?? Colors.white.withOpacity(0.06),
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
            color: primaryGreen.withOpacity(0.5),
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
            borderRadius: BorderRadius.circular(16),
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
        fontSize: 12, fontWeight: FontWeight.w400,
        color: color.withOpacity(0.7), height: 1.5),
      labelLarge: GoogleFonts.tajawal(
        fontSize: 14, fontWeight: FontWeight.w600, color: color),
      labelMedium: GoogleFonts.tajawal(
        fontSize: 12, fontWeight: FontWeight.w500, color: color),
      labelSmall: GoogleFonts.tajawal(
        fontSize: 10, fontWeight: FontWeight.w500,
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
