import 'package:flutter/material.dart';

/// Semantic Design System color tokens for **Moonphy** (`moonphy.netdan.dev`),
/// derived from the retro-pop hair palette (`#140148`, `#4A339F`, `#8D1C89`,
/// `#F882A4`, `#16D9D1`) in both Dark (`Moonphy Neon`) and Light (`Sakura Light`).
@immutable
class LunarThemeColors extends ThemeExtension<LunarThemeColors> {
  const LunarThemeColors({
    required this.canvas,
    required this.surface,
    required this.elevatedBar,
    required this.card,
    required this.cardSubtle,
    required this.indigoSurface,
    required this.border,
    required this.neonBorder,
    required this.accent,
    required this.accentGradientStart,
    required this.accentGradientEnd,
    required this.accentForeground,
    required this.accentSoft,
    required this.secondaryCyan,
    required this.tertiaryOrchid,
    required this.milestoneGold,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.moonDiscBackdrop,
    required this.moonLitPrimary,
    required this.moonLitSecondary,
    required this.moonShadow,
    required this.moonGlow,
    required this.calendarMoonBackdrop,
    required this.calendarMoonLitStart,
    required this.calendarMoonLitEnd,
  });

  final Color canvas;
  final Color surface;
  final Color elevatedBar;
  final Color card;
  final Color cardSubtle;
  final Color indigoSurface;
  final Color border;
  final Color neonBorder;
  final Color accent;
  final Color accentGradientStart;
  final Color accentGradientEnd;
  final Color accentForeground;
  final Color accentSoft;
  final Color secondaryCyan;
  final Color tertiaryOrchid;
  final Color milestoneGold;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color moonDiscBackdrop;
  final Color moonLitPrimary;
  final Color moonLitSecondary;
  final Color moonShadow;
  final Color moonGlow;
  final Color calendarMoonBackdrop;
  final Color calendarMoonLitStart;
  final Color calendarMoonLitEnd;

  /// Dark Mode: **Moonphy Neon** (`#0E0524` midnight indigo + `#F882A4` sakura
  /// highlights + `#4A339F`/`#8D1C89` violet-orchid hair gradient + `#16D9D1` pop cyan).
  static const LunarThemeColors dark = LunarThemeColors(
    canvas: Color(0xFF0E0524),
    surface: Color(0xFF140834),
    elevatedBar: Color(0xE0120630),
    card: Color(0xFF1B0D40),
    cardSubtle: Color(0xFF28155B),
    indigoSurface: Color(0xFF170A38),
    border: Color(0xFF3E2873),
    neonBorder: Color(0x66F882A4),
    accent: Color(0xFFF882A4),
    accentGradientStart: Color(0xFFF882A4),
    accentGradientEnd: Color(0xFFF882A4),
    accentForeground: Color(0xFF140148),
    accentSoft: Color(0x2EF882A4),
    secondaryCyan: Color(0xFF16D9D1),
    tertiaryOrchid: Color(0xFFF894AF),
    milestoneGold: Color(0xFFF894AF),
    textPrimary: Color(0xFFF5EEFF),
    textSecondary: Color(0xFFD6C4EC),
    textMuted: Color(0xFF9D8AB8),
    moonDiscBackdrop: Color(0xFF0C1220),
    moonLitPrimary: Color(0xFFF8F4FA),
    moonLitSecondary: Color(0xFFDCD3E8),
    moonShadow: Color(0xFF121626),
    moonGlow: Color(0x5CF882A4),
    calendarMoonBackdrop: Color(0xFF120630),
    calendarMoonLitStart: Color(0xFFFFC5DA),
    calendarMoonLitEnd: Color(0xFF8D1C89),
  );

  /// Light Mode: **Moonphy Sakura Light** (`#FDF8FC` soft sakura-white + `#4A339F`
  /// hair violet + `#D9468F` orchid pink + `#0E9F9A` turquoise).
  static const LunarThemeColors light = LunarThemeColors(
    canvas: Color(0xFFFDF8FC),
    surface: Color(0xFFFFFFFF),
    elevatedBar: Color(0xEBFFFFFF),
    card: Color(0xFFFFFFFF),
    cardSubtle: Color(0xFFF6EEFA),
    indigoSurface: Color(0xFFF5EEFC),
    border: Color(0xFFE7D8F2),
    neonBorder: Color(0x554A339F),
    accent: Color(0xFF4A339F),
    accentGradientStart: Color(0xFF4A339F),
    accentGradientEnd: Color(0xFFD9468F),
    accentForeground: Color(0xFFFFFFFF),
    accentSoft: Color(0x1C4A339F),
    secondaryCyan: Color(0xFF0D9488),
    tertiaryOrchid: Color(0xFFC82F7C),
    milestoneGold: Color(0xFF8D1C89),
    textPrimary: Color(0xFF1B0D3A),
    textSecondary: Color(0xFF523E73),
    textMuted: Color(0xFF7F6B9E),
    moonDiscBackdrop: Color(0xFF0C1220),
    moonLitPrimary: Color(0xFFFFFDF9),
    moonLitSecondary: Color(0xFFE2DAF0),
    moonShadow: Color(0xFF161A2B),
    moonGlow: Color(0x3D8D1C89),
    calendarMoonBackdrop: Color(0xFFEEE5F7),
    calendarMoonLitStart: Color(0xFFF882A4),
    calendarMoonLitEnd: Color(0xFF4A339F),
  );

