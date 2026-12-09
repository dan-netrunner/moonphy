import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../domain/lunar_day.dart';
import '../domain/spanish_date_formatter.dart';
import '../l10n/app_strings.dart';
import '../theme/app_tokens.dart';
import 'moon_phase_illustration.dart';

/// Circular orbital arc 5-day lunar forecast (`[d-2, d-1, selected, d+1, d+2]`):
/// draws a pronounced circular orbital arc rising from the bottom corners to a
/// central apex, places luminous nodes directly on the arc line, positions each
/// day's moon above its node along the curve, and shows date + illumination %
/// neatly below each node.
class FiveDayStrip extends StatelessWidget {
  const FiveDayStrip({
    super.key,
    required this.days,
    required this.today,
    required this.onSelectDate,
  });

  final List<LunarDay> days;
  final DateTime today;
  final ValueChanged<DateTime> onSelectDate;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final strings = AppStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isCompact = width < 460;

        final itemWidth = isCompact
            ? (width / 5.15).clamp(58.0, 82.0)
            : (width / 5.3).clamp(84.0, 114.0);
        final halfSpan = ((width - itemWidth) / 2).clamp(90.0, 260.0);
        final maxAngle = isCompact ? 0.68 : 0.72; // ~39° mobile, ~41° desktop
        final radius = halfSpan / math.sin(maxAngle);

        final centerMoonSize = isCompact ? 30.0 : 38.0;
        final sideMoonSize = isCompact ? 22.0 : 28.0;
        final apexDotY = centerMoonSize + (isCompact ? 22.0 : 26.0);
        final arcCenter = Offset(width / 2, apexDotY + radius);

        final outerDrop = radius * (1.0 - math.cos(maxAngle));
        final totalHeight =
            apexDotY + outerDrop + (isCompact ? 50.0 : 54.0);

