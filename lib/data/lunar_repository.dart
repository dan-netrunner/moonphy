import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../domain/lunar_calculator.dart';
import '../domain/lunar_day.dart';
import '../domain/lunar_phase_type.dart';
import 'usno_api_client.dart';

/// Cached astronomical repository powered by the official US Naval Observatory
/// (USNO) Astronomical Applications API with instant local Meeus fallback.
/// All milestone calendar dates and hours are converted to the user's local timezone.
class LunarRepository extends ChangeNotifier {
  LunarRepository({
    UsnoApiClient? apiClient,
    this.enableRemote = true,
    this.localOffsetOverride,
  }) : _apiClient = apiClient ?? UsnoApiClient(),
       _ownsClient = apiClient == null;

  final UsnoApiClient _apiClient;
  final bool _ownsClient;
  final bool enableRemote;

  /// Optional fixed UTC offset used in tests for timezone-independent determinism.
  /// When null (production), uses the host device/browser's local timezone.
  final Duration? localOffsetOverride;

  /// Deduplicated, chronologically sorted USNO principal phase events.
  final Map<int, UsnoPhaseEvent> _phaseEventsByEpoch = <int, UsnoPhaseEvent>{};
  List<UsnoPhaseEvent> _sortedEvents = const <UsnoPhaseEvent>[];

  /// Cached official USNO one-day snapshots keyed by normalized `YYYY-MM-DD`.
  final Map<String, UsnoOneDayData> _oneDayCache = <String, UsnoOneDayData>{};

  final Set<String> _inFlightMonths = <String>{};
  final Set<String> _inFlightDays = <String>{};

  int _activeRequests = 0;
  bool _lastFetchFailed = false;

  bool get isSyncing => _activeRequests > 0;
  bool get hasUsnoData => _sortedEvents.isNotEmpty || _oneDayCache.isNotEmpty;
  bool get lastFetchFailed => _lastFetchFailed;

  /// Ensures USNO phase events covering the full calendar month (plus padding
  /// for the preceding New Moon and adjacent 5-day strip) are loaded.
  Future<void> ensureMonthLoaded(int year, int month) async {
    if (!enableRemote) return;
    final monthKey = '$year-$month';
    if (_inFlightMonths.contains(monthKey)) return;

    final startNeeded = DateTime.utc(year, month, 1).subtract(
      const Duration(days: 32),
    );
    final endNeeded = DateTime.utc(year, month + 1, 0).add(
      const Duration(days: 10),
    );
    if (_isRangeCovered(startNeeded, endNeeded)) return;

    _inFlightMonths.add(monthKey);
    _activeRequests++;
    notifyListeners();

    try {
      final fetchStart = DateTime(year, month, 1).subtract(
        const Duration(days: 45),
      );
      final events = await _apiClient.fetchPhasesFromDate(
        fetchStart,
        numPhases: 16,
      );
      _mergeEvents(events);
      _lastFetchFailed = false;
    } catch (_) {
      _lastFetchFailed = true;
    } finally {
      _inFlightMonths.remove(monthKey);
      _activeRequests = math.max(0, _activeRequests - 1);
      notifyListeners();
    }
  }

  /// Ensures both the USNO phases table AND official `/api/rstt/oneday`
  /// illumination data are loaded for [date].
  Future<void> ensureDayLoaded(DateTime date) async {
    if (!enableRemote) return;
    final normalized = LunarCalculator.normalizeDate(date);
    final dayKey = _dayKey(normalized);

    final futures = <Future<void>>[
      ensureMonthLoaded(normalized.year, normalized.month),
    ];

    if (!_oneDayCache.containsKey(dayKey) && !_inFlightDays.contains(dayKey)) {
      futures.add(_fetchOneDayInternal(normalized, dayKey));
    }

    await Future.wait(futures);
  }

