import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/lunar_repository.dart';
import '../domain/lunar_calculator.dart';
import '../domain/lunar_day.dart';
import '../domain/lunar_phase_type.dart';
import '../domain/spanish_date_formatter.dart';
import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../widgets/moon_phase_illustration.dart';

/// Moonphy Neon (Dark) & Light Mode (Light) Monthly Lunar Calendar displaying
/// all 28 / 29 / 30 / 31 days of any previous, current, or future month,
/// synchronized with the official USNO `/api/moon/phases/date` API in the
/// user's local timezone and language.
class MonthlyCalendarPage extends StatefulWidget {
  const MonthlyCalendarPage({
    super.key,
    required this.today,
    required this.selectedDate,
    required this.displayedMonth,
    required this.repository,
    required this.onChangeMonth,
    required this.onSelectDayInMonth,
    required this.onOpenInDailyView,
  });

  final DateTime today;
  final DateTime selectedDate;
  final DateTime displayedMonth;
  final LunarRepository repository;
  final ValueChanged<DateTime> onChangeMonth;
  final ValueChanged<DateTime> onSelectDayInMonth;
  final ValueChanged<DateTime> onOpenInDailyView;

  @override
  State<MonthlyCalendarPage> createState() => _MonthlyCalendarPageState();
}

class _MonthlyCalendarPageState extends State<MonthlyCalendarPage> {
  @override
  void initState() {
    super.initState();
    widget.repository.ensureMonthLoaded(
      widget.displayedMonth.year,
      widget.displayedMonth.month,
    );
  }

