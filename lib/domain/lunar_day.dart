import 'lunar_phase_type.dart';

/// Indicates whether a [LunarDay] was populated from the official USNO API
/// or computed locally via Jean Meeus astronomical equations.
enum LunarDataSource {
  usnoApi,
  localMeeus,
}

/// Immutable astronomical snapshot of the Moon for a specific calendar day.
class LunarDay {
  const LunarDay({
    required this.date,
    required this.phaseFraction,
    required this.illumination,
    required this.ageDays,
    required this.phaseType,
    this.milestone,
    this.milestoneLocalTime,
    this.overrideIlluminationPercent,
    this.source = LunarDataSource.localMeeus,
  });

  /// Normalized local calendar date (year, month, day at 00:00).
  final DateTime date;

  /// Cycle progression in [0.0, 1.0): 0 = New Moon, 0.25 = First Quarter,
  /// 0.50 = Full Moon, 0.75 = Last Quarter.
  final double phaseFraction;

  /// Illuminated surface fraction in [0.0, 1.0].
  final double illumination;

  /// Lunar age in days within the synodic month (~0.0 to 29.53).
  final double ageDays;

  /// Display phase for the calendar day (milestone if one occurs today,
  /// otherwise the intermediate phase at local noon).
  final LunarPhaseType phaseType;

  /// Non-null when one of the 4 principal phases occurs during this local day.
  final LunarPhaseType? milestone;

  /// Local time (HH:mm in user's timezone) of the principal phase when provided by USNO.
  final String? milestoneLocalTime;

  /// Direct integer illumination percentage from USNO `/api/rstt/oneday` when available.
  final int? overrideIlluminationPercent;

  /// Origin of this astronomical snapshot.
  final LunarDataSource source;

  bool get isWaxing => phaseFraction < 0.5;

  int get illuminationPercent =>
      (overrideIlluminationPercent ?? (illumination * 100).round()).clamp(
        0,
        100,
      );

  String get cycleLabel => isWaxing ? 'Creciente' : 'Menguante';

  bool isSameDate(DateTime other) =>
      date.year == other.year &&
      date.month == other.month &&
      date.day == other.day;

  LunarDay copyWith({
    DateTime? date,
    double? phaseFraction,
    double? illumination,
    double? ageDays,
    LunarPhaseType? phaseType,
    LunarPhaseType? milestone,
    String? milestoneLocalTime,
    int? overrideIlluminationPercent,
    LunarDataSource? source,
  }) {
    return LunarDay(
      date: date ?? this.date,
      phaseFraction: phaseFraction ?? this.phaseFraction,
      illumination: illumination ?? this.illumination,
      ageDays: ageDays ?? this.ageDays,
      phaseType: phaseType ?? this.phaseType,
      milestone: milestone ?? this.milestone,
      milestoneLocalTime: milestoneLocalTime ?? this.milestoneLocalTime,
      overrideIlluminationPercent:
          overrideIlluminationPercent ?? this.overrideIlluminationPercent,
      source: source ?? this.source,
    );
  }
}
