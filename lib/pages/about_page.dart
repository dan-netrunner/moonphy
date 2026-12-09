import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../theme/app_tokens.dart';
import '../widgets/site_footer.dart';

/// Dedicated `/about` route centered cleanly on both desktop and mobile:
/// SEO-friendly overview of Moonphy's lunar calendar and 1-card Tarot reading,
/// social links, `© 2026 Moonphy · Made in outer space.` signature, and
/// `> SYS // MOONPHY.NETDAN.DEV _` terminal bar.
class AboutPage extends StatelessWidget {
  const AboutPage({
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
    final isDesktop =
        MediaQuery.sizeOf(context).width >= AppTheme.desktopBreakpoint;

    return SingleChildScrollView(
      key: const Key('about_page_scroll'),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 32 : 16,
        vertical: isDesktop ? 36 : 22,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                isEs ? 'ACERCA DE MOONPHY' : 'ABOUT MOONPHY',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.accent,
                  fontSize: 11.5,
                  letterSpacing: 2.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isEs
                    ? 'Calendario Lunar y Lectura de Tarot de 1 Carta'
                    : 'Lunar Calendar & One-Card Tarot Reading',
                key: const Key('about_page_title'),
                textAlign: TextAlign.center,
                style: isDesktop
                    ? Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontSize: 38,
                      )
                    : Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 14),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Text(
                  isEs
                      ? 'Moonphy te acompaña cada día con un calendario lunar preciso para consultar la fase lunar de hoy, el porcentaje de iluminación y el ciclo completo del mes, junto con una lectura rápida de Tarot de una sola carta para guiar tu jornada.'
                      : 'Moonphy is your daily lunar calendar to check today’s moon phase, illumination percentage, and full monthly lunar cycle, paired with a quick one-card Tarot reading for daily guidance and reflection.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                    height: 1.65,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  Material(
                    color: colors.accent,
                    borderRadius: BorderRadius.circular(999),
                    child: InkWell(
                      key: const Key('about_back_to_moon_button'),
                      onTap: onNavigateDaily,
                      borderRadius: BorderRadius.circular(999),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 11,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.arrow_back_rounded,
                              size: 16,
                              color: colors.accentForeground,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              isEs ? 'VOLVER A LA LUNA' : 'BACK TO THE MOON',
                              style: Theme.of(context).textTheme.labelMedium
                                  ?.copyWith(
                                    color: colors.accentForeground,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.3,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onOpenTarot,
                    icon: Icon(
                      Icons.auto_awesome_rounded,
                      size: 16,
                      color: colors.accent,
                    ),
                    label: Text(
                      strings.seeMyFutureCta.toUpperCase(),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.accent,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colors.accent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),

              // Centered Moonphy brand card, social chips & terminal status bar
              SiteFooter(
                onNavigateDaily: onNavigateDaily,
                onNavigateMonthly: onNavigateMonthly,
                onOpenTarot: onOpenTarot,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
