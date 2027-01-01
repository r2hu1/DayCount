import 'dart:convert';
import 'dart:io';

import 'package:daycount/core/date_math/date_math_engine.dart';
import 'package:daycount/core/models/enums.dart';
import 'package:daycount/core/models/local_date.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
  });

  group('Shared cross-platform fixture cases', () {
    test('all shared date math fixture cases match expected delta', () {
      final raw = File('test/fixtures/date_math_cases.json').readAsStringSync();
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final cases = (json['cases'] as List).cast<Map<String, dynamic>>();

      for (final c in cases) {
        final today = LocalDate.parse(c['today'] as String);
        final target = LocalDate.parse(c['target'] as String);
        final mode = (c['mode'] as String) == 'until'
            ? EventMode.until
            : EventMode.since;
        final expected = c['expectedSignedDelta'] as int;

        final result = DateMathEngine.evaluate(
          now: DateTime(today.year, today.month, today.day, 12, 0),
          mode: mode,
          sinceFlavor: SinceFlavor.milestone,
          targetDate: target,
        );

        expect(
          result.signedDaysDelta,
          expected,
          reason: 'Case ${c['name']} failed',
        );
      }
    });
  });

  group('DST & Midnight boundaries', () {
    test('DST spring forward (23-hour day) returns exactly 1 day', () {
      final ny = tz.getLocation('America/New_York');
      final now = tz.TZDateTime(ny, 2027, 3, 14, 0, 30);
      final result = DateMathEngine.evaluate(
        now: now,
        mode: EventMode.until,
        sinceFlavor: SinceFlavor.milestone,
        targetDate: const LocalDate(2027, 3, 15),
        location: ny,
      );
      expect(result.signedDaysDelta, 1);
      expect(result.absDays, 1);
    });

    test('DST fall back (25-hour day) returns exactly 1 day', () {
      final ny = tz.getLocation('America/New_York');
      final now = tz.TZDateTime(ny, 2027, 11, 7, 0, 30);
      final result = DateMathEngine.evaluate(
        now: now,
        mode: EventMode.until,
        sinceFlavor: SinceFlavor.milestone,
        targetDate: const LocalDate(2027, 11, 8),
        location: ny,
      );
      expect(result.signedDaysDelta, 1);
      expect(result.absDays, 1);
    });

    test('Midnight boundary 23:59:59 -> 1 day, 00:00:01 -> 0 days (Today)', () {
      final beforeMidnight = DateTime(2027, 5, 11, 23, 59, 59);
      final afterMidnight = DateTime(2027, 5, 12, 0, 0, 1);
      const target = LocalDate(2027, 5, 12);

      final r1 = DateMathEngine.evaluate(
        now: beforeMidnight,
        mode: EventMode.until,
        sinceFlavor: SinceFlavor.milestone,
        targetDate: target,
      );
      final r2 = DateMathEngine.evaluate(
        now: afterMidnight,
        mode: EventMode.until,
        sinceFlavor: SinceFlavor.milestone,
        targetDate: target,
      );

      expect(r1.signedDaysDelta, 1);
      expect(r2.signedDaysDelta, 0);
      expect(
        DateMathEngine.formatCount(r2, DisplayUnit.days).unitLabel,
        'TODAY',
      );
    });

    test('Pinned America/New_York vs floating local Asia/Kolkata', () {
      final ny = tz.getLocation('America/New_York');
      final kolkata = tz.getLocation('Asia/Kolkata');
      // 2027-05-12 03:00 IST == 2027-05-11 17:30 EDT
      final instant = tz.TZDateTime(kolkata, 2027, 5, 12, 3, 0).toUtc();

      final nyResult = DateMathEngine.evaluate(
        now: instant,
        mode: EventMode.until,
        sinceFlavor: SinceFlavor.milestone,
        targetDate: const LocalDate(2027, 5, 12),
        location: ny,
      );
      final istResult = DateMathEngine.evaluate(
        now: instant,
        mode: EventMode.until,
        sinceFlavor: SinceFlavor.milestone,
        targetDate: const LocalDate(2027, 5, 12),
        location: kolkata,
      );

      expect(nyResult.signedDaysDelta, 1);
      expect(istResult.signedDaysDelta, 0);
    });
  });

  group('Business days', () {
    test('Friday to Monday is 1 business day (Sat/Sun weekend)', () {
      final count = DateMathEngine.businessDaysBetween(
        const LocalDate(2027, 1, 8), // Friday
        const LocalDate(2027, 1, 11), // Monday
        weekendWeekdays: WeekendPreset.satSun.weekdays,
      );
      expect(count, 1);
    });

    test('Friday to Monday is 2 business days (Fri/Sat weekend)', () {
      final count = DateMathEngine.businessDaysBetween(
        const LocalDate(2027, 1, 8), // Friday
        const LocalDate(2027, 1, 11), // Monday
        weekendWeekdays: WeekendPreset.friSat.weekdays,
      );
      expect(count, 2);
    });
  });

  group('Breakdown & Since stats', () {
    test('400 days breakdown is consistent and non-negative', () {
      final b = DateMathEngine.breakdownBetween(
        const LocalDate(2027, 1, 1),
        const LocalDate(2027, 1, 1).addDays(400),
      );
      expect(b.totalDays, 400);
      expect(b.weeks, 57);
      expect(b.daysAfterWeeks, 1);
      expect(b.years, 1);
      expect(b.months, 1);
      expect(b.daysAfterMonths, greaterThanOrEqualTo(0));
    });

    test('Backdated and deleted reset logs recalculate stats', () {
      final today = const LocalDate(2027, 3, 1);
      final withLogs = DateMathEngine.computeSinceStats(
        today: today,
        currentSinceDate: const LocalDate(2027, 2, 20),
        resetDates: const [
          LocalDate(2027, 1, 1),
          LocalDate(2027, 1, 31), // 30 day gap
          LocalDate(2027, 2, 20), // 20 day gap
        ],
      );
      expect(withLogs.currentStreakDays, 9);
      expect(withLogs.longestStreakDays, 30);
      expect(withLogs.averageGapDays, 25.0);
      expect(withLogs.totalResets, 3);

      // Delete middle reset
      final afterDelete = DateMathEngine.computeSinceStats(
        today: today,
        currentSinceDate: const LocalDate(2027, 2, 20),
        resetDates: const [
          LocalDate(2027, 1, 1),
          LocalDate(2027, 2, 20), // 50 day gap
        ],
      );
      expect(afterDelete.longestStreakDays, 50);
      expect(afterDelete.averageGapDays, 50.0);
      expect(afterDelete.totalResets, 2);
    });
  });

  group('Past-event behavior', () {
    test('one-off Until event counts up after Day 0 when configured', () {
      final r = DateMathEngine.evaluate(
        now: DateTime(2027, 5, 13, 10, 0),
        mode: EventMode.until,
        sinceFlavor: SinceFlavor.milestone,
        targetDate: const LocalDate(2027, 5, 12),
        pastBehavior: PastBehavior.countUp,
      );
      expect(r.effectiveMode, EventMode.since);
      expect(r.absDays, 1);
    });

    test('one-off Until event flags archive after Day 0 when configured', () {
      final r = DateMathEngine.evaluate(
        now: DateTime(2027, 5, 13, 10, 0),
        mode: EventMode.until,
        sinceFlavor: SinceFlavor.milestone,
        targetDate: const LocalDate(2027, 5, 12),
        pastBehavior: PastBehavior.archive,
      );
      expect(r.shouldArchive, isTrue);
    });
  });
}
