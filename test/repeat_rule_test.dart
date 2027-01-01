import 'package:daycount/core/date_math/date_math_engine.dart';
import 'package:daycount/core/models/enums.dart';
import 'package:daycount/core/models/local_date.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Feb 29 leap-year birthday', () {
    test('resolves to Feb 28 in non-leap year 2027 by default', () {
      final next = DateMathEngine.nextOccurrence(
        anchorDate: const LocalDate(2000, 2, 29),
        today: const LocalDate(2027, 2, 20),
        frequency: RepeatFrequency.yearly,
        feb29Rule: Feb29Rule.feb28,
      );
      expect(next, const LocalDate(2027, 2, 28));
    });

    test('resolves to Mar 1 in non-leap year 2027 when configured', () {
      final next = DateMathEngine.nextOccurrence(
        anchorDate: const LocalDate(2000, 2, 29),
        today: const LocalDate(2027, 2, 20),
        frequency: RepeatFrequency.yearly,
        feb29Rule: Feb29Rule.mar1,
      );
      expect(next, const LocalDate(2027, 3, 1));
    });

    test('maps back to Feb 29 in leap year 2028', () {
      final next = DateMathEngine.nextOccurrence(
        anchorDate: const LocalDate(2000, 2, 29),
        today: const LocalDate(2028, 2, 20),
        frequency: RepeatFrequency.yearly,
        feb29Rule: Feb29Rule.feb28,
      );
      expect(next, const LocalDate(2028, 2, 29));
    });
  });

  group('Monthly repeat anchor clamping', () {
    test('Jan 31 anchor produces Feb 28, Mar 31, Apr 30, May 31', () {
      expect(
        DateMathEngine.addMonthsAnchored(
          anchorYear: 2027,
          anchorMonth: 1,
          anchorDay: 31,
          monthsToAdd: 1,
        ),
        const LocalDate(2027, 2, 28),
      );
      expect(
        DateMathEngine.addMonthsAnchored(
          anchorYear: 2027,
          anchorMonth: 1,
          anchorDay: 31,
          monthsToAdd: 2,
        ),
        const LocalDate(2027, 3, 31),
      );
      expect(
        DateMathEngine.addMonthsAnchored(
          anchorYear: 2027,
          anchorMonth: 1,
          anchorDay: 31,
          monthsToAdd: 3,
        ),
        const LocalDate(2027, 4, 30),
      );
      expect(
        DateMathEngine.addMonthsAnchored(
          anchorYear: 2027,
          anchorMonth: 1,
          anchorDay: 31,
          monthsToAdd: 4,
        ),
        const LocalDate(2027, 5, 31),
      );
    });

    test('nextOccurrence rolls Jan 31 past Feb 28 to Mar 31', () {
      final next = DateMathEngine.nextOccurrence(
        anchorDate: const LocalDate(2027, 1, 31),
        today: const LocalDate(2027, 3, 1),
        frequency: RepeatFrequency.monthly,
      );
      expect(next, const LocalDate(2027, 3, 31));
    });
  });

  group('Daily & custom repeats', () {
    test('timed daily repeat advances to tomorrow once time passes', () {
      final next = DateMathEngine.nextOccurrence(
        anchorDate: const LocalDate(2027, 1, 1),
        today: const LocalDate(2027, 1, 10),
        frequency: RepeatFrequency.daily,
        includesTime: true,
        targetMinutes: 6 * 60, // 06:00
        nowMinutes: 7 * 60, // 07:00
      );
      expect(next, const LocalDate(2027, 1, 11));
    });

    test('custom every 10 days repeat jumps cleanly', () {
      final next = DateMathEngine.nextOccurrence(
        anchorDate: const LocalDate(2027, 1, 1),
        today: const LocalDate(2027, 1, 15),
        frequency: RepeatFrequency.customDays,
        customRepeatInterval: 10,
      );
      expect(next, const LocalDate(2027, 1, 21));
    });
  });
}