        return SizedBox(
          width: width,
          height: totalHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Circular orbital arc line rising from the bottom edge
              Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(
                    painter: _CircularOrbitalArcPainter(
                      arcCenter: arcCenter,
                      radius: radius,
                      accentColor: colors.accent,
                      secondaryCyan: colors.secondaryCyan,
                      isDark: isDark,
                    ),
                  ),
                ),
              ),

              // 5 interactive lunar nodes arranged directly along the circular arc
              for (var index = 0; index < days.length; index++)
                _buildArcDayNode(
                  context: context,
                  index: index,
                  day: days[index],
                  arcCenter: arcCenter,
                  radius: radius,
                  maxAngle: maxAngle,
                  itemWidth: itemWidth,
                  centerMoonSize: centerMoonSize,
                  sideMoonSize: sideMoonSize,
                  isCompact: isCompact,
                  isDark: isDark,
                  colors: colors,
                  strings: strings,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildArcDayNode({
    required BuildContext context,
    required int index,
    required LunarDay day,
    required Offset arcCenter,
    required double radius,
    required double maxAngle,
    required double itemWidth,
    required double centerMoonSize,
    required double sideMoonSize,
    required bool isCompact,
    required bool isDark,
    required LunarThemeColors colors,
    required AppStrings strings,
  }) {
    final offsetStep = index - 2; // -2, -1, 0, +1, +2
    final distance = offsetStep.abs();
    final isCenter = distance == 0;
    final angle = (offsetStep / 2.0) * maxAngle;

    final dotX = arcCenter.dx + radius * math.sin(angle);
    final dotY = arcCenter.dy - radius * math.cos(angle);

    final moonSize = isCenter ? centerMoonSize : sideMoonSize;
    final dotDiameter = isCenter ? 12.0 : 9.0;
    final moonToDotGap = isCenter ? 9.0 : 7.0;
    const topPad = 4.0;

    // Position widget so the glowing node center lands exactly on (dotX, dotY)
    final nodeCenterOffsetFromTop =
        topPad + moonSize + moonToDotGap + (dotDiameter / 2);

    final label = SpanishDateFormatter.stripLabel(
      day.date,
      today,
      languageCode: strings.languageCode,
    ).toUpperCase();
    final localizedPhase = strings.phaseName(day.phaseType);

    return Positioned(
      left: dotX - itemWidth / 2,
      top: dotY - nodeCenterOffsetFromTop,
      width: itemWidth,
      child: Semantics(
        button: true,
        selected: isCenter,
        label:
            '$label, $localizedPhase, ${strings.illuminationShort(day.illuminationPercent)}',
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            key: Key('strip_day_offset_$offsetStep'),
            onTap: () => onSelectDate(day.date),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.only(top: topPad, bottom: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Stylized neon moon sitting directly above the arc node
                  AnimatedScale(
                    duration: const Duration(milliseconds: 220),
                    scale: isCenter ? 1.0 : 0.94,
                    child: MoonPhaseIllustration(
                      phaseFraction: day.phaseFraction,
                      size: moonSize,
                      neonStyle: true,
                      showGlow: isCenter,
                      isHighlighted: isCenter,
                      semanticsLabel: localizedPhase,
                    ),
                  ),

                  SizedBox(height: moonToDotGap),

                  // Luminous orbital node dot anchored right on the arc line
                  Container(
                    width: dotDiameter,
                    height: dotDiameter,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isCenter
                          ? (isDark ? const Color(0xFFF5ECFF) : colors.accent)
                          : (isDark
                                ? colors.textSecondary.withValues(alpha: 0.85)
                                : colors.accent.withValues(alpha: 0.45)),
                      border: Border.all(
                        color: isCenter
                            ? colors.accent
                            : (isDark
                                  ? colors.accent.withValues(alpha: 0.45)
                                  : colors.surface),
                        width: isCenter ? 2.0 : 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colors.accent.withValues(
                            alpha: isCenter ? 0.85 : 0.32,
                          ),
                          blurRadius: isCenter ? 12 : 6,
                          spreadRadius: isCenter ? 1.5 : 0,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Short date label below node
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: isCompact ? 9.5 : 10.5,
                      letterSpacing: 0.9,
                      fontWeight: isCenter ? FontWeight.w700 : FontWeight.w600,
                      color: isCenter
                          ? (isDark ? colors.textPrimary : colors.accent)
                          : colors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 2),

                  // Illumination percentage
                  Text(
                    '${day.illuminationPercent}%',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontSize: isCompact ? 10 : 11,
                      letterSpacing: 0.2,
                      fontWeight: isCenter ? FontWeight.w700 : FontWeight.w400,
                      color: isCenter
                          ? (isDark ? colors.secondaryCyan : colors.accent)
                          : colors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircularOrbitalArcPainter extends CustomPainter {
  const _CircularOrbitalArcPainter({
    required this.arcCenter,
    required this.radius,
    required this.accentColor,
    required this.secondaryCyan,
    required this.isDark,
  });

  final Offset arcCenter;
  final double radius;
  final Color accentColor;
  final Color secondaryCyan;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final circleRect = Rect.fromCircle(center: arcCenter, radius: radius);

    // Subtle luminous orbital dome glow beneath the arc
    final domeFillPaint = Paint()
      ..shader = RadialGradient(
        center: Alignment(
          0.0,
          ((arcCenter.dy - radius) / size.height) * 2.0 - 1.0,
        ),
        radius: 1.05,
        colors: [
          accentColor.withValues(alpha: isDark ? 0.11 : 0.08),
          accentColor.withValues(alpha: isDark ? 0.03 : 0.02),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawCircle(arcCenter, radius, domeFillPaint);

    // Soft outer neon glow along the circular arc
    final glowStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5.0)
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          accentColor.withValues(alpha: 0.0),
          accentColor.withValues(alpha: isDark ? 0.35 : 0.24),
          secondaryCyan.withValues(alpha: isDark ? 0.28 : 0.16),
          accentColor.withValues(alpha: isDark ? 0.35 : 0.24),
          accentColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.22, 0.50, 0.78, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawArc(circleRect, -math.pi, math.pi, false, glowStroke);

    // Crisp orbital line passing directly through the 5 day nodes
    final lineStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          accentColor.withValues(alpha: isDark ? 0.14 : 0.16),
          accentColor.withValues(alpha: isDark ? 0.62 : 0.55),
          accentColor.withValues(alpha: isDark ? 0.14 : 0.16),
        ],
        stops: const [0.0, 0.50, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawArc(circleRect, -math.pi, math.pi, false, lineStroke);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CircularOrbitalArcPainter oldDelegate) {
    return oldDelegate.arcCenter != arcCenter ||
        oldDelegate.radius != radius ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.secondaryCyan != secondaryCyan ||
        oldDelegate.isDark != isDark;
  }
}
