import 'package:fase_lunar/domain/lunar_calculator.dart';
import 'package:fase_lunar/domain/lunar_phase_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LunarCalculator', () {
    test('buildMonth returns 28, 29, 30, and 31 days accurately', () {
      expect(LunarCalculator.buildMonth(2026, 2).length, 28); // Non-leap Feb
      expect(LunarCalculator.buildMonth(2028, 2).length, 29); // Leap Feb
      expect(LunarCalculator.buildMonth(2026, 11).length, 30); // November
      expect(LunarCalculator.buildMonth(2026, 12).length, 31); // December
    });

    test('phaseFraction and illumination stay within valid astronomical bounds', () {
      final days = LunarCalculator.buildMonth(2026, 12);
      for (final day in days) {
        expect(day.phaseFraction, inInclusiveRange(0.0, 1.0));
        expect(day.illumination, inInclusiveRange(0.0, 1.0));
        expect(day.ageDays, inInclusiveRange(0.0, LunarCalculator.synodicMonthDays));
      }
    });

    test('identifies known astronomical New Moon and Full Moon reference dates', () {
      // Known astronomical reference:
      // 2026-12-09 is New Moon (UTC ~00:52), 2026-12-24 is Full Moon (UTC ~01:28).
      final decDays = LunarCalculator.buildMonth(2026, 12);
      final newMoonDays =
          decDays.where((d) => d.milestone == LunarPhaseType.newMoon).toList();
      final fullMoonDays =
          decDays.where((d) => d.milestone == LunarPhaseType.fullMoon).toList();

      expect(newMoonDays, hasLength(1));
      expect(fullMoonDays, hasLength(1));
      expect(newMoonDays.first.date.day, inInclusiveRange(8, 10));
      expect(fullMoonDays.first.date.day, inInclusiveRange(23, 25));

      // Verify illumination around New Moon is very low and around Full Moon is very high.
      expect(newMoonDays.first.illumination, lessThan(0.06));
      expect(fullMoonDays.first.illumination, greaterThan(0.94));
    });

    test('buildFiveDayWindow returns [d-2, d-1, d, d+1, d+2]', () {
      final center = DateTime(2026, 12, 8);
      final window = LunarCalculator.buildFiveDayWindow(center);
      expect(window.length, 5);
      expect(window[0].date, DateTime(2026, 12, 6));
      expect(window[1].date, DateTime(2026, 12, 7));
      expect(window[2].date, DateTime(2026, 12, 8));
      expect(window[3].date, DateTime(2026, 12, 9));
      expect(window[4].date, DateTime(2026, 12, 10));
    });
  });
}