  @override
  void didUpdateWidget(covariant MonthlyCalendarPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.displayedMonth != widget.displayedMonth ||
        oldWidget.repository != widget.repository) {
      widget.repository.ensureMonthLoaded(
        widget.displayedMonth.year,
        widget.displayedMonth.month,
      );
    }
  }

  void _stepMonth(int delta) {
    final target = DateTime(
      widget.displayedMonth.year,
      widget.displayedMonth.month + delta,
      1,
    );
    widget.onChangeMonth(target);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final strings = AppStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListenableBuilder(
      listenable: widget.repository,
      builder: (context, _) {
        final year = widget.displayedMonth.year;
        final month = widget.displayedMonth.month;
        final monthDays = widget.repository.getMonth(year, month);
        final milestones = LunarCalculator.extractMilestones(monthDays);
        final leadingEmptyCells = monthDays.first.date.weekday - 1;
        final totalGridCells = leadingEmptyCells + monthDays.length;
        final isCurrentMonth =
            year == widget.today.year && month == widget.today.month;

        final LunarDay focusedDay = monthDays.firstWhere(
          (d) => d.isSameDate(widget.selectedDate),
          orElse: () => monthDays.firstWhere(
            (d) => d.isSameDate(widget.today),
            orElse: () => monthDays.first,
          ),
        );

        final weekdayHeaders = SpanishDateFormatter.weekdayHeadersFor(
          strings.languageCode,
        );

        return LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop =
                constraints.maxWidth >= AppTheme.desktopBreakpoint;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 32 : 12,
                vertical: isDesktop ? 24 : 14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Month Header Row matching Stitch Moonphy Neon & Light Mode
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _MonthNavButton(
                            buttonKey: const Key('prev_month_button'),
                            icon: Icons.chevron_left_rounded,
                            tooltip: strings.prevMonthTooltip,
                            onPressed: () => _stepMonth(-1),
                          ),
                          Text(
                            SpanishDateFormatter.monthYear(
                              year,
                              month,
                              languageCode: strings.languageCode,
                            ),
                            key: const Key('monthly_header_title'),
                            style: isDesktop
                                ? Theme.of(context).textTheme.headlineLarge
                                      ?.copyWith(fontSize: 34)
                                : Theme.of(context).textTheme.headlineMedium,
                          ),
                          _MonthNavButton(
                            buttonKey: const Key('next_month_button'),
                            icon: Icons.chevron_right_rounded,
                            tooltip: strings.nextMonthTooltip,
                            onPressed: () => _stepMonth(1),
                          ),
                          Text(
                            strings.daysCountBadge(monthDays.length).toUpperCase(),
                            key: const Key('monthly_day_count_label'),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: colors.textMuted,
                                  letterSpacing: 1.2,
                                ),
                          ),
                          if (isCurrentMonth)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? colors.secondaryCyan.withValues(
                                        alpha: 0.14,
                                      )
                                    : colors.indigoSurface,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: isDark
                                      ? colors.secondaryCyan.withValues(
                                          alpha: 0.40,
                                        )
                                      : colors.border,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      color: isDark
                                          ? colors.secondaryCyan
                                          : colors.accent,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    strings.currentMonthBadge.toUpperCase(),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          color: isDark
                                              ? colors.secondaryCyan
                                              : colors.accent,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 1.2,
                                        ),
                                  ),
                                ],
                              ),
                            )
                          else
                            TextButton.icon(
                              key: const Key('current_month_button'),
                              onPressed: () => widget.onChangeMonth(
                                DateTime(
                                  widget.today.year,
                                  widget.today.month,
                                  1,
                                ),
                              ),
                              icon: Icon(
                                Icons.calendar_today_rounded,
                                size: 14,
                                color: colors.accent,
                              ),
                              label: Text(
                                strings.backToCurrentMonth,
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: colors.accent,
                                      letterSpacing: 0.4,
                                    ),
                              ),
                            ),
                        ],
                      ),
                      if (isDesktop)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 15,
                              color: colors.accent,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              strings.selectDayHint,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // 4-Milestone Lunar Summary Cards (4 columns desktop, 2x2 mobile)
                  if (milestones.isNotEmpty) ...[
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: milestones.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: isDesktop ? 4 : 2,
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        mainAxisExtent: isDesktop ? 74 : 68,
                      ),
                      itemBuilder: (context, index) {
                        final m = milestones[index];
                        final isSelected = m.isSameDate(focusedDay.date);
                        final isFullMoon =
                            m.milestone == LunarPhaseType.fullMoon;
                        final dateText = SpanishDateFormatter.shortDayMonth(
                          m.date,
                          languageCode: strings.languageCode,
                        ).toUpperCase();
                        final dateLabel = m.milestoneLocalTime != null
                            ? '$dateText • ${m.milestoneLocalTime}'
                            : dateText;

                        final borderColor = isSelected
                            ? colors.accent
                            : (isFullMoon
                                  ? colors.tertiaryOrchid.withValues(
                                      alpha: isDark ? 0.55 : 0.45,
                                    )
                                  : colors.border);

                        return Material(
                          color: isSelected
                              ? colors.accentSoft
                              : (isFullMoon && isDark
                                    ? colors.indigoSurface
                                    : colors.card),
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            onTap: () => widget.onSelectDayInMonth(m.date),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: borderColor,
                                  width: isSelected || isFullMoon ? 1.4 : 1.0,
                                ),
                                boxShadow: isFullMoon
                                    ? [
                                        BoxShadow(
                                          color: colors.tertiaryOrchid
                                              .withValues(
                                                alpha: isDark ? 0.16 : 0.10,
                                              ),
                                          blurRadius: 16,
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Row(
                                children: [
                                  MoonPhaseIllustration(
                                    phaseFraction:
                                        m.milestone!.canonicalPhaseFraction,
                                    size: isDesktop ? 34 : 28,
                                    neonStyle: true,
                                    showGlow: isFullMoon,
                                    isHighlighted: isFullMoon,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          strings.phaseName(m.milestone!),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                color: colors.textPrimary,
                                                fontSize: isDesktop ? 13 : 12,
                                              ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          dateLabel,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelSmall
                                              ?.copyWith(
                                                fontSize: 10.5,
                                                letterSpacing: 0.7,
                                                fontWeight: isFullMoon
                                                    ? FontWeight.w700
                                                    : FontWeight.w500,
                                                color: isFullMoon
                                                    ? colors.tertiaryOrchid
                                                    : colors.textMuted,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                  ],

                  // Main Calendar Card Container
                  Container(
                    padding: EdgeInsets.all(isDesktop ? 18 : 10),
                    decoration: BoxDecoration(
                      color: isDark
                          ? colors.surface.withValues(alpha: 0.88)
                          : colors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark
                            ? colors.accent.withValues(alpha: 0.16)
                            : colors.border,
                      ),
                      boxShadow: !isDark
                          ? [
                              BoxShadow(
                                color: colors.accent.withValues(alpha: 0.06),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ]
                          : null,
                    ),
                    child: Column(
                      children: [
                        // Weekday Headers (SÁB in cyan, DOM in orchid/violet)
                        Row(
                          children: List<Widget>.generate(
                            weekdayHeaders.length,
                            (idx) {
                              final headerColor = switch (idx) {
                                5 => colors.secondaryCyan,
                                6 => colors.tertiaryOrchid,
                                _ => colors.textMuted,
                              };
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: 4,
                                    bottom: 12,
                                  ),
                                  child: Text(
                                    weekdayHeaders[idx],
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(
                                          fontSize: 11,
                                          letterSpacing: 1.4,
                                          fontWeight: idx >= 5
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          color: headerColor,
                                        ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),

                        // 7-Column Monthly Grid (28 / 29 / 30 / 31 days)
                        GridView.builder(
                          key: Key('monthly_grid_${year}_$month'),
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: totalGridCells,
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 7,
                                mainAxisSpacing: isDesktop ? 10 : 6,
                                crossAxisSpacing: isDesktop ? 10 : 5,
                                childAspectRatio: isDesktop ? 1.08 : 0.64,
                              ),
                          itemBuilder: (context, index) {
                            if (index < leadingEmptyCells) {
                              return Container(
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? colors.canvas.withValues(alpha: 0.35)
                                      : colors.indigoSurface.withValues(
                                          alpha: 0.55,
                                        ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              );
                            }
                            final day = monthDays[index - leadingEmptyCells];
                            final isToday = day.isSameDate(widget.today);
                            final isSelected = day.isSameDate(focusedDay.date);

                            return _CalendarDayCell(
                              day: day,
                              isToday: isToday,
                              isSelected: isSelected,
                              isDesktop: isDesktop,
                              strings: strings,
                              onTap: () => widget.onSelectDayInMonth(day.date),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // Selected Day Summary Bar
                  _SelectedDaySummaryCard(
                    day: focusedDay,
                    today: widget.today,
                    isDesktop: isDesktop,
                    strings: strings,
                    onOpenDaily: () =>
                        widget.onOpenInDailyView(focusedDay.date),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _MonthNavButton extends StatelessWidget {
  const _MonthNavButton({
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
    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.card,
        shape: CircleBorder(side: BorderSide(color: colors.border)),
        child: InkWell(
          key: buttonKey,
          onTap: onPressed,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 38,
            height: 38,
            child: Icon(icon, size: 22, color: colors.textSecondary),
          ),
        ),
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.isDesktop,
    required this.strings,
    required this.onTap,
  });

  final LunarDay day;
  final bool isToday;
  final bool isSelected;
  final bool isDesktop;
  final AppStrings strings;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isFullMoon = day.milestone == LunarPhaseType.fullMoon;
    final hasMilestone = day.milestone != null;
    final localizedPhase = strings.phaseName(day.phaseType);

    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${day.date.day}, $localizedPhase, ${strings.illuminationShort(day.illuminationPercent)}',
      child: Material(
        color: isSelected
            ? (isDark ? colors.indigoSurface : colors.indigoSurface)
            : (isToday
                  ? colors.accentSoft
                  : (isDark
                        ? colors.card.withValues(alpha: 0.72)
                        : colors.card)),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          key: Key('calendar_day_${day.date.day}'),
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 8 : 3,
              vertical: isDesktop ? 7 : 5,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isToday || isSelected
                    ? colors.accent
                    : (isFullMoon
                          ? colors.tertiaryOrchid.withValues(alpha: 0.45)
                          : colors.border.withValues(alpha: 0.72)),
                width: isToday || isSelected ? 1.5 : 1.0,
              ),
              boxShadow: isToday || isSelected
                  ? [
                      BoxShadow(
                        color: colors.accent.withValues(
                          alpha: isDark ? 0.24 : 0.14,
                        ),
                        blurRadius: 12,
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Day number + Today neon pill badge
                Row(
                  mainAxisAlignment: isDesktop
                      ? MainAxisAlignment.spaceBetween
                      : MainAxisAlignment.center,
                  children: [
                    Text(
                      '${day.date.day}',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontSize: isDesktop ? 12.5 : 11,
                        letterSpacing: 0,
                        fontWeight: isToday || isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isToday
                            ? (isDark ? colors.textPrimary : colors.accent)
                            : colors.textSecondary,
                      ),
                    ),
                    if (isDesktop && isToday)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colors.accent,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          strings.navToday.toUpperCase(),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: colors.accentForeground,
                                fontSize: 9,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      )
                    else if (isDesktop && hasMilestone)
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isFullMoon
                              ? colors.tertiaryOrchid
                              : colors.accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),

                // Stylized neon lunar phase disc (fluidly sized to avoid overflow)
                Expanded(
                  child: Center(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final moonDia = math
                            .min(box.maxWidth * 0.78, box.maxHeight * 0.88)
                            .clamp(12.0, isDesktop ? 36.0 : 24.0);
                        return MoonPhaseIllustration(
                          phaseFraction: day.phaseFraction,
                          size: moonDia,
                          neonStyle: true,
                          showGlow: isToday || isFullMoon,
                          isHighlighted: isToday || isFullMoon,
                          semanticsLabel: localizedPhase,
                        );
                      },
                    ),
                  ),
                ),

                // Illumination %
                Text(
                  !isDesktop && isToday
                      ? strings.navToday.toUpperCase()
                      : '${day.illuminationPercent}%',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontSize: isDesktop ? 10.5 : 9.5,
                    letterSpacing: 0.2,
                    color: isToday
                        ? (isDark ? colors.secondaryCyan : colors.accent)
                        : (isFullMoon
                              ? colors.tertiaryOrchid
                              : colors.textMuted),
                    fontWeight: isToday || isFullMoon
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectedDaySummaryCard extends StatelessWidget {
  const _SelectedDaySummaryCard({
    required this.day,
    required this.today,
    required this.isDesktop,
    required this.strings,
    required this.onOpenDaily,
  });

  final LunarDay day;
  final DateTime today;
  final bool isDesktop;
  final AppStrings strings;
  final VoidCallback onOpenDaily;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitle = SpanishDateFormatter.heroSubtitle(
      day.date,
      today,
      languageCode: strings.languageCode,
    );
    final phaseTitle = strings.phaseName(day.phaseType);
    final timeSuffix = day.milestoneLocalTime != null
        ? ' • ${day.milestoneLocalTime}'
        : '';

    return Container(
      key: const Key('monthly_selected_day_summary'),
      padding: EdgeInsets.all(isDesktop ? 18 : 14),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark
              ? colors.accent.withValues(alpha: 0.28)
              : colors.border,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.accent.withValues(alpha: isDark ? 0.10 : 0.06),
            blurRadius: 20,
          ),
        ],
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              MoonPhaseIllustration(
                phaseFraction: day.phaseFraction,
                size: 44,
                neonStyle: true,
                showGlow: true,
                isHighlighted: true,
              ),
              const SizedBox(width: 14),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: isDesktop ? 560 : 215,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.selectedDayLabel.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: isDark ? colors.secondaryCyan : colors.accent,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '$subtitle$timeSuffix • $phaseTitle • ${strings.illuminationShort(day.illuminationPercent)}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: colors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Material(
            color: colors.accent,
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              key: const Key('open_in_daily_view_button'),
              onTap: onOpenDaily,
              borderRadius: BorderRadius.circular(999),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 11,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.viewInDailyCta.toUpperCase(),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.accentForeground,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 16,
                      color: colors.accentForeground,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
