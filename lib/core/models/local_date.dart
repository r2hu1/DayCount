import 'package:flutter/foundation.dart';

/// Pure calendar date without time-of-day or DST side effects.
@immutable
class LocalDate implements Comparable<LocalDate> {
  const LocalDate(this.year, this.month, this.day);

  factory LocalDate.fromDateTime(DateTime dt) =>
      LocalDate(dt.year, dt.month, dt.day);

  factory LocalDate.parse(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid LocalDate ISO string: $iso');
    }
    final y = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    final d = int.parse(parts[2]);
    return LocalDate(y, m, d);
  }

  final int year;
  final int month;
  final int day;

  /// Safe UTC-midnight container used strictly for DST-free calendar arithmetic.
  DateTime toUtcMidnight() => DateTime.utc(year, month, day);

  /// Dart weekday (1 = Monday .. 7 = Sunday).
  int get weekday => toUtcMidnight().weekday;

  String toIsoString() =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  /// Signed calendar-day difference: `other - this` (positive if `other` is after `this`).
  int daysUntil(LocalDate other) =>
      other.toUtcMidnight().difference(toUtcMidnight()).inDays;

  LocalDate addDays(int days) {
    final utc = toUtcMidnight().add(Duration(days: days));
    return LocalDate(utc.year, utc.month, utc.day);
  }

  static bool isLeapYear(int year) =>
      (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);

  static int daysInMonth(int year, int month) {
    switch (month) {
      case 1:
      case 3:
      case 5:
      case 7:
      case 8:
      case 10:
      case 12:
        return 31;
      case 4:
      case 6:
      case 9:
      case 11:
        return 30;
      case 2:
        return isLeapYear(year) ? 29 : 28;
      default:
        throw ArgumentError.value(month, 'month', 'Must be 1..12');
    }
  }

  LocalDate clampToMonth(int targetYear, int targetMonth, int anchorDay) {
    final maxDay = daysInMonth(targetYear, targetMonth);
    return LocalDate(targetYear, targetMonth, anchorDay.clamp(1, maxDay));
  }

  @override
  int compareTo(LocalDate other) {
    if (year != other.year) return year.compareTo(other.year);
    if (month != other.month) return month.compareTo(other.month);
    return day.compareTo(other.day);
  }

  bool operator <(LocalDate other) => compareTo(other) < 0;
  bool operator <=(LocalDate other) => compareTo(other) <= 0;
  bool operator >(LocalDate other) => compareTo(other) > 0;
  bool operator >=(LocalDate other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalDate &&
          year == other.year &&
          month == other.month &&
          day == other.day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => toIsoString();
}
