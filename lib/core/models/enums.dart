enum EventMode {
  until,
  since;

  String get label => this == EventMode.until ? 'Until' : 'Since';
}

enum SinceFlavor {
  milestone,
  quitHabit,
  maintenance;

  String get label => switch (this) {
        SinceFlavor.milestone => 'Milestone',
        SinceFlavor.quitHabit => 'Habit / Quit',
        SinceFlavor.maintenance => 'Maintenance',
      };
}

enum DisplayUnit {
  days,
  weeksAndDays,
  monthsAndDays,
  yearsMonthsDays,
  businessDays,
  liveHMS,
  percentage;

  String get label => switch (this) {
        DisplayUnit.days => 'Days',
        DisplayUnit.weeksAndDays => 'Weeks & Days',
        DisplayUnit.monthsAndDays => 'Months & Days',
        DisplayUnit.yearsMonthsDays => 'Y / M / D',
        DisplayUnit.businessDays => 'Business Days',
        DisplayUnit.liveHMS => 'Live H:M:S',
        DisplayUnit.percentage => 'Percentage',
      };
}

enum RepeatFrequency {
  none,
  daily,
  weekly,
  monthly,
  yearly,
  customDays;

  String get label => switch (this) {
        RepeatFrequency.none => 'Does not repeat',
        RepeatFrequency.daily => 'Daily',
        RepeatFrequency.weekly => 'Weekly',
        RepeatFrequency.monthly => 'Monthly',
        RepeatFrequency.yearly => 'Yearly',
        RepeatFrequency.customDays => 'Custom',
      };
}

enum PastBehavior {
  countUp,
  rollOver,
  archive;

  String get label => switch (this) {
        PastBehavior.countUp => 'Keep counting up',
        PastBehavior.rollOver => 'Roll over to next',
        PastBehavior.archive => 'Move to archive',
      };
}

enum Feb29Rule {
  feb28,
  mar1;

  String get label =>
      this == Feb29Rule.feb28 ? 'February 28' : 'March 1';
}

enum AppThemeMode {
  system,
  light,
  dark;

  String get label => switch (this) {
        AppThemeMode.system => 'System',
        AppThemeMode.light => 'Light',
        AppThemeMode.dark => 'OLED Dark',
      };
}

enum CardStyle {
  minimal,
  tinted,
  highContrast;

  String get label => switch (this) {
        CardStyle.minimal => 'Minimal',
        CardStyle.tinted => 'Tinted',
        CardStyle.highContrast => 'High Contrast',
      };
}

enum EventSortOrder {
  soonestFirst,
  longestSince,
  recentlyReset,
  alphabetical,
  custom;

  String get label => switch (this) {
        EventSortOrder.soonestFirst => 'Soonest first',
        EventSortOrder.longestSince => 'Longest since',
        EventSortOrder.recentlyReset => 'Recently reset',
        EventSortOrder.alphabetical => 'Alphabetical',
        EventSortOrder.custom => 'Custom order',
      };
}

enum EventFilter { all, until, since, archived }

enum WeekendPreset {
  satSun([DateTime.saturday, DateTime.sunday], 'Sat / Sun'),
  friSat([DateTime.friday, DateTime.saturday], 'Fri / Sat'),
  sunOnly([DateTime.sunday], 'Sun only');

  const WeekendPreset(this.weekdays, this.label);
  final List<int> weekdays;
  final String label;
}
