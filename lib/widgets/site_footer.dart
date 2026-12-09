import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/app_tokens.dart';
import '../utils/external_link.dart';

/// Centered Moonphy brand card & terminal status bar rendered on `/about`
/// (styled after `https://netdan.dev/` without Explore / Data & APIs menus):
/// - Centered Moonphy emblem, tagline, SEO summary, and uppercase social chips.
/// - Centered signature: `© 2026 Moonphy · Made in outer space.` + `@moonphy.netdan.dev`.
/// - Terminal `cyber-status-bar` with diagonal stripes and `> SYS // MOONPHY.NETDAN.DEV _`.
class SiteFooter extends StatelessWidget {
  const SiteFooter({
    super.key,
    required this.onNavigateDaily,
    required this.onNavigateMonthly,
    required this.onOpenTarot,
  });

  final VoidCallback onNavigateDaily;
  final VoidCallback onNavigateMonthly;
  final VoidCallback onOpenTarot;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final strings = AppStrings.of(context);
    final isEs = strings.languageCode == 'es';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      key: const Key('site_footer'),
      margin: const EdgeInsets.only(top: 32),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isDark
            ? colors.surface.withValues(alpha: 0.92)
            : colors.surface,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Centered Moonphy Emblem
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.accent.withValues(
                        alpha: isDark ? 0.55 : 0.38,
                      ),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: colors.accent.withValues(
                          alpha: isDark ? 0.28 : 0.16,
                        ),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'assets/images/moonphy_logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (context, _, _) => Container(
                        color: const Color(0xFF140148),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.dark_mode_rounded,
                          size: 26,
                          color: colors.accent,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'MOONPHY',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.0,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isEs
                      ? 'Viviendo entre ciclos lunares'
                      : 'Living between lunar cycles',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                    letterSpacing: 0.4,
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Text(
                    isEs
                        ? 'Explora el calendario lunar diario y mensual y descubre tu mensaje del día con una tirada de Tarot de 1 carta.'
                        : 'Explore the daily and monthly lunar calendar and uncover your daily insight with a 1-card Tarot draw.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                      height: 1.6,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Centered social chips
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _SocialChip(
                      label: 'NETDAN.DEV ↗',
                      onTap: () => openExternalUrl('https://netdan.dev/'),
                    ),
                    _SocialChip(
                      label: 'GITHUB ↗',
                      onTap: () =>
                          openExternalUrl('https://github.com/dan-netrunner'),
                    ),
                    _SocialChip(
                      label: 'LINKEDIN ↗',
                      onTap: () => openExternalUrl(
                        'https://www.linkedin.com/in/danmarqz/',
                      ),
                    ),
                    _SocialChip(
                      label: 'KO-FI ↗',
                      onTap: () => openExternalUrl('https://ko-fi.com/netdan'),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                Divider(height: 1, color: colors.border),
                const SizedBox(height: 16),

                // Centered signature row
                Text(
                  '© 2026 Moonphy · Made in outer space.',
                  key: const Key('footer_signature_copy'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '@moonphy.netdan.dev',
                  key: const Key('footer_domain_tag'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontFamily: 'monospace',
                    color: colors.secondaryCyan,
                    fontSize: 11.5,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          // Terminal Cyber Status Bar mirroring netdan.dev
          _CyberStatusBar(colors: colors),
        ],
      ),
    );
  }
}

class _SocialChip extends StatelessWidget {
  const _SocialChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;

    return Material(
      color: colors.canvas,
      borderRadius: BorderRadius.circular(4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: colors.border),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontFamily: 'monospace',
              fontSize: 10.5,
              letterSpacing: 0.8,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _CyberStatusBar extends StatelessWidget {
  const _CyberStatusBar({required this.colors});

  final LunarThemeColors colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: colors.canvas,
        border: Border(top: BorderSide(color: colors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showStripes = constraints.maxWidth >= 500;
          final label = Text(
            '> SYS // MOONPHY.NETDAN.DEV _',
            key: const Key('footer_sys_bar'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontFamily: 'monospace',
              color: colors.accent,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.6,
            ),
          );

          if (!showStripes) {
            return Center(child: label);
          }

          return Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 10,
                  child: CustomPaint(
                    painter: _DiagonalStripePainter(
                      color: colors.accent.withValues(alpha: 0.42),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              label,
              const SizedBox(width: 14),
              Expanded(
                child: SizedBox(
                  height: 10,
                  child: CustomPaint(
                    painter: _DiagonalStripePainter(
                      color: colors.secondaryCyan.withValues(alpha: 0.42),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DiagonalStripePainter extends CustomPainter {
  const _DiagonalStripePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final paint = Paint()
      ..color = color
      ..strokeWidth = 6.0;
    const step = 16.0;
    final dx = size.height / math.tan(55 * math.pi / 180);
    for (double x = -size.height; x < size.width + size.height; x += step) {
      canvas.drawLine(
        Offset(x, size.height),
        Offset(x + dx, 0),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _DiagonalStripePainter oldDelegate) =>
      oldDelegate.color != color;
}
