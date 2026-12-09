import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_tokens.dart';

/// Fase Lunar Material 3 theme factory aligned with Stitch `Cyberpunk Obsidian`
/// (Dark) and `Light Mode` (Light) Design Systems.
class AppTheme {
  const AppTheme._();

  static const double desktopBreakpoint = 768.0;
  static const double wideHeroBreakpoint = 920.0;
  static const double maxContentWidth = 1140.0;
  static const double cardRadius = 16.0;
  static const double heroRadius = 24.0;

  static ThemeData dark() => _buildTheme(
    brightness: Brightness.dark,
    tokens: LunarThemeColors.dark,
  );

  static ThemeData light() => _buildTheme(
    brightness: Brightness.light,
    tokens: LunarThemeColors.light,
  );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required LunarThemeColors tokens,
  }) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: tokens.accent,
      brightness: brightness,
    ).copyWith(
      primary: tokens.accent,
      onPrimary: tokens.accentForeground,
      secondary: tokens.secondaryCyan,
      tertiary: tokens.tertiaryOrchid,
      surface: tokens.canvas,
      onSurface: tokens.textPrimary,
      surfaceContainerHighest: tokens.cardSubtle,
      outline: tokens.border,
      outlineVariant: tokens.border,
    );

    // Note: construct Flutter's TextTheme directly using individual GoogleFonts
    // style builders (Newsreader serif display + Inter sans UI/telemetry).
    final textTheme = TextTheme(
      displayLarge: GoogleFonts.newsreader(
        fontSize: 48,
        fontWeight: FontWeight.w400,
        height: 1.08,
        letterSpacing: -0.9,
        color: tokens.textPrimary,
      ),
      displayMedium: GoogleFonts.newsreader(
        fontSize: 40,
        fontWeight: FontWeight.w400,
        height: 1.12,
        letterSpacing: -0.7,
        color: tokens.textPrimary,
      ),
      displaySmall: GoogleFonts.newsreader(
        fontSize: 34,
        fontWeight: FontWeight.w400,
        height: 1.15,
        letterSpacing: -0.5,
        color: tokens.textPrimary,
      ),
      headlineLarge: GoogleFonts.newsreader(
        fontSize: 32,
        fontWeight: FontWeight.w500,
        height: 1.18,
        letterSpacing: -0.5,
        color: tokens.textPrimary,
      ),
      headlineMedium: GoogleFonts.newsreader(
        fontSize: 26,
        fontWeight: FontWeight.w500,
        height: 1.22,
        letterSpacing: -0.3,
        color: tokens.textPrimary,
      ),
      headlineSmall: GoogleFonts.newsreader(
        fontSize: 22,
        fontWeight: FontWeight.w500,
        height: 1.25,
        color: tokens.textPrimary,
      ),
      titleLarge: GoogleFonts.newsreader(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        height: 1.25,
        letterSpacing: -0.2,
        color: tokens.textPrimary,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: tokens.textPrimary,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: tokens.textPrimary,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: tokens.textSecondary,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.55,
        color: tokens.textSecondary,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: tokens.textMuted,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 1.1,
        color: tokens.textPrimary,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.9,
        color: tokens.textSecondary,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 10.5,
        fontWeight: FontWeight.w500,
        height: 1.25,
        letterSpacing: 1.0,
        color: tokens.textMuted,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: tokens.canvas,
      textTheme: textTheme,
      dividerColor: tokens.border,
      cardTheme: CardThemeData(
        color: tokens.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: tokens.border),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: tokens.textPrimary,
          shape: const CircleBorder(),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: tokens.cardSubtle,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: tokens.border),
        ),
        textStyle: textTheme.labelSmall?.copyWith(
          color: tokens.textPrimary,
          letterSpacing: 0.3,
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[tokens],
    );
  }
}