  @override
  LunarThemeColors copyWith({
    Color? canvas,
    Color? surface,
    Color? elevatedBar,
    Color? card,
    Color? cardSubtle,
    Color? indigoSurface,
    Color? border,
    Color? neonBorder,
    Color? accent,
    Color? accentGradientStart,
    Color? accentGradientEnd,
    Color? accentForeground,
    Color? accentSoft,
    Color? secondaryCyan,
    Color? tertiaryOrchid,
    Color? milestoneGold,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? moonDiscBackdrop,
    Color? moonLitPrimary,
    Color? moonLitSecondary,
    Color? moonShadow,
    Color? moonGlow,
    Color? calendarMoonBackdrop,
    Color? calendarMoonLitStart,
    Color? calendarMoonLitEnd,
  }) {
    return LunarThemeColors(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      elevatedBar: elevatedBar ?? this.elevatedBar,
      card: card ?? this.card,
      cardSubtle: cardSubtle ?? this.cardSubtle,
      indigoSurface: indigoSurface ?? this.indigoSurface,
      border: border ?? this.border,
      neonBorder: neonBorder ?? this.neonBorder,
      accent: accent ?? this.accent,
      accentGradientStart: accentGradientStart ?? this.accentGradientStart,
      accentGradientEnd: accentGradientEnd ?? this.accentGradientEnd,
      accentForeground: accentForeground ?? this.accentForeground,
      accentSoft: accentSoft ?? this.accentSoft,
      secondaryCyan: secondaryCyan ?? this.secondaryCyan,
      tertiaryOrchid: tertiaryOrchid ?? this.tertiaryOrchid,
      milestoneGold: milestoneGold ?? this.milestoneGold,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      moonDiscBackdrop: moonDiscBackdrop ?? this.moonDiscBackdrop,
      moonLitPrimary: moonLitPrimary ?? this.moonLitPrimary,
      moonLitSecondary: moonLitSecondary ?? this.moonLitSecondary,
      moonShadow: moonShadow ?? this.moonShadow,
      moonGlow: moonGlow ?? this.moonGlow,
      calendarMoonBackdrop: calendarMoonBackdrop ?? this.calendarMoonBackdrop,
      calendarMoonLitStart: calendarMoonLitStart ?? this.calendarMoonLitStart,
      calendarMoonLitEnd: calendarMoonLitEnd ?? this.calendarMoonLitEnd,
    );
  }

  @override
  LunarThemeColors lerp(ThemeExtension<LunarThemeColors>? other, double t) {
    if (other is! LunarThemeColors) return this;
    return LunarThemeColors(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      elevatedBar: Color.lerp(elevatedBar, other.elevatedBar, t) ?? elevatedBar,
      card: Color.lerp(card, other.card, t) ?? card,
      cardSubtle: Color.lerp(cardSubtle, other.cardSubtle, t) ?? cardSubtle,
      indigoSurface:
          Color.lerp(indigoSurface, other.indigoSurface, t) ?? indigoSurface,
      border: Color.lerp(border, other.border, t) ?? border,
      neonBorder: Color.lerp(neonBorder, other.neonBorder, t) ?? neonBorder,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      accentGradientStart:
          Color.lerp(accentGradientStart, other.accentGradientStart, t) ??
          accentGradientStart,
      accentGradientEnd:
          Color.lerp(accentGradientEnd, other.accentGradientEnd, t) ??
          accentGradientEnd,
      accentForeground:
          Color.lerp(accentForeground, other.accentForeground, t) ??
          accentForeground,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t) ?? accentSoft,
      secondaryCyan:
          Color.lerp(secondaryCyan, other.secondaryCyan, t) ?? secondaryCyan,
      tertiaryOrchid:
          Color.lerp(tertiaryOrchid, other.tertiaryOrchid, t) ?? tertiaryOrchid,
      milestoneGold:
          Color.lerp(milestoneGold, other.milestoneGold, t) ?? milestoneGold,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      moonDiscBackdrop:
          Color.lerp(moonDiscBackdrop, other.moonDiscBackdrop, t) ??
          moonDiscBackdrop,
      moonLitPrimary:
          Color.lerp(moonLitPrimary, other.moonLitPrimary, t) ?? moonLitPrimary,
      moonLitSecondary:
          Color.lerp(moonLitSecondary, other.moonLitSecondary, t) ??
          moonLitSecondary,
      moonShadow: Color.lerp(moonShadow, other.moonShadow, t) ?? moonShadow,
      moonGlow: Color.lerp(moonGlow, other.moonGlow, t) ?? moonGlow,
      calendarMoonBackdrop:
          Color.lerp(calendarMoonBackdrop, other.calendarMoonBackdrop, t) ??
          calendarMoonBackdrop,
      calendarMoonLitStart:
          Color.lerp(calendarMoonLitStart, other.calendarMoonLitStart, t) ??
          calendarMoonLitStart,
      calendarMoonLitEnd:
          Color.lerp(calendarMoonLitEnd, other.calendarMoonLitEnd, t) ??
          calendarMoonLitEnd,
    );
  }
}

/// Convenient BuildContext accessor for Design System tokens.
extension LunarThemeContext on BuildContext {
  LunarThemeColors get lunarColors =>
      Theme.of(this).extension<LunarThemeColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? LunarThemeColors.dark
          : LunarThemeColors.light);
}
