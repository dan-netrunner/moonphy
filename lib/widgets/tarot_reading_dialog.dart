import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/tarot_card.dart';
import '../data/tarot_service.dart';
import '../l10n/app_strings.dart';
import '../theme/app_tokens.dart';

/// Moonphy Neon & Light Mode Tarot Future Reading modal dialog powered by
/// `https://tarotapi.dev/` with localized card names, meanings, descriptions,
/// and Rider-Waite-Smith artwork.
class TarotReadingDialog extends StatefulWidget {
  const TarotReadingDialog({
    super.key,
    required this.tarotService,
    required this.languageCode,
  });

  final TarotService tarotService;
  final String languageCode;

  static Future<void> show(
    BuildContext context, {
    required TarotService tarotService,
  }) {
    final languageCode = AppStrings.of(context).languageCode;
    return showDialog<void>(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.72),
      builder: (dialogContext) => TarotReadingDialog(
        tarotService: tarotService,
        languageCode: languageCode,
      ),
    );
  }

  @override
  State<TarotReadingDialog> createState() => _TarotReadingDialogState();
}

class _TarotReadingDialogState extends State<TarotReadingDialog> {
  TarotCard? _card;
  bool _isLoading = true;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _drawCard();
  }

  Future<void> _drawCard() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final card = await widget.tarotService.drawRandomCard(
        languageCode: widget.languageCode,
      );
      if (!mounted) return;
      setState(() {
        _card = card;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final strings = AppStrings.forLanguageCode(widget.languageCode);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenSize = MediaQuery.sizeOf(context);
    final isWide = screenSize.width >= 760;

    return Dialog(
      key: const Key('tarot_reading_dialog'),
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isWide ? 32 : 16,
        vertical: 20,
      ),
      child: SelectionArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isWide ? 820 : 480,
            maxHeight: screenSize.height * 0.88,
          ),
        child: Container(
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: colors.accent.withValues(alpha: isDark ? 0.42 : 0.30),
              width: 1.4,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.accent.withValues(alpha: isDark ? 0.28 : 0.16),
                blurRadius: 42,
                spreadRadius: 2,
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.65 : 0.18),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Oracle Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 18, 14, 14),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.accent,
                      ),
                      child: Icon(
                        Icons.auto_awesome_rounded,
                        size: 18,
                        color: colors.accentForeground,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            strings.tarotDialogSubtitle,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: colors.accent,
                                  letterSpacing: 1.8,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          Text(
                            strings.seeMyFutureCta,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontSize: 20),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      key: const Key('tarot_close_button'),
                      tooltip: strings.closeLabel,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: Icon(
                        Icons.close_rounded,
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Divider(height: 1, color: colors.border.withValues(alpha: 0.7)),

              // Body Content
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isWide ? 26 : 18),
                  child: _buildBody(context, strings, colors, isDark, isWide),
                ),
              ),

              // Bottom Action Footer
              Divider(height: 1, color: colors.border.withValues(alpha: 0.7)),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 15,
                          color: colors.secondaryCyan,
                        ),
                        const SizedBox(width: 7),
                        Flexible(
                          child: Text(
                            strings.tarotDailyResetNote,
                            key: const Key('tarot_daily_reset_note'),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: colors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ],
                    ),
                    _NeonActionButton(
                      buttonKey: const Key('tarot_footer_close_button'),
                      icon: Icons.check_rounded,
                      label: strings.closeLabel.toUpperCase(),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppStrings strings,
    LunarThemeColors colors,
    bool isDark,
    bool isWide,
  ) {
    if (_isLoading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: CircularProgressIndicator(
                  strokeWidth: 2.8,
                  color: colors.accent,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                strings.tarotLoadingMessage,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null || _card == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 36),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_off_rounded,
                size: 40,
                color: colors.tertiaryOrchid,
              ),
              const SizedBox(height: 14),
              Text(
                strings.tarotErrorMessage,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                key: const Key('tarot_retry_button'),
                onPressed: _drawCard,
                icon: Icon(Icons.refresh_rounded, color: colors.accent),
                label: Text(
                  strings.tarotRetry,
                  style: TextStyle(color: colors.accent),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: colors.accent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final card = _card!;
    final artwork = _TarotCardArtwork(
      card: card,
      colors: colors,
      isDark: isDark,
      width: isWide ? 226 : 196,
    );
    final details = _TarotCardDetails(
      card: card,
      strings: strings,
      colors: colors,
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          artwork,
          const SizedBox(width: 28),
          Expanded(child: details),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        artwork,
        const SizedBox(height: 22),
        details,
      ],
    );
  }
}

