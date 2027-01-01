import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import '../database/app_database.dart';
import '../date_math/date_math_engine.dart';
import '../models/app_settings.dart';
import '../models/local_date.dart';

/// Writes a compact JSON snapshot via `home_widget` for native Jetpack Glance widgets
/// and triggers immediate widget updates.
class WidgetSyncService {
  static const snapshotKey = 'daycount_snapshot_v1';
  static const lastRefreshDateKey = 'daycount_last_refresh_date';
  static const glanceProviderName = 'com.voyzer.daycount.widgets.DayCountWidgetReceiver';

  static Future<void> syncSnapshot({
    required List<DayEvent> events,
    required AppSettings settings,
    DateTime? nowOverride,
  }) async {
    try {
      final now = nowOverride ?? DateTime.now();
      final today = LocalDate.fromDateTime(now);
      final active = events
          .where((e) => e.deletedAt == null && !e.isArchived)
          .toList();

      final items = active.map((e) {
        final target = LocalDate.parse(e.targetDate);
        final start = e.startDate != null ? LocalDate.parse(e.startDate!) : null;
        final result = DateMathEngine.evaluate(
          now: now,
          mode: e.mode,
          sinceFlavor: e.sinceFlavor,
          targetDate: target,
          startDate: start,
          usualGapDays: e.usualGapDays,
          repeatFrequency: e.repeatFrequency,
          customRepeatInterval: e.customRepeatInterval,
          pastBehavior: e.pastBehavior,
          feb29Rule: settings.feb29Rule,
          weekendWeekdays: settings.weekendPreset.weekdays,
          includesTime: e.includesTime,
          targetMinutes: e.targetMinutes,
        );
        final formatted = DateMathEngine.formatCount(result, e.displayUnit);

        return {
          'id': e.id,
          'title': e.title,
          'icon': e.icon,
          'colorKey': e.colorKey,
          'mode': e.mode.name,
          'effectiveMode': result.effectiveMode.name,
          'sinceFlavor': e.sinceFlavor.name,
          'targetDate': e.targetDate,
          'resolvedDate': result.resolvedDate.toIsoString(),
          'signedDaysDelta': result.signedDaysDelta,
          'absDays': result.absDays,
          'primaryText': formatted.primary,
          'unitLabel': formatted.unitLabel,
          'displayUnit': e.displayUnit.name,
          'progress': result.progress,
          'isPinned': e.isPinned,
          'categoryId': e.categoryId,
          'repeatFrequency': e.repeatFrequency.name,
          'usualGapDays': e.usualGapDays,
          'feb29Rule': settings.feb29Rule.name,
        };
      }).toList();

      final snapshot = {
        'computedForDate': today.toIsoString(),
        'updatedAt': now.millisecondsSinceEpoch,
        'themeMode': settings.themeMode.name,
        'useDynamicColor': settings.useDynamicColor,
        'events': items,
      };

      await HomeWidget.saveWidgetData<String>(snapshotKey, jsonEncode(snapshot));
      await HomeWidget.saveWidgetData<String>(
        lastRefreshDateKey,
        today.toIsoString(),
      );
      await HomeWidget.updateWidget(
        qualifiedAndroidName: glanceProviderName,
      );
    } catch (e) {
      debugPrint('WidgetSyncService.syncSnapshot failed: $e');
    }
  }

  static Future<bool> isPinWidgetSupported() async {
    try {
      return (await HomeWidget.isRequestPinWidgetSupported()) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestPinWidget() async {
    try {
      await HomeWidget.requestPinWidget(
        qualifiedAndroidName: glanceProviderName,
      );
    } catch (e) {
      debugPrint('WidgetSyncService.requestPinWidget failed: $e');
    }
  }
}
