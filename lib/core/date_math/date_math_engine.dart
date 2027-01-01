import 'package:flutter/foundation.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/enums.dart';
import '../models/local_date.dart';

@immutable
class DateBreakdown {
  const DateBreakdown({
    required this.totalDays,
    required this.years,
    required this.months,
    required this.daysAfterMonths,
    required this.weeks,
    required this.daysAfterWeeks,
    required this.monthsTotal,
    required this.daysAfterTotalMonths,
  });

  final int totalDays;
  final int years;
  final int months;
  final int daysAfterMonths;
  final int weeks;
  final int daysAfterWeeks;
  final int monthsTotal;
  final int daysAfterTotalMonths;
}

@immutable
class SinceStats {
  const SinceStats({
    required this.currentStreakDays,
    required this.longestStreakDays,
    required this.averageGapDays,
    required this.totalResets,
  });

  final int currentStreakDays;
  final int longestStreakDays;
  final double? averageGapDays;
  final int totalResets;
}

@immutable
class EventCountResult {
  const EventCountResult({
    required this.effectiveMode,
    required this.resolvedDate,
    required this.signedDaysDelta,
    required this.absDays,
    required this.breakdown,
    required this.businessDays,
    required this.progress,
    required this.shouldArchive,
  });

  /// Effective mode after past-event behavior is applied.
  final EventMode effectiveMode;

  /// Next occurrence (for repeating Until) or active target/since date.
  final LocalDate resolvedDate;

  /// Positive if resolvedDate is in the future, 0 if today, negative if in the past.
  final int signedDaysDelta;

  final int absDays;
  final DateBreakdown breakdown;
  final int businessDays;

  /// Progress from 0.0 to 1.0 when applicable (Until with start date, or Maintenance with usualGapDays).
  final double? progress;

  final bool shouldArchive;
}

/// Pure, stateless, deterministic date-math engine.
/// Never calls `DateTime.now()` internally so every edge case is unit-testable.
class DateMathEngine {
  const DateMathEngine._();

  /// Converts an instant `now` to a calendar date inside the given timezone location
  /// (or local timezone when `location` is null).
  static LocalDate localDateInZone(DateTime now, tz.Location? location) {
    if (location != null) {
      final zoned = tz.TZDateTime.from(now, location);
      return LocalDate(zoned.year, zoned.month, zoned.day);
    }
    final local = now.isUtc ? now.toLocal() : now;
    return LocalDate(local.year, local.month, local.day);
  }

  /// Resolves a date for a target year handling Feb 29 leap-year rules.
  static LocalDate resolveAnnualDate({
    required int anchorMonth,
    required int anchorDay,
    required int targetYear,
    Feb29Rule feb29Rule = Feb29Rule.feb28,
  }) {
    if (anchorMonth == 2 && anchorDay == 29 && !LocalDate.isLeapYear(targetYear)) {
      return feb29Rule == Feb29Rule.feb28
          ? LocalDate(targetYear, 2, 28)
          : LocalDate(targetYear, 3, 1);
    }
    final maxDay = LocalDate.daysInMonth(targetYear, anchorMonth);
    return LocalDate(targetYear, anchorMonth, anchorDay.clamp(1, maxDay));
  }

  /// Adds `monthsToAdd` months to `(anchorYear, anchorMonth, anchorDay)` while
  /// clamping strictly to the month length and never permanently drifting from `anchorDay`.
  static LocalDate addMonthsAnchored({
    required int anchorYear,
    required int anchorMonth,
    required int anchorDay,
    required int monthsToAdd,
  }) {
    final totalMonths = (anchorYear * 12) + (anchorMonth - 1) + monthsToAdd;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final maxDay = LocalDate.daysInMonth(targetYear, targetMonth);
    return LocalDate(targetYear, targetMonth, anchorDay.clamp(1, maxDay));
  }