  Future<void> _fetchOneDayInternal(DateTime date, String dayKey) async {
    _inFlightDays.add(dayKey);
    _activeRequests++;
    notifyListeners();

    try {
      final oneDay = await _apiClient.fetchOneDay(date);
      _oneDayCache[dayKey] = oneDay;
      if (oneDay.closestPhase != null) {
        _mergeEvents(<UsnoPhaseEvent>[oneDay.closestPhase!]);
      }
      _lastFetchFailed = false;
    } catch (_) {
      _lastFetchFailed = true;
    } finally {
      _inFlightDays.remove(dayKey);
      _activeRequests = math.max(0, _activeRequests - 1);
      notifyListeners();
    }
  }

  /// Synchronously returns the best available [LunarDay] for [date] in the
  /// user's local timezone: official USNO data when cached, or instant local
  /// Meeus fallback otherwise.
  LunarDay getDay(DateTime date) {
    final normalized = LunarCalculator.normalizeDate(date);
    final oneDay = _oneDayCache[_dayKey(normalized)];

    // Evaluate at user's local noon (converted to UTC) so age & illumination match user's day.
    final DateTime localNoonUtc = localOffsetOverride != null
        ? DateTime.utc(
            normalized.year,
            normalized.month,
            normalized.day,
            12,
            0,
          ).subtract(localOffsetOverride!)
        : DateTime(
            normalized.year,
            normalized.month,
            normalized.day,
            12,
            0,
          ).toUtc();

    final bracket = _findBracketingEvents(localNoonUtc);
    if (bracket != null) {
      final (prevEvent, nextEvent) = bracket;
      final spanMillis =
          nextEvent.utcTime.difference(prevEvent.utcTime).inMilliseconds;
      final elapsedMillis =
          localNoonUtc.difference(prevEvent.utcTime).inMilliseconds;
      final t = spanMillis > 0
          ? (elapsedMillis / spanMillis).clamp(0.0, 1.0)
          : 0.0;

      final qStart = prevEvent.milestoneType.canonicalPhaseFraction;
      final phaseFraction = (qStart + 0.25 * t) % 1.0;

      // Match principal phase milestone against the user's LOCAL calendar date!
      UsnoPhaseEvent? dayMilestone;
      for (final event in _sortedEvents) {
        if (event.matchesLocalDate(normalized, localOffsetOverride)) {
          dayMilestone = event;
          break;
        }
      }

      final phaseType =
          dayMilestone?.milestoneType ?? _intermediatePhase(phaseFraction);

      final illumination =
          ((1.0 - math.cos(phaseFraction * 2.0 * math.pi)) / 2.0).clamp(
            0.0,
            1.0,
          );

      // Lunar age since the most recent official USNO New Moon timestamp.
      final prevNewMoon = _findPrecedingNewMoon(localNoonUtc);
      final ageDays = prevNewMoon != null
          ? (localNoonUtc.difference(prevNewMoon.utcTime).inMinutes / 1440.0)
                .clamp(0.0, LunarCalculator.synodicMonthDays)
          : phaseFraction * LunarCalculator.synodicMonthDays;

      return LunarDay(
        date: normalized,
        phaseFraction: phaseFraction,
        illumination: illumination,
        ageDays: ageDays,
        phaseType: phaseType,
        milestone: dayMilestone?.milestoneType,
        milestoneLocalTime: dayMilestone?.formattedLocalTime(
          localOffsetOverride,
        ),
        overrideIlluminationPercent: oneDay?.illuminationPercent,
        source: LunarDataSource.usnoApi,
      );
    }

    // Fallback to local Meeus calculation (still enriched with USNO one-day illumination if cached)
    final local = LunarCalculator.forDate(normalized);
    if (oneDay != null) {
      final matchesClosest =
          oneDay.closestPhase != null &&
          oneDay.closestPhase!.matchesLocalDate(
            normalized,
            localOffsetOverride,
          );
      return local.copyWith(
        overrideIlluminationPercent: oneDay.illuminationPercent,
        milestone: matchesClosest
            ? oneDay.closestPhase!.milestoneType
            : local.milestone,
        phaseType: matchesClosest
            ? oneDay.closestPhase!.milestoneType
            : local.phaseType,
        milestoneLocalTime: matchesClosest
            ? oneDay.closestPhase!.formattedLocalTime(localOffsetOverride)
            : local.milestoneLocalTime,
        source: LunarDataSource.usnoApi,
      );
    }
    return local;
  }

