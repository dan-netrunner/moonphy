import 'dart:math' as math;

import 'lunar_day.dart';
import 'lunar_phase_type.dart';

/// Pure-Dart astronomical lunar phase calculator based on Jean Meeus
/// (*Astronomical Algorithms*) solar and lunar ecliptic longitudes.
class LunarCalculator {
  const LunarCalculator._();

  static const double synodicMonthDays = 29.530588853;
  static const double _deg2Rad = math.pi / 180.0;

  /// Returns a normalized local calendar [DateTime] stripped of time fields.
  static DateTime normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Computes the complete [LunarDay] for a local calendar date.
  static LunarDay forDate(DateTime date) {
    final normalized = normalizeDate(date);
    final startUtc = DateTime(
      normalized.year,
      normalized.month,
      normalized.day,
      0,
      0,
      0,
    ).toUtc();
    final noonUtc = DateTime(
      normalized.year,
      normalized.month,
      normalized.day,
      12,
      0,
      0,
    ).toUtc();
    final endUtc = DateTime(
      normalized.year,
      normalized.month,
      normalized.day,
      23,
      59,
      59,
    ).toUtc();

    final startPhase = _phaseFractionUtc(startUtc);
    final noonPhase = _phaseFractionUtc(noonUtc);
    final endPhase = _phaseFractionUtc(endUtc);

    final milestone = _detectMilestone(startPhase, endPhase);
    final phaseType = milestone ?? _intermediatePhase(noonPhase);

    final elongationRad = noonPhase * 2.0 * math.pi;
    final illumination = ((1.0 - math.cos(elongationRad)) / 2.0).clamp(0.0, 1.0);
    final ageDays = noonPhase * synodicMonthDays;

    return LunarDay(
      date: normalized,
      phaseFraction: noonPhase,
      illumination: illumination,
      ageDays: ageDays,
      phaseType: phaseType,
      milestone: milestone,
    );
  }

  /// Generates all calendar days (28, 29, 30, or 31) for the given [year] and [month].
  static List<LunarDay> buildMonth(int year, int month) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    return List<LunarDay>.generate(
      daysInMonth,
      (index) => forDate(DateTime(year, month, index + 1)),
      growable: false,
    );
  }

  /// Returns the 5-day window `[d-2, d-1, d, d+1, d+2]` centered on [centerDate].
  static List<LunarDay> buildFiveDayWindow(DateTime centerDate) {
    final normalized = normalizeDate(centerDate);
    return List<LunarDay>.generate(
      5,
      (index) => forDate(
        DateTime(normalized.year, normalized.month, normalized.day + (index - 2)),
      ),
      growable: false,
    );
  }

  /// Extracts principal lunar milestones occurring within [days].
  static List<LunarDay> extractMilestones(List<LunarDay> days) =>
      days.where((day) => day.milestone != null).toList(growable: false);

  /// Computes normalized Sun–Moon elongation phase fraction in [0.0, 1.0) at [utc].
  static double _phaseFractionUtc(DateTime utc) {
    final jd = _julianDay(utc);
    final t = (jd - 2451545.0) / 36525.0;
    final t2 = t * t;
    final t3 = t2 * t;

    // Mean solar longitude L0 and mean solar anomaly M (degrees)
    final l0 = _normalizeDegrees(280.46646 + 36000.76983 * t + 0.0003032 * t2);
    final mSun = _normalizeDegrees(357.52911 + 35999.05029 * t - 0.0001537 * t2);

    // Sun's equation of center & true ecliptic longitude
    final sunEqCenter =
        (1.914602 - 0.004817 * t - 0.000014 * t2) * _sinDeg(mSun) +
        (0.019993 - 0.000101 * t) * _sinDeg(2 * mSun) +
        0.000289 * _sinDeg(3 * mSun);
    final lambdaSun = _normalizeDegrees(l0 + sunEqCenter);

    // Moon's mean longitude L', mean elongation D, mean anomaly M', arg of latitude F
    final lPrime = _normalizeDegrees(
      218.3164477 +
          481267.88123421 * t -
          0.0015786 * t2 +
          t3 / 538841.0,
    );
    final d = _normalizeDegrees(
      297.8501921 +
          445267.1114034 * t -
          0.0018819 * t2 +
          t3 / 545868.0,
    );
    final mMoon = _normalizeDegrees(
      134.9633964 +
          477198.8675055 * t +
          0.0087414 * t2 +
          t3 / 69699.0,
    );
    final f = _normalizeDegrees(
      93.2720950 +
          483202.0175233 * t -
          0.0036539 * t2 -
          t3 / 3526000.0,
    );

    // Major periodic longitude perturbations of the Moon (Meeus Ch. 47)
    final moonPerturbation =
        6.288774 * _sinDeg(mMoon) +
        1.274027 * _sinDeg(2 * d - mMoon) +
        0.658314 * _sinDeg(2 * d) +
        0.213618 * _sinDeg(2 * mMoon) -
        0.185116 * _sinDeg(mSun) -
        0.114332 * _sinDeg(2 * f) +
        0.058793 * _sinDeg(2 * d - 2 * mMoon) +
        0.057066 * _sinDeg(2 * d - mSun - mMoon) +
        0.053322 * _sinDeg(2 * d + mMoon) +
        0.045758 * _sinDeg(2 * d - mSun) -
        0.040923 * _sinDeg(mSun - mMoon) -
        0.034720 * _sinDeg(d) -
        0.030383 * _sinDeg(mSun + mMoon);

    final lambdaMoon = _normalizeDegrees(lPrime + moonPerturbation);
    final elongationDeg = _normalizeDegrees(lambdaMoon - lambdaSun);
    return (elongationDeg / 360.0) % 1.0;
  }

  static LunarPhaseType? _detectMilestone(double startPhase, double endPhase) {
    // Handle wrap-around across 1.0 -> 0.0 (New Moon).
    final wrappedEnd = endPhase < startPhase ? endPhase + 1.0 : endPhase;

    if (startPhase <= 1.0 && wrappedEnd >= 1.0) {
      return LunarPhaseType.newMoon;
    }
    if (startPhase <= 0.25 && wrappedEnd >= 0.25) {
      return LunarPhaseType.firstQuarter;
    }
    if (startPhase <= 0.50 && wrappedEnd >= 0.50) {
      return LunarPhaseType.fullMoon;
    }
    if (startPhase <= 0.75 && wrappedEnd >= 0.75) {
      return LunarPhaseType.lastQuarter;
    }
    return null;
  }

  static LunarPhaseType _intermediatePhase(double phaseFraction) {
    if (phaseFraction < 0.25) return LunarPhaseType.waxingCrescent;
    if (phaseFraction < 0.50) return LunarPhaseType.waxingGibbous;
    if (phaseFraction < 0.75) return LunarPhaseType.waningGibbous;
    return LunarPhaseType.waningCrescent;
  }

  static double _julianDay(DateTime utc) {
    return utc.millisecondsSinceEpoch / 86400000.0 + 2440587.5;
  }

  static double _normalizeDegrees(double deg) {
    final mod = deg % 360.0;
    return mod < 0 ? mod + 360.0 : mod;
  }

  static double _sinDeg(double deg) => math.sin(deg * _deg2Rad);
}