  /// Computes the next occurrence on or after `today` for a repeating event.
  /// For timed daily repeats, if today's time has already passed, advances to tomorrow.
  static LocalDate nextOccurrence({
    required LocalDate anchorDate,
    required LocalDate today,
    required RepeatFrequency frequency,
    int? customRepeatInterval,
    Feb29Rule feb29Rule = Feb29Rule.feb28,
    bool includesTime = false,
    int? targetMinutes,
    int? nowMinutes,
  }) {
    if (frequency == RepeatFrequency.none) return anchorDate;

    final timePassedToday = includesTime &&
        targetMinutes != null &&
        nowMinutes != null &&
        nowMinutes > targetMinutes;

    switch (frequency) {
      case RepeatFrequency.none:
        return anchorDate;

      case RepeatFrequency.daily:
        if (anchorDate > today) return anchorDate;
        if (anchorDate == today && !timePassedToday) return today;
        return timePassedToday ? today.addDays(1) : today;

      case RepeatFrequency.weekly:
        if (anchorDate >= today) return anchorDate;
        final daysPast = anchorDate.daysUntil(today);
        final weeks = (daysPast / 7).ceil();
        return anchorDate.addDays(weeks * 7);

      case RepeatFrequency.monthly:
        if (anchorDate >= today) return anchorDate;
        final monthDiff =
            (today.year - anchorDate.year) * 12 + (today.month - anchorDate.month);
        var candidate = addMonthsAnchored(
          anchorYear: anchorDate.year,
          anchorMonth: anchorDate.month,
          anchorDay: anchorDate.day,
          monthsToAdd: monthDiff < 0 ? 0 : monthDiff,
        );
        if (candidate < today) {
          candidate = addMonthsAnchored(
            anchorYear: anchorDate.year,
            anchorMonth: anchorDate.month,
            anchorDay: anchorDate.day,
            monthsToAdd: (monthDiff < 0 ? 0 : monthDiff) + 1,
          );
        }
        return candidate;

      case RepeatFrequency.yearly:
        if (anchorDate >= today) return anchorDate;
        var candidate = resolveAnnualDate(
          anchorMonth: anchorDate.month,
          anchorDay: anchorDate.day,
          targetYear: today.year,
          feb29Rule: feb29Rule,
        );
        if (candidate < today) {
          candidate = resolveAnnualDate(
            anchorMonth: anchorDate.month,
            anchorDay: anchorDate.day,
            targetYear: today.year + 1,
            feb29Rule: feb29Rule,
          );
        }
        return candidate;

      case RepeatFrequency.customDays:
        final step = (customRepeatInterval ?? 1).clamp(1, 36500);
        if (anchorDate >= today) return anchorDate;
        final daysPast = anchorDate.daysUntil(today);
        final cycles = (daysPast / step).ceil();
        return anchorDate.addDays(cycles * step);
    }
  }

  /// Calendar-aware breakdown between two dates (always non-negative).
  static DateBreakdown breakdownBetween(LocalDate a, LocalDate b) {
    final start = a <= b ? a : b;
    final end = a <= b ? b : a;
    final totalDays = start.daysUntil(end);
    final weeks = totalDays ~/ 7;
    final daysAfterWeeks = totalDays % 7;

    // Exact years / months / days walk
    var years = end.year - start.year;
    var candidate = _clampDate(start.year + years, start.month, start.day);
    if (candidate > end) {
      years -= 1;
      candidate = _clampDate(start.year + years, start.month, start.day);
    }

    var months = 0;
    while (true) {
      final next = addMonthsAnchored(
        anchorYear: start.year + years,
        anchorMonth: start.month,
        anchorDay: start.day,
        monthsToAdd: months + 1,
      );
      if (next <= end) {
        months += 1;
        candidate = next;
      } else {
        break;
      }
    }

    final daysAfterMonths = candidate.daysUntil(end);
    final monthsTotal = years * 12 + months;
    return DateBreakdown(
      totalDays: totalDays,
      years: years,
      months: months,
      daysAfterMonths: daysAfterMonths,
      weeks: weeks,
      daysAfterWeeks: daysAfterWeeks,
      monthsTotal: monthsTotal,
      daysAfterTotalMonths: daysAfterMonths,
    );
  }

  static LocalDate _clampDate(int year, int month, int day) {
    final maxDay = LocalDate.daysInMonth(year, month);
    return LocalDate(year, month, day.clamp(1, maxDay));
  }

  /// O(1) business-day count between two calendar dates, excluding configured weekend weekdays.
  /// Convention: `Friday -> Monday` is 1 business day when Sat/Sun are weekends.
  static int businessDaysBetween(
    LocalDate a,
    LocalDate b, {
    List<int> weekendWeekdays = const [DateTime.saturday, DateTime.sunday],
  }) {
    final start = a <= b ? a : b;
    final end = a <= b ? b : a;
    final totalDays = start.daysUntil(end);
    if (totalDays == 0) return 0;

    final weekendSet = weekendWeekdays.toSet();
    final workdaysPerWeek = 7 - weekendSet.length;
    final fullWeeks = totalDays ~/ 7;
    final remainder = totalDays % 7;

    var count = fullWeeks * workdaysPerWeek;
    // Count days (start + 1 .. end) for the remainder window
    var weekday = (start.weekday % 7) + 1;
    for (var i = 0; i < remainder; i++) {
      if (!weekendSet.contains(weekday)) {
        count += 1;
      }
      weekday = (weekday % 7) + 1;
    }
    return count;
  }