  /// Generates all calendar days (28, 29, 30, or 31) for the given [year] and [month].
  List<LunarDay> getMonth(int year, int month) {
    final daysInMonth = DateTime(year, month + 1, 0).day;
    return List<LunarDay>.generate(
      daysInMonth,
      (index) => getDay(DateTime(year, month, index + 1)),
      growable: false,
    );
  }

  /// Returns `[d-2, d-1, d, d+1, d+2]` centered on [centerDate].
  List<LunarDay> getFiveDayWindow(DateTime centerDate) {
    final normalized = LunarCalculator.normalizeDate(centerDate);
    return List<LunarDay>.generate(
      5,
      (index) => getDay(
        DateTime(
          normalized.year,
          normalized.month,
          normalized.day + (index - 2),
        ),
      ),
      growable: false,
    );
  }

  void _mergeEvents(List<UsnoPhaseEvent> incoming) {
    if (incoming.isEmpty) return;
    for (final event in incoming) {
      _phaseEventsByEpoch[event.utcTime.millisecondsSinceEpoch] = event;
    }
    _sortedEvents = _phaseEventsByEpoch.values.toList()
      ..sort((a, b) => a.utcTime.compareTo(b.utcTime));
  }

  bool _isRangeCovered(DateTime startUtc, DateTime endUtc) {
    if (_sortedEvents.length < 2) return false;
    final first = _sortedEvents.first.utcTime;
    final last = _sortedEvents.last.utcTime;
    if (first.isAfter(startUtc) || last.isBefore(endUtc)) return false;

    for (var i = 0; i < _sortedEvents.length - 1; i++) {
      final a = _sortedEvents[i].utcTime;
      final b = _sortedEvents[i + 1].utcTime;
      if (b.isBefore(startUtc) || a.isAfter(endUtc)) continue;
      if (b.difference(a).inDays > 10) return false;
    }
    return true;
  }

  (UsnoPhaseEvent, UsnoPhaseEvent)? _findBracketingEvents(DateTime targetUtc) {
    if (_sortedEvents.length < 2) return null;
    for (var i = 0; i < _sortedEvents.length - 1; i++) {
      final a = _sortedEvents[i];
      final b = _sortedEvents[i + 1];
      if (!targetUtc.isBefore(a.utcTime) && !targetUtc.isAfter(b.utcTime)) {
        if (b.utcTime.difference(a.utcTime).inDays <= 10) {
          return (a, b);
        }
      }
    }
    return null;
  }

  UsnoPhaseEvent? _findPrecedingNewMoon(DateTime targetUtc) {
    for (var i = _sortedEvents.length - 1; i >= 0; i--) {
      final event = _sortedEvents[i];
      if (event.milestoneType == LunarPhaseType.newMoon &&
          !event.utcTime.isAfter(targetUtc)) {
        if (targetUtc.difference(event.utcTime).inDays <= 31) {
          return event;
        }
        return null;
      }
    }
    return null;
  }

  static LunarPhaseType _intermediatePhase(double phaseFraction) {
    if (phaseFraction < 0.25) return LunarPhaseType.waxingCrescent;
    if (phaseFraction < 0.50) return LunarPhaseType.waxingGibbous;
    if (phaseFraction < 0.75) return LunarPhaseType.waningGibbous;
    return LunarPhaseType.waningCrescent;
  }

  static String _dayKey(DateTime date) =>
      '${date.year}-${date.month}-${date.day}';

  @override
  void dispose() {
    if (_ownsClient) {
      _apiClient.dispose();
    }
    super.dispose();
  }
}
