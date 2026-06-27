import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Dark Botanical theme for GhostCam.
///
/// Deep black canvas with warm pink / gold / terracotta accents, Cormorant
/// serif typography (italic for signature moments), pill-shaped controls, and
/// subtle motion. Premium and quiet - no glows, no neon, no glassmorphism.
class AppTheme {
  AppTheme._();

  // --- Core palette ---
  static const Color background = Color(0xFF0F0F0F);
  static const Color surface = Color(0xFF17150F);
  static const Color surfaceVariant = Color(0xFF211E18);
  static const Color border = Color(0xFF2A2620);
  static const Color onSurface = Color(0xFFE8E4DF);
  static const Color onSurfaceMuted = Color(0xFF9A9590);

  // Warm accents.
  static const Color gold = Color(0xFFD4A574); // primary accent / CTAs
  static const Color premiumGold = Color(0xFFC9B896);
  static const Color softPink = Color(0xFFE8B4B8);
  static const Color terracotta = Color(0xFFC4856A);

  /// Primary accent (solid) used where a single color is needed.
  static const Color accent = gold;

  /// Decorative warm gradient for background circles only (not buttons).
  static const LinearGradient warmGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [softPink, gold, terracotta],
  );

  /// Italic signature style (Cormorant italic) for headlines / accents.
  static TextStyle italic({
    double size = 24,
    FontWeight weight = FontWeight.w500,
    Color color = onSurface,
    double letterSpacing = 0,
  }) =>
      GoogleFonts.cormorant(
        fontSize: size,
        fontWeight: weight,
        fontStyle: FontStyle.italic,
        color: color,
        letterSpacing: letterSpacing,
      );

  static ThemeData get dark {
    const colorScheme = ColorScheme.dark(
      primary: gold,
      onPrimary: Color(0xFF1A140A),
      secondary: terracotta,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerHighest: surfaceVariant,
      error: Color(0xFFC0656A),
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      canvasColor: background,
    );

    // Cormorant for display/body/captions; IBM Plex Sans for UI labels.
    final displayText = GoogleFonts.cormorantTextTheme(base.textTheme).apply(
      bodyColor: onSurface,
      displayColor: onSurface,
    );

    final labelSmall = GoogleFonts.ibmPlexSans(
      textStyle: displayText.labelSmall,
      color: onSurfaceMuted,
      letterSpacing: 0.6,
      fontWeight: FontWeight.w500,
    );
    final labelMedium = GoogleFonts.ibmPlexSans(
      textStyle: displayText.labelMedium,
      color: onSurfaceMuted,
      letterSpacing: 0.4,
      fontWeight: FontWeight.w500,
    );

    final textTheme = displayText.copyWith(
      displayLarge: displayText.displayLarge?.copyWith(
        letterSpacing: -0.5,
        fontWeight: FontWeight.w700,
      ),
      displayMedium: displayText.displayMedium?.copyWith(
        letterSpacing: -0.4,
        fontWeight: FontWeight.w700,
      ),
      headlineLarge: displayText.headlineLarge?.copyWith(
        letterSpacing: -0.3,
        fontWeight: FontWeight.w700,
      ),
      headlineMedium: displayText.headlineMedium?.copyWith(
        letterSpacing: -0.2,
        fontWeight: FontWeight.w600,
      ),
      titleLarge: displayText.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: displayText.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
      ),
      bodyMedium: displayText.bodyMedium?.copyWith(
        height: 1.6,
        fontSize: 16,
      ),
      labelSmall: labelSmall,
      labelMedium: labelMedium,
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: onSurface,
        titleTextStyle: TextStyle(
          color: gold,
          fontSize: 26,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: border, width: 1),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: gold,
        foregroundColor: Color(0xFF1A140A),
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(999)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: const Color(0xFF1A140A),
          minimumSize: const Size.fromHeight(54),
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: GoogleFonts.ibmPlexSans(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: gold,
          textStyle: GoogleFonts.ibmPlexSans(
            fontWeight: FontWeight.w500,
            letterSpacing: 0.2,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: false,
        hintStyle: const TextStyle(color: onSurfaceMuted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: gold, width: 2),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: surfaceVariant,
        contentTextStyle: const TextStyle(color: onSurface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: border, width: 1),
        ),
        actionTextColor: gold,
      ),
      dividerTheme: const DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      iconTheme: const IconThemeData(color: onSurface, size: 24),
      sliderTheme: const SliderThemeData(
        trackHeight: 2,
        activeTrackColor: gold,
        inactiveTrackColor: Color(0xFF2A2620),
        thumbColor: gold,
        overlayColor: Color(0x22D4A574),
      ),
    );
  }

  // --- Convenience accessors ---
  static Color get mutedText => onSurfaceMuted;
}
