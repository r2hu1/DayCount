import 'enums.dart';

class EventPreset {
  const EventPreset({
    required this.id,
    required this.label,
    required this.suggestedTitle,
    required this.icon,
    required this.colorKey,
    required this.mode,
    this.sinceFlavor = SinceFlavor.milestone,
    this.repeatFrequency = RepeatFrequency.none,
    this.defaultDaysOffset = 14,
    this.usualGapDays,
    this.categoryId,
  });

  final String id;
  final String label;
  final String suggestedTitle;
  final String icon;
  final String colorKey;
  final EventMode mode;
  final SinceFlavor sinceFlavor;
  final RepeatFrequency repeatFrequency;
  final int defaultDaysOffset;
  final int? usualGapDays;
  final String? categoryId;
}

const kEventPresets = <EventPreset>[
  EventPreset(
    id: 'exam',
    label: 'Exam',
    suggestedTitle: 'Final Exam',
    icon: 'graduation_cap',
    colorKey: 'mint',
    mode: EventMode.until,
    defaultDaysOffset: 30,
    categoryId: 'cat-exams',
  ),
  EventPreset(
    id: 'trip',
    label: 'Trip',
    suggestedTitle: 'Trip',
    icon: 'plane',
    colorKey: 'lavender',
    mode: EventMode.until,
    defaultDaysOffset: 21,
    categoryId: 'cat-travel',
  ),
  EventPreset(
    id: 'birthday',
    label: 'Birthday',
    suggestedTitle: 'Birthday',
    icon: 'cake',
    colorKey: 'yellow',
    mode: EventMode.until,
    repeatFrequency: RepeatFrequency.yearly,
    defaultDaysOffset: 45,
    categoryId: 'cat-birthdays',
  ),
  EventPreset(
    id: 'anniversary',
    label: 'Anniversary',
    suggestedTitle: 'Anniversary',
    icon: 'heart',
    colorKey: 'blush',
    mode: EventMode.until,
    repeatFrequency: RepeatFrequency.yearly,
    defaultDaysOffset: 60,
    categoryId: 'cat-personal',
  ),
  EventPreset(
    id: 'job_started',
    label: 'Job Started',
    suggestedTitle: 'Started New Job',
    icon: 'briefcase',
    colorKey: 'lilac',
    mode: EventMode.since,
    sinceFlavor: SinceFlavor.milestone,
    defaultDaysOffset: -30,
    categoryId: 'cat-work',
  ),
  EventPreset(
    id: 'quit_habit',
    label: 'Quit Habit',
    suggestedTitle: 'Quit Habit',
    icon: 'sprout',
    colorKey: 'sage',
    mode: EventMode.since,
    sinceFlavor: SinceFlavor.quitHabit,
    defaultDaysOffset: 0,
    categoryId: 'cat-habits',
  ),
  EventPreset(
    id: 'bike_service',
    label: 'Bike / Car Service',
    suggestedTitle: 'Serviced Bike',
    icon: 'wrench',
    colorKey: 'mint',
    mode: EventMode.since,
    sinceFlavor: SinceFlavor.maintenance,
    defaultDaysOffset: -42,
    usualGapDays: 90,
    categoryId: 'cat-maintenance',
  ),
  EventPreset(
    id: 'bill_due',
    label: 'Bill Due',
    suggestedTitle: 'Bill Due',
    icon: 'receipt',
    colorKey: 'blush',
    mode: EventMode.until,
    repeatFrequency: RepeatFrequency.monthly,
    defaultDaysOffset: 7,
    categoryId: 'cat-personal',
  ),
  EventPreset(
    id: 'custom',
    label: 'Custom',
    suggestedTitle: '',
    icon: 'calendar',
    colorKey: 'lavender',
    mode: EventMode.until,
    defaultDaysOffset: 7,
  ),
];

class DefaultCategorySeed {
  const DefaultCategorySeed({
    required this.id,
    required this.name,
    required this.colorKey,
    required this.icon,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final String colorKey;
  final String icon;
  final int sortOrder;
}

const kDefaultCategories = <DefaultCategorySeed>[
  DefaultCategorySeed(
    id: 'cat-personal',
    name: 'Personal',
    colorKey: 'ocean',
    icon: 'sparkles',
    sortOrder: 0,
  ),
  DefaultCategorySeed(
    id: 'cat-work',
    name: 'Work',
    colorKey: 'slate',
    icon: 'briefcase',
    sortOrder: 1,
  ),
  DefaultCategorySeed(
    id: 'cat-exams',
    name: 'Exams',
    colorKey: 'indigo',
    icon: 'book_open',
    sortOrder: 2,
  ),
  DefaultCategorySeed(
    id: 'cat-travel',
    name: 'Travel',
    colorKey: 'ocean',
    icon: 'plane',
    sortOrder: 3,
  ),
  DefaultCategorySeed(
    id: 'cat-habits',
    name: 'Habits',
    colorKey: 'emerald',
    icon: 'sprout',
    sortOrder: 4,
  ),
  DefaultCategorySeed(
    id: 'cat-maintenance',
    name: 'Maintenance',
    colorKey: 'amber',
    icon: 'wrench',
    sortOrder: 5,
  ),
  DefaultCategorySeed(
    id: 'cat-birthdays',
    name: 'Birthdays',
    colorKey: 'rose',
    icon: 'cake',
    sortOrder: 6,
  ),
];