  /// Main computation for an event given explicit `now`, timezone location, and user settings.
  static EventCountResult evaluate({
    required DateTime now,
    required EventMode mode,
    required SinceFlavor sinceFlavor,
    required LocalDate targetDate,
    LocalDate? startDate,
    int? usualGapDays,
    RepeatFrequency repeatFrequency = RepeatFrequency.none,
    int? customRepeatInterval,
    PastBehavior pastBehavior = PastBehavior.countUp,
    Feb29Rule feb29Rule = Feb29Rule.feb28,
    List<int> weekendWeekdays = const [DateTime.saturday, DateTime.sunday],
    tz.Location? location,
    bool includesTime = false,
    int? targetMinutes,
  }) {
    final zonedNow = location != null
        ? tz.TZDateTime.from(now, location)
        : (now.isUtc ? now.toLocal() : now);
    final today = LocalDate(zonedNow.year, zonedNow.month, zonedNow.day);
    final nowMinutes = zonedNow.hour * 60 + zonedNow.minute;

    var effectiveMode = mode;
    var resolvedDate = targetDate;
    var shouldArchive = false;

    if (mode == EventMode.until) {
      if (repeatFrequency != RepeatFrequency.none &&
          pastBehavior == PastBehavior.rollOver) {
        resolvedDate = nextOccurrence(
          anchorDate: targetDate,
          today: today,
          frequency: repeatFrequency,
          customRepeatInterval: customRepeatInterval,
          feb29Rule: feb29Rule,
          includesTime: includesTime,
          targetMinutes: targetMinutes,
          nowMinutes: nowMinutes,
        );
      } else if (targetDate < today) {
        switch (pastBehavior) {
          case PastBehavior.countUp:
            effectiveMode = EventMode.since;
            break;
          case PastBehavior.rollOver:
            if (repeatFrequency != RepeatFrequency.none) {
              resolvedDate = nextOccurrence(
                anchorDate: targetDate,
                today: today,
                frequency: repeatFrequency,
                customRepeatInterval: customRepeatInterval,
                feb29Rule: feb29Rule,
              );
            } else {
              effectiveMode = EventMode.since;
            }
            break;
          case PastBehavior.archive:
            shouldArchive = true;
            effectiveMode = EventMode.since;
            break;
        }
      }
    }

    final signedDelta = today.daysUntil(resolvedDate);
    final absDays = signedDelta.abs();
    final breakdown = breakdownBetween(today, resolvedDate);
    final businessDays = businessDaysBetween(
      today,
      resolvedDate,
      weekendWeekdays: weekendWeekdays,
    );

    double? progress;
    if (effectiveMode == EventMode.until && startDate != null) {
      final totalSpan = startDate.daysUntil(resolvedDate);
      if (totalSpan > 0) {
        final elapsed = startDate.daysUntil(today);
        progress = (elapsed / totalSpan).clamp(0.0, 1.0);
      }
    } else if (effectiveMode == EventMode.since &&
        sinceFlavor == SinceFlavor.maintenance &&
        usualGapDays != null &&
        usualGapDays > 0) {
      progress = (absDays / usualGapDays).clamp(0.0, 1.5);
    }

    return EventCountResult(
      effectiveMode: effectiveMode,
      resolvedDate: resolvedDate,
      signedDaysDelta: signedDelta,
      absDays: absDays,
      breakdown: breakdown,
      businessDays: businessDays,
      progress: progress,
      shouldArchive: shouldArchive,
    );
  }

  /// Calculates live duration remaining or elapsed for the Live H:M:S unit.
  static Duration liveDuration({
    required DateTime now,
    required LocalDate resolvedDate,
    required bool includesTime,
    int? targetMinutes,
    tz.Location? location,
  }) {
    final hour = includesTime ? (targetMinutes ?? 0) ~/ 60 : 0;
    final minute = includesTime ? (targetMinutes ?? 0) % 60 : 0;

    final DateTime targetInstant;
    if (location != null) {
      targetInstant = tz.TZDateTime(
        location,
        resolvedDate.year,
        resolvedDate.month,
        resolvedDate.day,
        hour,
        minute,
      );
    } else {
      targetInstant = DateTime(
        resolvedDate.year,
        resolvedDate.month,
        resolvedDate.day,
        hour,
        minute,
      );
    }
    return targetInstant.difference(now);
  }

