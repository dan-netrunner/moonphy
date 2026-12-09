import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/app_tokens.dart';
import '../theme/theme_controller.dart';

/// Responsive 3-mode Theme Chooser (Sistema | Claro | Oscuro / System | Light | Dark).
/// Defaults to `ThemeMode.system` (device theme) and matches the Stitch
/// Moonphy Neon & Light Mode segmented pill + modal bottom sheet on mobile.
class ThemeChooser extends StatelessWidget {
  const ThemeChooser({
    super.key,
    required this.controller,
    required this.compact,
  });

  final ThemeController controller;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        if (compact) {
          return _CompactThemeButton(
            currentMode: controller.themeMode,
            onPressed: () => _showThemeBottomSheet(context),
          );
        }
        return _DesktopSegmentedThemeChooser(
          currentMode: controller.themeMode,
          onSelected: controller.setThemeMode,
        );
      },
    );
  }

  Future<void> _showThemeBottomSheet(BuildContext context) {
    final colors = context.lunarColors;
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        side: BorderSide(color: colors.neonBorder),
      ),
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final current = controller.themeMode;
            final sheetColors = context.lunarColors;
            final strings = AppStrings.of(context);
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: sheetColors.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      strings.appearanceTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.appearanceSubtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    _ThemeOptionTile(
                      mode: ThemeMode.system,
                      selected: current == ThemeMode.system,
                      icon: Icons.brightness_auto_rounded,
                      title: strings.themeSystemDefault,
                      subtitle: strings.themeSystemDesc,
                      onTap: () {
                        controller.setThemeMode(ThemeMode.system);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                    const SizedBox(height: 8),
                    _ThemeOptionTile(
                      mode: ThemeMode.light,
                      selected: current == ThemeMode.light,
                      icon: Icons.light_mode_rounded,
                      title: strings.themeLightTitle,
                      subtitle: strings.themeLightDesc,
                      onTap: () {
                        controller.setThemeMode(ThemeMode.light);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                    const SizedBox(height: 8),
                    _ThemeOptionTile(
                      mode: ThemeMode.dark,
                      selected: current == ThemeMode.dark,
                      icon: Icons.dark_mode_rounded,
                      title: strings.themeDarkTitle,
                      subtitle: strings.themeDarkDesc,
                      onTap: () {
                        controller.setThemeMode(ThemeMode.dark);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _CompactThemeButton extends StatelessWidget {
  const _CompactThemeButton({
    required this.currentMode,
    required this.onPressed,
  });

  final ThemeMode currentMode;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final strings = AppStrings.of(context);
    final (icon, label) = switch (currentMode) {
      ThemeMode.system => (Icons.brightness_auto_rounded, strings.themeSystem),
      ThemeMode.light => (Icons.light_mode_rounded, strings.themeLight),
      ThemeMode.dark => (Icons.dark_mode_rounded, strings.themeDark),
    };

    return Tooltip(
      message: strings.changeThemeTooltip(label),
      child: Material(
        color: colors.indigoSurface,
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          key: const Key('theme_chooser_compact_button'),
          onTap: onPressed,
          borderRadius: BorderRadius.circular(999),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colors.neonBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: colors.accent),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: colors.textPrimary,
                    letterSpacing: 0.4,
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

class _DesktopSegmentedThemeChooser extends StatelessWidget {
  const _DesktopSegmentedThemeChooser({
    required this.currentMode,
    required this.onSelected,
  });

  final ThemeMode currentMode;
  final ValueChanged<ThemeMode> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final strings = AppStrings.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      key: const Key('theme_chooser_segmented'),
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        color: isDark ? colors.indigoSurface : colors.surface,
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
          _SegmentButton(
            buttonKey: const Key('theme_option_system'),
            selected: currentMode == ThemeMode.system,
            label: strings.themeSystem,
            onTap: () => onSelected(ThemeMode.system),
          ),
          _SegmentButton(
            buttonKey: const Key('theme_option_light'),
            selected: currentMode == ThemeMode.light,
            label: strings.themeLight,
            onTap: () => onSelected(ThemeMode.light),
          ),
          _SegmentButton(
            buttonKey: const Key('theme_option_dark'),
            selected: currentMode == ThemeMode.dark,
            label: strings.themeDark,
            onTap: () => onSelected(ThemeMode.dark),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.buttonKey,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final Key buttonKey;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: buttonKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? (isDark
                      ? colors.accent.withValues(alpha: 0.22)
                      : colors.accent)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: selected && isDark
                ? Border.all(color: colors.accent.withValues(alpha: 0.45))
                : null,
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: 12,
              letterSpacing: 0.3,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: selected
                  ? (isDark ? colors.textPrimary : Colors.white)
                  : colors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.mode,
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final ThemeMode mode;
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    return Material(
      color: selected ? colors.accentSoft : colors.indigoSurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        key: Key('theme_sheet_option_${mode.name}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? colors.accent : colors.border,
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: selected ? colors.accent : colors.card,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: selected
                      ? colors.accentForeground
                      : colors.textSecondary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(
                        context,
                      ).textTheme.titleMedium?.copyWith(fontSize: 14.5),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle_rounded,
                  color: colors.accent,
                  size: 22,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
