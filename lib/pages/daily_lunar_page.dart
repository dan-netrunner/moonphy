import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/lunar_repository.dart';
import '../data/tarot_service.dart';
import '../domain/lunar_calculator.dart';
import '../domain/spanish_date_formatter.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/lunar_rotation_controller.dart';
import '../widgets/five_day_strip.dart';
import '../widgets/moon_phase_illustration.dart';
import '../widgets/tarot_reading_dialog.dart';

/// Main page ("Hoy" / "Today"): mobile-first centered layout (which stays
/// harmoniously centered in the middle of the screen on desktop too) blending
/// the Moonphy Neon / Light Mode aesthetic with:
/// 1. Centered phase title, local date subtitle, editorial description &
///    "Ver mi futuro" / "See my future" neon CTA above the Moon.
/// 2. Concentric neon orbital aperture housing the photorealistic NASA LRO Moon
///    (with permanent 3D rotation Easter Egg) flanked by `<` and `>` arrows.
/// 3. Centered 3 astronomical metric pills below the Moon.
/// 4. Curved circular orbital arc 5-day lunar forecast at the bottom.
class DailyLunarPage extends StatefulWidget {
  const DailyLunarPage({
    super.key,
    required this.selectedDate,
    required this.today,
    required this.repository,
    required this.tarotService,
    required this.onSelectDate,
    this.rotationController,
  });

  final DateTime selectedDate;
  final DateTime today;
  final LunarRepository repository;
  final TarotService tarotService;
  final ValueChanged<DateTime> onSelectDate;
  final LunarRotationController? rotationController;

  @override
  State<DailyLunarPage> createState() => _DailyLunarPageState();
}

class _DailyLunarPageState extends State<DailyLunarPage> {
  int _slideDirection = 1;

  @override
  void initState() {
    super.initState();
    widget.repository.ensureDayLoaded(widget.selectedDate);
  }

