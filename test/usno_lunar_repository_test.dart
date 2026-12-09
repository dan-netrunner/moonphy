import 'dart:convert';

import 'package:fase_lunar/data/lunar_repository.dart';
import 'package:fase_lunar/data/usno_api_client.dart';
import 'package:fase_lunar/domain/lunar_day.dart';
import 'package:fase_lunar/domain/lunar_phase_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _StubHttpClient extends http.BaseClient {
  _StubHttpClient(this._handler);

  final Future<http.Response> Function(http.Request request) _handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final req = request as http.Request;
    final res = await _handler(req);
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(res.body)),
      res.statusCode,
      headers: res.headers,
      request: request,
    );
  }
}

const String _sampleUsnoPhasesJson = '''
{
  "apiversion": "4.0.1",
  "day": 17,
  "month": 10,
  "numphases": 16,
  "phasedata": [
    {"day": 18, "month": 10, "phase": "First Quarter", "time": "14:12", "year": 2026},
    {"day": 26, "month": 10, "phase": "Full Moon", "time": "04:11", "year": 2026},
    {"day": 1, "month": 11, "phase": "Last Quarter", "time": "20:28", "year": 2026},
    {"day": 9, "month": 11, "phase": "New Moon", "time": "07:02", "year": 2026},
    {"day": 17, "month": 11, "phase": "First Quarter", "time": "11:48", "year": 2026},
    {"day": 24, "month": 11, "phase": "Full Moon", "time": "14:53", "year": 2026},
    {"day": 1, "month": 12, "phase": "Last Quarter", "time": "06:08", "year": 2026},
    {"day": 9, "month": 12, "phase": "New Moon", "time": "00:52", "year": 2026},
    {"day": 17, "month": 12, "phase": "First Quarter", "time": "05:42", "year": 2026},
    {"day": 24, "month": 12, "phase": "Full Moon", "time": "01:28", "year": 2026},
    {"day": 30, "month": 12, "phase": "Last Quarter", "time": "18:59", "year": 2026},
    {"day": 7, "month": 1, "phase": "New Moon", "time": "20:24", "year": 2027},
    {"day": 15, "month": 1, "phase": "First Quarter", "time": "20:33", "year": 2027}
  ]
}
''';

const String _sampleUsnoOneDayDec8Json = '''
{
  "apiversion": "4.0.1",
  "properties": {
    "data": {
      "closestphase": {
        "day": 9,
        "month": 12,
        "phase": "New Moon",
        "time": "00:52",
        "year": 2026
      },
      "curphase": "New Moon",
      "day": 8,
      "fracillum": "0%",
      "month": 12,
      "year": 2026
    }
  }
}
''';

void main() {
  group('UsnoApiClient & LunarRepository (local timezone)', () {
    test('converts USNO UTC phase timestamps into the user local timezone', () async {
      final client = UsnoApiClient(
        httpClient: _StubHttpClient((req) async {
          if (req.url.path.contains('/moon/phases/date')) {
            return http.Response(_sampleUsnoPhasesJson, 200);
          }
          if (req.url.path.contains('/rstt/oneday')) {
            return http.Response(_sampleUsnoOneDayDec8Json, 200);
          }
          return http.Response('Not found', 404);
        }),
      );

      // Simulate user in UTC-4 (e.g. America/Caracas / AST):
      // USNO New Moon 2026-12-09 00:52 UTC -> 2026-12-08 20:52 local!
      // USNO Full Moon 2026-12-24 01:28 UTC -> 2026-12-23 21:28 local!
      final repository = LunarRepository(
        apiClient: client,
        localOffsetOverride: const Duration(hours: -4),
      );
      addTearDown(() {
        repository.dispose();
        client.dispose();
      });

      await repository.ensureDayLoaded(DateTime(2026, 12, 8));

      final dec8 = repository.getDay(DateTime(2026, 12, 8));
      expect(dec8.source, LunarDataSource.usnoApi);
      expect(dec8.illuminationPercent, 0);
      expect(dec8.milestone, LunarPhaseType.newMoon);
      expect(dec8.phaseType, LunarPhaseType.newMoon);
      expect(dec8.milestoneLocalTime, '20:52');
      expect(dec8.milestoneLocalTime, isNot(contains('UTC')));

      // Dec 9 in UTC-4 has already moved past New Moon into Waxing Crescent
      final dec9 = repository.getDay(DateTime(2026, 12, 9));
      expect(dec9.source, LunarDataSource.usnoApi);
      expect(dec9.milestone, isNull);
      expect(dec9.phaseType, LunarPhaseType.waxingCrescent);

      // Full December month converts 2026-12-24 01:28 UTC -> Dec 23 at 21:28 local
      final decMonth = repository.getMonth(2026, 12);
      expect(decMonth.length, 31);
      expect(decMonth.every((d) => d.source == LunarDataSource.usnoApi), isTrue);
      final dec23 = decMonth[22];
      expect(dec23.milestone, LunarPhaseType.fullMoon);
      expect(dec23.milestoneLocalTime, '21:28');
    });

    test('falls back gracefully to local Meeus engine when USNO is unreachable', () async {
      final client = UsnoApiClient(
        httpClient: _StubHttpClient((_) async => http.Response('Offline', 503)),
      );
      final repository = LunarRepository(
        apiClient: client,
        localOffsetOverride: const Duration(hours: -4),
      );
      addTearDown(() {
        repository.dispose();
        client.dispose();
      });

      await repository.ensureDayLoaded(DateTime(2026, 12, 8));

      expect(repository.lastFetchFailed, isTrue);
      final dec8 = repository.getDay(DateTime(2026, 12, 8));
      expect(dec8.source, LunarDataSource.localMeeus);
      expect(dec8.illuminationPercent, inInclusiveRange(0, 100));
    });
  });
}
