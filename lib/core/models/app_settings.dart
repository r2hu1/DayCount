import 'package:flutter/foundation.dart';
import 'enums.dart';

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.useTrueBlack = false,
    this.useDynamicColor = false,
    this.appAccentKey = 'ink',
    this.cardStyle = CardStyle.minimal,
    this.defaultDisplayUnit = DisplayUnit.days,
    this.weekendPreset = WeekendPreset.satSun,
    this.feb29Rule = Feb29Rule.feb28,
    this.isGridLayout = false,
    this.sortOrder = EventSortOrder.soonestFirst,
    this.onboardingCompleted = false,
    this.widgetBannerDismissed = false,
    this.exactAlarmBannerDismissed = false,
    this.lastWidgetRefreshDate,
    this.distinctOpenDays = 0,
    this.lastOpenDate,
    this.lastReviewPromptAt,
    this.defaultReminderHour = 9,
    this.defaultReminderMinute = 0,
  });

  final AppThemeMode themeMode;
  final bool useTrueBlack;
  final bool useDynamicColor;
  final String appAccentKey;
  final CardStyle cardStyle;
  final DisplayUnit defaultDisplayUnit;
  final WeekendPreset weekendPreset;
  final Feb29Rule feb29Rule;
  final bool isGridLayout;
  final EventSortOrder sortOrder;
  final bool onboardingCompleted;
  final bool widgetBannerDismissed;
  final bool exactAlarmBannerDismissed;
  final String? lastWidgetRefreshDate;
  final int distinctOpenDays;
  final String? lastOpenDate;
  final int? lastReviewPromptAt;
  final int defaultReminderHour;
  final int defaultReminderMinute;

  AppSettings copyWith({
    AppThemeMode? themeMode,
    bool? useTrueBlack,
    bool? useDynamicColor,
    String? appAccentKey,
    CardStyle? cardStyle,
    DisplayUnit? defaultDisplayUnit,
    WeekendPreset? weekendPreset,
    Feb29Rule? feb29Rule,
    bool? isGridLayout,
    EventSortOrder? sortOrder,
    bool? onboardingCompleted,
    bool? widgetBannerDismissed,
    bool? exactAlarmBannerDismissed,
    String? lastWidgetRefreshDate,
    int? distinctOpenDays,
    String? lastOpenDate,
    int? lastReviewPromptAt,
    int? defaultReminderHour,
    int? defaultReminderMinute,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      useTrueBlack: useTrueBlack ?? this.useTrueBlack,
      useDynamicColor: useDynamicColor ?? this.useDynamicColor,
      appAccentKey: appAccentKey ?? this.appAccentKey,
      cardStyle: cardStyle ?? this.cardStyle,
      defaultDisplayUnit: defaultDisplayUnit ?? this.defaultDisplayUnit,
      weekendPreset: weekendPreset ?? this.weekendPreset,
      feb29Rule: feb29Rule ?? this.feb29Rule,
      isGridLayout: isGridLayout ?? this.isGridLayout,
      sortOrder: sortOrder ?? this.sortOrder,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      widgetBannerDismissed:
          widgetBannerDismissed ?? this.widgetBannerDismissed,
      exactAlarmBannerDismissed:
          exactAlarmBannerDismissed ?? this.exactAlarmBannerDismissed,
      lastWidgetRefreshDate:
          lastWidgetRefreshDate ?? this.lastWidgetRefreshDate,
      distinctOpenDays: distinctOpenDays ?? this.distinctOpenDays,
      lastOpenDate: lastOpenDate ?? this.lastOpenDate,
      lastReviewPromptAt: lastReviewPromptAt ?? this.lastReviewPromptAt,
      defaultReminderHour: defaultReminderHour ?? this.defaultReminderHour,
      defaultReminderMinute:
          defaultReminderMinute ?? this.defaultReminderMinute,
    );
  }
}