  /// Calculates current streak, longest streak, average gap, and total resets
  /// strictly from the active `currentSinceDate` and sorted reset dates.
  static SinceStats computeSinceStats({
    required LocalDate today,
    required LocalDate currentSinceDate,
    required List<LocalDate> resetDates,
  }) {
    final currentStreak = currentSinceDate.daysUntil(today).clamp(0, 999999);
    if (resetDates.isEmpty) {
      return SinceStats(
        currentStreakDays: currentStreak,
        longestStreakDays: currentStreak,
        averageGapDays: null,
        totalResets: 0,
      );
    }

    final sorted = [...resetDates]..sort();
    final gaps = <int>[];
    for (var i = 1; i < sorted.length; i++) {
      final gap = sorted[i - 1].daysUntil(sorted[i]);
      if (gap >= 0) gaps.add(gap);
    }

    var longest = currentStreak;
    for (final g in gaps) {
      if (g > longest) longest = g;
    }

    final avg = gaps.isEmpty
        ? null
        : gaps.reduce((a, b) => a + b) / gaps.length;

    return SinceStats(
      currentStreakDays: currentStreak,
      longestStreakDays: longest,
      averageGapDays: avg,
      totalResets: sorted.length,
    );
  }

  /// Formats an `EventCountResult` according to the requested `DisplayUnit`.
  static ({String primary, String unitLabel}) formatCount(
    EventCountResult result,
    DisplayUnit unit, {
    Duration? liveDelta,
  }) {
    final isUntil = result.effectiveMode == EventMode.until;
    if (result.signedDaysDelta == 0 && unit == DisplayUnit.days) {
      return (primary: '0', unitLabel: 'TODAY');
    }

    switch (unit) {
      case DisplayUnit.days:
        final n = result.absDays;
        if (isUntil) {
          return (
            primary: '$n',
            unitLabel: n == 1 ? 'DAY LEFT' : 'DAYS LEFT',
          );
        }
        return (
          primary: '$n',
          unitLabel: n == 1 ? 'DAY SINCE' : 'DAYS SINCE',
        );

      case DisplayUnit.weeksAndDays:
        final b = result.breakdown;
        return (
          primary: '${b.weeks}w ${b.daysAfterWeeks}d',
          unitLabel: isUntil ? 'LEFT' : 'SINCE',
        );

      case DisplayUnit.monthsAndDays:
        final b = result.breakdown;
        return (
          primary: '${b.monthsTotal}m ${b.daysAfterTotalMonths}d',
          unitLabel: isUntil ? 'LEFT' : 'SINCE',
        );

      case DisplayUnit.yearsMonthsDays:
        final b = result.breakdown;
        return (
          primary: '${b.years}y ${b.months}m ${b.daysAfterMonths}d',
          unitLabel: isUntil ? 'LEFT' : 'SINCE',
        );

      case DisplayUnit.businessDays:
        final n = result.businessDays;
        return (
          primary: '$n',
          unitLabel: isUntil ? 'WORK DAYS LEFT' : 'WORK DAYS SINCE',
        );

      case DisplayUnit.liveHMS:
        final d = (liveDelta ?? Duration.zero).abs();
        final days = d.inDays;
        final hours = d.inHours.remainder(24).toString().padLeft(2, '0');
        final mins = d.inMinutes.remainder(60).toString().padLeft(2, '0');
        final secs = d.inSeconds.remainder(60).toString().padLeft(2, '0');
        return (
          primary: '${days}d $hours:$mins:$secs',
          unitLabel: isUntil ? 'LIVE LEFT' : 'LIVE SINCE',
        );

      case DisplayUnit.percentage:
        final p = result.progress;
        if (p == null) {
          return formatCount(result, DisplayUnit.days);
        }
        final pct = (p * 100).round();
        return (
          primary: '$pct%',
          unitLabel: isUntil ? 'COMPLETE' : 'OF USUAL GAP',
        );
    }
  }

  /// Cycles to the next available unit (skips percentage when no progress span exists).
  static DisplayUnit nextDisplayUnit(
    DisplayUnit current, {
    required bool hasProgress,
    required bool includeLive,
  }) {
    const order = DisplayUnit.values;
    var idx = order.indexOf(current);
    for (var i = 0; i < order.length; i++) {
      idx = (idx + 1) % order.length;
      final candidate = order[idx];
      if (candidate == DisplayUnit.percentage && !hasProgress) continue;
      if (candidate == DisplayUnit.liveHMS && !includeLive) continue;
      return candidate;
    }
    return DisplayUnit.days;
  }
}
