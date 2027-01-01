import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

class AppIconChoice {
  const AppIconChoice({
    required this.key,
    required this.label,
    required this.data,
  });

  final String key;
  final String label;
  final IconData data;
}

/// Curated set of crisp Lucide stroke icons used throughout DayCount.
/// Stored in SQLite/JSON as stable string keys (never emojis).
const kAppIconChoices = <AppIconChoice>[
  AppIconChoice(key: 'calendar', label: 'Calendar', data: LucideIcons.calendar),
  AppIconChoice(key: 'plane', label: 'Trip', data: LucideIcons.plane),
  AppIconChoice(key: 'book_open', label: 'Study', data: LucideIcons.bookOpen),
  AppIconChoice(key: 'graduation_cap', label: 'Exam', data: LucideIcons.graduationCap),
  AppIconChoice(key: 'cake', label: 'Birthday', data: LucideIcons.cake),
  AppIconChoice(key: 'heart', label: 'Anniversary', data: LucideIcons.heart),
  AppIconChoice(key: 'briefcase', label: 'Work', data: LucideIcons.briefcase),
  AppIconChoice(key: 'sprout', label: 'Habit', data: LucideIcons.sprout),
  AppIconChoice(key: 'wrench', label: 'Maintenance', data: LucideIcons.wrench),
  AppIconChoice(key: 'car', label: 'Vehicle', data: LucideIcons.car),
  AppIconChoice(key: 'receipt', label: 'Bill', data: LucideIcons.receipt),
  AppIconChoice(key: 'home', label: 'Home', data: LucideIcons.home),
  AppIconChoice(key: 'music', label: 'Event', data: LucideIcons.music),
  AppIconChoice(key: 'dumbbell', label: 'Fitness', data: LucideIcons.dumbbell),
  AppIconChoice(key: 'coffee', label: 'Coffee', data: LucideIcons.coffee),
  AppIconChoice(key: 'droplets', label: 'Water', data: LucideIcons.droplets),
  AppIconChoice(key: 'rocket', label: 'Launch', data: LucideIcons.rocket),
  AppIconChoice(key: 'target', label: 'Goal', data: LucideIcons.target),
  AppIconChoice(key: 'trophy', label: 'Milestone', data: LucideIcons.trophy),
  AppIconChoice(key: 'sparkles', label: 'Personal', data: LucideIcons.sparkles),
  AppIconChoice(key: 'flag', label: 'Deadline', data: LucideIcons.flag),
  AppIconChoice(key: 'clock', label: 'Timer', data: LucideIcons.clock),
  AppIconChoice(key: 'sun', label: 'Season', data: LucideIcons.sun),
  AppIconChoice(key: 'tag', label: 'Tag', data: LucideIcons.tag),
];

final Map<String, IconData> _iconMap = {
  for (final c in kAppIconChoices) c.key: c.data,
};

/// Resolves an icon key (or legacy emoji string) to a clean Lucide [IconData].
IconData appIconData(String key) {
  return _iconMap[key] ??
      switch (key) {
        '✈️' => LucideIcons.plane,
        '📚' => LucideIcons.bookOpen,
        '🎓' => LucideIcons.graduationCap,
        '🎂' => LucideIcons.cake,
        '💛' || '❤️' => LucideIcons.heart,
        '💼' => LucideIcons.briefcase,
        '🌱' => LucideIcons.sprout,
        '🔧' => LucideIcons.wrench,
        '🧾' => LucideIcons.receipt,
        '🏠' => LucideIcons.home,
        '🎵' => LucideIcons.music,
        '🏃' => LucideIcons.dumbbell,
        '☕' => LucideIcons.coffee,
        '💧' => LucideIcons.droplets,
        '🚀' => LucideIcons.rocket,
        '🎯' => LucideIcons.target,
        '✨' || '🎉' => LucideIcons.sparkles,
        '🏷️' => LucideIcons.tag,
        _ => LucideIcons.calendar,
      };
}

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.iconKey, {
    super.key,
    this.size = 20,
    this.color,
  });

  final String iconKey;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Icon(
      appIconData(iconKey),
      size: size,
      color: color,
    );
  }
}