class _TarotCardArtwork extends StatelessWidget {
  const _TarotCardArtwork({
    required this.card,
    required this.colors,
    required this.isDark,
    required this.width,
  });

  final TarotCard card;
  final LunarThemeColors colors;
  final bool isDark;
  final double width;

  @override
  Widget build(BuildContext context) {
    final height = width * 1.72;

    return Container(
      width: width,
      height: height,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.accent.withValues(alpha: isDark ? 0.55 : 0.45),
            colors.secondaryCyan.withValues(alpha: isDark ? 0.35 : 0.25),
            colors.tertiaryOrchid.withValues(alpha: isDark ? 0.55 : 0.35),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: colors.accent.withValues(alpha: isDark ? 0.32 : 0.20),
            blurRadius: 26,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Container(
          color: colors.indigoSurface,
          child: Transform.rotate(
            angle: card.isReversed ? math.pi : 0.0,
            child: Image.network(
              card.imageUrl,
              key: const Key('tarot_card_image'),
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: colors.accent,
                  ),
                );
              },
              errorBuilder: (context, _, _) {
                return Container(
                  padding: const EdgeInsets.all(16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        colors.accent.withValues(alpha: 0.22),
                        colors.indigoSurface,
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 36,
                        color: colors.accent,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        card.name,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(color: colors.textPrimary),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TarotCardDetails extends StatelessWidget {
  const _TarotCardDetails({
    required this.card,
    required this.strings,
    required this.colors,
  });

  final TarotCard card;
  final AppStrings strings;
  final LunarThemeColors colors;

  @override
  Widget build(BuildContext context) {
    final arcanaLabel = card.isMajorArcana
        ? strings.tarotMajorArcana
        : strings.tarotMinorArcana;
    final orientationLabel = card.isReversed
        ? strings.tarotReversedBadge
        : strings.tarotUprightBadge;
    final orientationColor = card.isReversed
        ? colors.tertiaryOrchid
        : colors.secondaryCyan;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _OracleBadge(label: arcanaLabel, accent: colors.accent),
            _OracleBadge(label: orientationLabel, accent: orientationColor),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          card.name,
          key: const Key('tarot_card_name'),
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            fontSize: 30,
          ),
        ),
        const SizedBox(height: 18),

        // Primary Reading Meaning Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: colors.indigoSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: colors.accent.withValues(alpha: 0.35),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.tarotMeaningHeading.toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: colors.accent,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                card.activeMeaning,
                key: const Key('tarot_card_meaning'),
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: colors.textPrimary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        if (card.alternateMeaning.isNotEmpty) ...[
          const SizedBox(height: 14),
          Text(
            strings.tarotAlternateMeaningHeading.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.secondaryCyan,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            card.alternateMeaning,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],

        if (card.description.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            strings.tarotDescriptionHeading.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: colors.textMuted,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            card.description,
            key: const Key('tarot_card_description'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              height: 1.58,
            ),
          ),
        ],
      ],
    );
  }
}

class _OracleBadge extends StatelessWidget {
  const _OracleBadge({required this.label, required this.accent});

  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: accent.withValues(alpha: 0.42)),
      ),
      child: Text(
        label.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: accent,
          fontSize: 10,
          letterSpacing: 1.2,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _NeonActionButton extends StatelessWidget {
  const _NeonActionButton({
    required this.buttonKey,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final Key buttonKey;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;

    return Material(
      color: colors.accent,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        key: buttonKey,
        onTap: onPressed,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: colors.accentForeground),
              const SizedBox(width: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: colors.accentForeground,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
