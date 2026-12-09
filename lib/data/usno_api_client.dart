import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/lunar_phase_type.dart';

/// A single principal lunar phase timestamp returned by USNO `/api/moon/phases/date`.
/// Stored canonically in UTC and converted to the user's local timezone on display.
class UsnoPhaseEvent {
  const UsnoPhaseEvent({
    required this.year,
    required this.month,
    required this.day,
    required this.rawTimeUtc,
    required this.utcTime,
    required this.milestoneType,
  });

  final int year;
  final int month;
  final int day;
  final String rawTimeUtc;
  final DateTime utcTime;
  final LunarPhaseType milestoneType;

  /// Converts the official USNO UTC instant to the user's local timezone
  /// (or applies [localOffsetOverride] in deterministic tests).
  DateTime toLocalTime([Duration? localOffsetOverride]) {
    if (localOffsetOverride != null) {
      return utcTime.add(localOffsetOverride);
    }
    return utcTime.toLocal();
  }

  /// Formats the event time as `HH:mm` in the user's local timezone (no UTC label).
  String formattedLocalTime([Duration? localOffsetOverride]) {
    final local = toLocalTime(localOffsetOverride);
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// Whether this phase occurs on [localDate] in the user's local timezone.
  bool matchesLocalDate(DateTime localDate, [Duration? localOffsetOverride]) {
    final local = toLocalTime(localOffsetOverride);
    return local.year == localDate.year &&
        local.month == localDate.month &&
        local.day == localDate.day;
  }

  static UsnoPhaseEvent? tryParseJson(Map<String, dynamic> json) {
    final year = (json['year'] as num?)?.toInt();
    final month = (json['month'] as num?)?.toInt();
    final day = (json['day'] as num?)?.toInt();
    final phaseRaw = json['phase'] as String?;
    final timeRaw = (json['time'] as String?)?.trim() ?? '00:00';

    if (year == null || month == null || day == null || phaseRaw == null) {
      return null;
    }

    final milestoneType = UsnoApiClient.parsePrincipalPhase(phaseRaw);
    if (milestoneType == null) return null;

    final timeParts = timeRaw.split(':');
    final hour = timeParts.isNotEmpty ? int.tryParse(timeParts[0]) ?? 0 : 0;
    final minute = timeParts.length > 1 ? int.tryParse(timeParts[1]) ?? 0 : 0;

    return UsnoPhaseEvent(
      year: year,
      month: month,
      day: day,
      rawTimeUtc: timeRaw,
      utcTime: DateTime.utc(year, month, day, hour, minute),
      milestoneType: milestoneType,
    );
  }
}

/// Official daily lunar snapshot returned by USNO `/api/rstt/oneday`.
class UsnoOneDayData {
  const UsnoOneDayData({
    required this.date,
    this.illuminationPercent,
    this.currentPhaseName,
    this.closestPhase,
  });

  final DateTime date;
  final int? illuminationPercent;
  final String? currentPhaseName;
  final UsnoPhaseEvent? closestPhase;
}

/// HTTP client for the official US Naval Observatory (USNO) Astronomical
/// Applications API (`https://aa.usno.navy.mil/api/`).
/// Free, no API key required, and CORS-enabled for Flutter Web.
class UsnoApiClient {
  UsnoApiClient({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 8),
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsClient = httpClient == null;

  static const String baseUrl = 'https://aa.usno.navy.mil/api';

  final http.Client _httpClient;
  final bool _ownsClient;
  final Duration timeout;

  /// Fetches [numPhases] consecutive principal lunar phases starting at [startDate].
  Future<List<UsnoPhaseEvent>> fetchPhasesFromDate(
    DateTime startDate, {
    int numPhases = 16,
  }) async {
    final uri = Uri.parse(
      '$baseUrl/moon/phases/date?date=${_formatIsoDate(startDate)}&nump=$numPhases',
    );
    final response = await _httpClient.get(uri).timeout(timeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        'USNO phases API returned HTTP ${response.statusCode}',
        uri,
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final phaseData = decoded['phasedata'] as List<dynamic>? ?? const [];

    final events = <UsnoPhaseEvent>[];
    for (final entry in phaseData) {
      if (entry is Map<String, dynamic>) {
        final parsed = UsnoPhaseEvent.tryParseJson(entry);
        if (parsed != null) {
          events.add(parsed);
        }
      }
    }
    events.sort((a, b) => a.utcTime.compareTo(b.utcTime));
    return events;
  }

  /// Fetches official one-day sun/moon illumination and phase metadata from USNO (UTC wire format).
  Future<UsnoOneDayData> fetchOneDay(DateTime date) async {
    final normalized = DateTime(date.year, date.month, date.day);
    final uri = Uri.parse(
      '$baseUrl/rstt/oneday?date=${_formatIsoDate(normalized)}&coords=0,0',
    );
    final response = await _httpClient.get(uri).timeout(timeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        'USNO oneday API returned HTTP ${response.statusCode}',
        uri,
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final properties = decoded['properties'] as Map<String, dynamic>?;
    final data = properties?['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const FormatException('Missing properties.data in USNO response');
    }

    final fracRaw = (data['fracillum'] as String?)?.replaceAll('%', '').trim();
    final illuminationPercent = fracRaw != null ? int.tryParse(fracRaw) : null;
    final currentPhaseName = data['curphase'] as String?;

    UsnoPhaseEvent? closestPhase;
    final closestRaw = data['closestphase'];
    if (closestRaw is Map<String, dynamic>) {
      closestPhase = UsnoPhaseEvent.tryParseJson(closestRaw);
    }

    return UsnoOneDayData(
      date: normalized,
      illuminationPercent: illuminationPercent,
      currentPhaseName: currentPhaseName,
      closestPhase: closestPhase,
    );
  }

  static LunarPhaseType? parsePrincipalPhase(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'new moon' => LunarPhaseType.newMoon,
      'first quarter' => LunarPhaseType.firstQuarter,
      'full moon' => LunarPhaseType.fullMoon,
      'last quarter' => LunarPhaseType.lastQuarter,
      _ => null,
    };
  }

  static String _formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  void dispose() {
    if (_ownsClient) {
      _httpClient.close();
    }
  }
}