  @override
  void didUpdateWidget(covariant DailyLunarPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedDate != widget.selectedDate ||
        oldWidget.repository != widget.repository) {
      widget.repository.ensureDayLoaded(widget.selectedDate);
    }
  }

  void _stepDay(int delta) {
    setState(() {
      _slideDirection = delta >= 0 ? 1 : -1;
    });
    final nextDate = DateTime(
      widget.selectedDate.year,
      widget.selectedDate.month,
      widget.selectedDate.day + delta,
    );
    widget.onSelectDate(nextDate);
  }

  void _selectExplicitDate(DateTime date) {
    final normalized = LunarCalculator.normalizeDate(date);
    final current = LunarCalculator.normalizeDate(widget.selectedDate);
    if (normalized == current) return;
    setState(() {
      _slideDirection = normalized.isAfter(current) ? 1 : -1;
    });
    widget.onSelectDate(normalized);
  }

  void _openTarotOracle() {
    TarotReadingDialog.show(
      context,
      tarotService: widget.tarotService,
    );
  }

  Widget _buildSlideTransition(Widget child, Animation<double> animation) {
    final slide = Tween<Offset>(
      begin: Offset(_slideDirection * 0.08, 0),
      end: Offset.zero,
    ).animate(animation);
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(position: slide, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final strings = AppStrings.of(context);

    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final lunarDay = widget.repository.getDay(widget.selectedDate);
        final fiveDays = widget.repository.getFiveDayWindow(
          widget.selectedDate,
        );
        final subtitle = SpanishDateFormatter.heroSubtitle(
          widget.selectedDate,
          widget.today,
          languageCode: strings.languageCode,
        );
        final phaseTitle = strings.phaseName(lunarDay.phaseType);
        final phaseDescription = strings.phaseDescription(lunarDay.phaseType);

        return CallbackShortcuts(
          bindings: <ShortcutActivator, VoidCallback>{
            const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                _stepDay(-1),
            const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                _stepDay(1),
          },
          child: Focus(
            autofocus: true,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (details) {
                final velocity = details.primaryVelocity ?? 0;
                if (velocity < -180) {
                  _stepDay(1);
                } else if (velocity > 180) {
                  _stepDay(-1);
                }
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isDesktop =
                      constraints.maxWidth >= AppTheme.desktopBreakpoint;
                  final apertureSize = isDesktop
                      ? 286.0
                      : (constraints.maxWidth < 380 ? 204.0 : 232.0);
                  final arrowSpacing = isDesktop
                      ? 52.0
                      : (constraints.maxWidth < 380 ? 12.0 : 18.0);

                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      isDesktop ? 32 : 16,
                      isDesktop ? 26 : 16,
                      isDesktop ? 32 : 16,
                      isDesktop ? 16 : 8,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight:
                            (constraints.maxHeight - (isDesktop ? 42 : 24))
                                .clamp(0.0, double.infinity),
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // 1. Centered Editorial Header: Date, Phase Name, Description & "Ver mi futuro" CTA above the Moon
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 260),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeInCubic,
                                    transitionBuilder: _buildSlideTransition,
                                    child: Column(
                                      key: ValueKey<String>(
                                        'header_${lunarDay.date.toIso8601String()}_${lunarDay.phaseType.name}',
                                      ),
                                      children: [
                                        Text(
                                          subtitle.toUpperCase(),
                                          key: const Key('daily_date_subtitle'),
                                          textAlign: TextAlign.center,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                color: colors.accent,
                                                fontSize: isDesktop ? 11.5 : 11,
                                                letterSpacing: 1.9,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          phaseTitle,
                                          key: const Key('daily_phase_title'),
                                          textAlign: TextAlign.center,
                                          style: isDesktop
                                              ? Theme.of(context)
                                                    .textTheme
                                                    .displayMedium
                                                    ?.copyWith(fontSize: 42)
                                              : Theme.of(context)
                                                    .textTheme
                                                    .displaySmall
                                                    ?.copyWith(fontSize: 32),
                                        ),
                                        if (lunarDay.milestone != null &&
                                            lunarDay.milestoneLocalTime !=
                                                null) ...[
                                          const SizedBox(height: 10),
                                          _MilestoneTimeBadge(
                                            text: strings
                                                .principalMilestoneBadge(
                                                  lunarDay.milestoneLocalTime!,
                                                ),
                                          ),
                                        ],
                                        const SizedBox(height: 10),
                                        ConstrainedBox(
                                          constraints: const BoxConstraints(
                                            maxWidth: 480,
                                          ),
                                          child: Text(
                                            phaseDescription,
                                            textAlign: TextAlign.center,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  color: colors.textSecondary,
                                                  height: 1.55,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  _FutureOracleButton(
                                    label: strings.seeMyFutureCta.toUpperCase(),
                                    onPressed: _openTarotOracle,
                                  ),
                                ],
                              ),

                              SizedBox(height: isDesktop ? 24 : 20),

                              // 2. Centered Moon Aperture Flanked by < and > Arrows
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  _DayStepButton(
                                    buttonKey: const Key('prev_day_button'),
                                    icon: Icons.chevron_left_rounded,
                                    tooltip: strings.prevDayTooltip,
                                    onPressed: () => _stepDay(-1),
                                  ),
                                  SizedBox(width: arrowSpacing),
                                  AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 280),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeInCubic,
                                    transitionBuilder: _buildSlideTransition,
                                    child: HeroLunarAperture(
                                      key: ValueKey<String>(
                                        'hero_moon_${lunarDay.date.toIso8601String()}',
                                      ),
                                      phaseFraction: lunarDay.phaseFraction,
                                      apertureSize: apertureSize,
                                      rotationController:
                                          widget.rotationController,
                                      semanticsLabel:
                                          '$phaseTitle, ${strings.illuminationShort(lunarDay.illuminationPercent)}',
                                    ),
                                  ),
                                  SizedBox(width: arrowSpacing),
                                  _DayStepButton(
                                    buttonKey: const Key('next_day_button'),
                                    icon: Icons.chevron_right_rounded,
                                    tooltip: strings.nextDayTooltip,
                                    onPressed: () => _stepDay(1),
                                  ),
                                ],
                              ),

                              SizedBox(height: isDesktop ? 26 : 20),

                              // 3. Centered 3 Astronomical Metric Pills (Moonphy Neon / Light Mode)
                              Wrap(
                                spacing: 12,
                                runSpacing: 10,
                                alignment: WrapAlignment.center,
                                children: [
                                  _MetricPill(
                                    icon: Icons.brightness_6_rounded,
                                    iconColor: colors.accent,
                                    text: strings.illuminationValue(
                                      lunarDay.illuminationPercent,
                                    ),
                                  ),
                                  _MetricPill(
                                    icon: Icons.schedule_rounded,
                                    iconColor: colors.accent,
                                    text: strings.lunarAgeValue(
                                      lunarDay.ageDays,
                                    ),
                                  ),
                                  _MetricPill(
                                    icon: Icons.autorenew_rounded,
                                    iconColor: colors.secondaryCyan,
                                    text: strings.cycleValue(lunarDay.isWaxing),
                                  ),
                                ],
                              ),

                              SizedBox(height: isDesktop ? 24 : 18),

                              // 4. Bottom Circular Orbital Arc 5-Day Forecast
                              ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 640,
                                ),
                                child: FiveDayStrip(
                                  days: fiveDays,
                                  today: widget.today,
                                  onSelectDate: _selectExplicitDate,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MilestoneTimeBadge extends StatelessWidget {
  const _MilestoneTimeBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    return Container(
      key: const Key('daily_milestone_time_badge'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: colors.tertiaryOrchid.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colors.tertiaryOrchid.withValues(alpha: 0.45),
        ),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colors.tertiaryOrchid,
          letterSpacing: 0.6,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FutureOracleButton extends StatelessWidget {
  const _FutureOracleButton({
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;

    return Material(
      color: colors.accent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        key: const Key('tarot_future_button'),
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                size: 16,
                color: colors.accentForeground,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.accentForeground,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayStepButton extends StatelessWidget {
  const _DayStepButton({
    required this.buttonKey,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final Key buttonKey;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: isDark
            ? colors.indigoSurface.withValues(alpha: 0.85)
            : colors.card,
        shape: CircleBorder(
          side: BorderSide(
            color: isDark
                ? colors.accent.withValues(alpha: 0.30)
                : colors.border,
          ),
        ),
        child: InkWell(
          key: buttonKey,
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(icon, size: 24, color: colors.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _MetricPill extends StatelessWidget {
  const _MetricPill({
    required this.icon,
    required this.iconColor,
    required this.text,
  });

  final IconData icon;
  final Color iconColor;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: isDark ? colors.card.withValues(alpha: 0.88) : colors.card,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDark
              ? colors.accent.withValues(alpha: 0.24)
              : colors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: iconColor),
          const SizedBox(width: 8),
          Text(
            text,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: 13,
              letterSpacing: 0.1,
              fontWeight: FontWeight.w500,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
