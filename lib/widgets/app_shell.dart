import 'dart:ui';

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../l10n/locale_controller.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_controller.dart';
import 'theme_chooser.dart';

/// Top-level application destinations.
enum AppDestination { daily, monthly, about }

/// Responsive Moonphy Neon & Light Mode shell adapting between Mobile
/// (frosted top bar + neon pill bottom nav) and Desktop WebApp matching the
/// Stitch `Fase Lunar` layouts in project `14664825776994771277`.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.destination,
    required this.onSelectDestination,
    required this.themeController,
    required this.showReturnToToday,
    required this.onReturnToToday,
    required this.child,
    this.localeController,
  });

  final AppDestination destination;
  final ValueChanged<AppDestination> onSelectDestination;
  final ThemeController themeController;
  final LocaleController? localeController;
  final bool showReturnToToday;
  final VoidCallback onReturnToToday;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= AppTheme.desktopBreakpoint;
    final colors = context.lunarColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: colors.canvas,
      body: SelectionArea(
        child: Stack(
          children: [
            // Subtle ambient radial nebula wash (Moonphy Neon / Light Mode)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0.0, -0.75),
                      radius: 1.15,
                      colors: [
                        colors.accent.withValues(alpha: isDark ? 0.14 : 0.08),
                        colors.canvas.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (isDark)
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.85, 0.90),
                        radius: 0.85,
                        colors: [
                          colors.secondaryCyan.withValues(alpha: 0.06),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),

            Column(
              children: [
                _FrostedTopBar(
                  isDesktop: isDesktop,
                  destination: destination,
                  onSelectDestination: onSelectDestination,
                  themeController: themeController,
                  localeController: localeController,
                  showReturnToToday: showReturnToToday,
                  onReturnToToday: onReturnToToday,
                ),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AppTheme.maxContentWidth,
                      ),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: isDesktop
          ? null
          : _FrostedBottomNav(
              destination: destination,
              onSelectDestination: onSelectDestination,
            ),
    );
  }
}

class _FrostedTopBar extends StatelessWidget {
  const _FrostedTopBar({
    required this.isDesktop,
    required this.destination,
    required this.onSelectDestination,
    required this.themeController,
    required this.showReturnToToday,
    required this.onReturnToToday,
    this.localeController,
  });

  final bool isDesktop;
  final AppDestination destination;
  final ValueChanged<AppDestination> onSelectDestination;
  final ThemeController themeController;
  final LocaleController? localeController;
  final bool showReturnToToday;
  final VoidCallback onReturnToToday;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: colors.elevatedBar,
            border: Border(
              bottom: BorderSide(
                color: isDark
                    ? colors.accent.withValues(alpha: 0.16)
                    : colors.border,
              ),
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppTheme.maxContentWidth,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop ? 28 : 16,
                    vertical: 12,
                  ),
                  child: isDesktop
                      ? Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: const _BrandLogo(compact: false),
                              ),
                            ),
                            const SizedBox(width: 12),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _DesktopNavLinks(
                                destination: destination,
                                onSelectDestination: onSelectDestination,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      if (showReturnToToday) ...[
                                        _ReturnToTodayPill(
                                          onPressed: onReturnToToday,
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      if (localeController != null) ...[
                                        _DiscreetLocaleSwitch(
                                          controller: localeController!,
                                        ),
                                        const SizedBox(width: 8),
                                      ],
                                      ThemeChooser(
                                        controller: themeController,
                                        compact: false,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            const Expanded(child: _BrandLogo(compact: true)),
                            const SizedBox(width: 8),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (showReturnToToday) ...[
                                    _ReturnToTodayPill(
                                      onPressed: onReturnToToday,
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  if (localeController != null) ...[
                                    _DiscreetLocaleSwitch(
                                      controller: localeController!,
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  ThemeChooser(
                                    controller: themeController,
                                    compact: true,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandLogo extends StatelessWidget {
  const _BrandLogo({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final strings = AppStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 34 : 38,
          height: compact ? 34 : 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: colors.accent.withValues(alpha: isDark ? 0.55 : 0.35),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.accent.withValues(alpha: isDark ? 0.34 : 0.20),
                blurRadius: 14,
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/moonphy_logo.png',
              key: const Key('moonphy_brand_logo'),
              fit: BoxFit.cover,
              errorBuilder: (context, _, _) => Container(
                color: const Color(0xFF140148),
                alignment: Alignment.center,
                child: Icon(
                  Icons.dark_mode_rounded,
                  size: compact ? 16 : 18,
                  color: colors.accent,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: compact ? 8 : 10),
        Flexible(
          child: Text(
            strings.appTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: compact ? 19 : 21,
              fontWeight: FontWeight.w500,
              letterSpacing: -0.2,
              color: colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _DesktopNavLinks extends StatelessWidget {
  const _DesktopNavLinks({
    required this.destination,
    required this.onSelectDestination,
  });

  final AppDestination destination;
  final ValueChanged<AppDestination> onSelectDestination;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final strings = AppStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Stitch monthly screen uses the neon gradient pill container; daily uses
    // refined tracked uppercase links with glowing underline.
    final usePillBar = destination == AppDestination.monthly;

    if (usePillBar) {
      return Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isDark ? colors.indigoSurface : colors.indigoSurface,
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
            _NavPillItem(
              pillKey: const Key('nav_desktop_daily'),
              selected: false,
              label: strings.navToday.toUpperCase(),
              onTap: () => onSelectDestination(AppDestination.daily),
            ),
            _NavPillItem(
              pillKey: const Key('nav_desktop_monthly'),
              selected: true,
              label: strings.navMonthlyCalendar.toUpperCase(),
              onTap: () => onSelectDestination(AppDestination.monthly),
            ),
            _NavPillItem(
              pillKey: const Key('nav_desktop_about'),
              selected: false,
              label: strings.navAbout.toUpperCase(),
              onTap: () => onSelectDestination(AppDestination.about),
            ),
          ],
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _NavUnderlineItem(
          itemKey: const Key('nav_desktop_daily'),
          selected: destination == AppDestination.daily,
          label: strings.navToday.toUpperCase(),
          onTap: () => onSelectDestination(AppDestination.daily),
        ),
        const SizedBox(width: 24),
        _NavUnderlineItem(
          itemKey: const Key('nav_desktop_monthly'),
          selected: destination == AppDestination.monthly,
          label: strings.navMonthlyCalendar.toUpperCase(),
          onTap: () => onSelectDestination(AppDestination.monthly),
        ),
        const SizedBox(width: 24),
        _NavUnderlineItem(
          itemKey: const Key('nav_desktop_about'),
          selected: destination == AppDestination.about,
          label: strings.navAbout.toUpperCase(),
          onTap: () => onSelectDestination(AppDestination.about),
        ),
      ],
    );
  }
}

class _NavUnderlineItem extends StatelessWidget {
  const _NavUnderlineItem({
    required this.itemKey,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final Key itemKey;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;

    return InkWell(
      key: itemKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontSize: 12,
                letterSpacing: 1.8,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? colors.textPrimary : colors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 2,
              width: selected ? 26 : 0,
              decoration: BoxDecoration(
                color: colors.accent,
                borderRadius: BorderRadius.circular(999),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: colors.accent.withValues(alpha: 0.7),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavPillItem extends StatelessWidget {
  const _NavPillItem({
    required this.pillKey,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final Key pillKey;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: pillKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
          decoration: BoxDecoration(
            color: selected ? colors.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: 11.5,
              letterSpacing: 1.4,
              fontWeight: FontWeight.w700,
              color: selected ? colors.accentForeground : colors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _ReturnToTodayPill extends StatelessWidget {
  const _ReturnToTodayPill({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final strings = AppStrings.of(context);
    return Material(
      color: colors.accentSoft,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        key: const Key('return_to_today_button'),
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: colors.accent.withValues(alpha: 0.45)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.today_rounded, size: 15, color: colors.accent),
              const SizedBox(width: 5),
              Text(
                strings.navToday,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.accent,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ultra-discreet ES / EN inline language switcher placed gently next to the
/// theme chooser without competing for visual focus.
class _DiscreetLocaleSwitch extends StatelessWidget {
  const _DiscreetLocaleSwitch({required this.controller});

  final LocaleController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final activeCode = AppStrings.of(context).languageCode;
    final isEs = activeCode == 'es';
    final isEn = activeCode == 'en';

    return Tooltip(
      message: isEs ? 'Switch language (ES / EN)' : 'Cambiar idioma (ES / EN)',
      child: Container(
        key: const Key('locale_switcher'),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: colors.indigoSurface.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: colors.border.withValues(alpha: 0.65),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LocaleMicroOption(
              optionKey: const Key('locale_option_es'),
              label: 'ES',
              selected: isEs,
              onTap: () => controller.setLanguageCode('es'),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                '/',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: colors.textMuted.withValues(alpha: 0.5),
                ),
              ),
            ),
            _LocaleMicroOption(
              optionKey: const Key('locale_option_en'),
              label: 'EN',
              selected: isEn,
              onTap: () => controller.setLanguageCode('en'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocaleMicroOption extends StatelessWidget {
  const _LocaleMicroOption({
    required this.optionKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Key optionKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;

    return InkWell(
      key: optionKey,
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontSize: 10.5,
            letterSpacing: 0.7,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? colors.accent
                : colors.textMuted.withValues(alpha: 0.72),
          ),
        ),
      ),
    );
  }
}

class _FrostedBottomNav extends StatelessWidget {
  const _FrostedBottomNav({
    required this.destination,
    required this.onSelectDestination,
  });

  final AppDestination destination;
  final ValueChanged<AppDestination> onSelectDestination;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final strings = AppStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: colors.elevatedBar,
            border: Border(
              top: BorderSide(
                color: isDark
                    ? colors.accent.withValues(alpha: 0.16)
                    : colors.border,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: _MobileBottomNavItem(
                      itemKey: const Key('nav_mobile_daily'),
                      selected: destination == AppDestination.daily,
                      icon: Icons.home_rounded,
                      outlinedIcon: Icons.home_outlined,
                      label: strings.navHome.toUpperCase(),
                      onTap: () => onSelectDestination(AppDestination.daily),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MobileBottomNavItem(
                      itemKey: const Key('nav_mobile_monthly'),
                      selected: destination == AppDestination.monthly,
                      icon: Icons.calendar_month_rounded,
                      outlinedIcon: Icons.calendar_month_outlined,
                      label: strings.navCalendarShort.toUpperCase(),
                      onTap: () => onSelectDestination(AppDestination.monthly),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _MobileBottomNavItem(
                      itemKey: const Key('nav_mobile_about'),
                      selected: destination == AppDestination.about,
                      icon: Icons.info_rounded,
                      outlinedIcon: Icons.info_outline_rounded,
                      label: strings.navAbout.toUpperCase(),
                      onTap: () => onSelectDestination(AppDestination.about),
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

class _MobileBottomNavItem extends StatelessWidget {
  const _MobileBottomNavItem({
    required this.itemKey,
    required this.selected,
    required this.icon,
    required this.outlinedIcon,
    required this.label,
    required this.onTap,
  });

  final Key itemKey;
  final bool selected;
  final IconData icon;
  final IconData outlinedIcon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final foreground = selected ? colors.accentForeground : colors.textMuted;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: itemKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: selected ? colors.accent : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(selected ? icon : outlinedIcon, size: 20, color: foreground),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: 10.5,
                  letterSpacing: 1.1,
                  color: foreground,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
