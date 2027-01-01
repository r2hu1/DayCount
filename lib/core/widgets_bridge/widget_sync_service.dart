import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

import '../database/app_database.dart';
import '../date_math/date_math_engine.dart';
import '../design_system/app_icons.dart';
import '../design_system/card_appearance.dart';
import '../models/app_settings.dart';
import '../models/local_date.dart';

enum WidgetSize {
  small('Small'),
  wide('Wide'),
  list('List');

  const WidgetSize(this.label);
  final String label;
}

enum WidgetStyle {
  minimal('Minimal'),
  pastel('Pastel'),
  bold('Bold'),
  list('List');

  const WidgetStyle(this.label);
  final String label;
}

enum WidgetAccent {
  auto('Auto'),
  mint('Mint'),
  lavender('Lavender'),
  yellow('Yellow'),
  peach('Peach'),
  rose('Rose'),
  lilac('Lilac'),
  sage('Sage'),
  sky('Sky'),
  mono('Mono');

  const WidgetAccent(this.label);
  final String label;
}

/// Writes a compact JSON snapshot via `home_widget` for native Jetpack Glance widgets
/// and triggers immediate updates across all widget styles.
class WidgetSyncService {
  static const snapshotKey = 'daycount_snapshot_v1';
  static const lastRefreshDateKey = 'daycount_last_refresh_date';
  static const _channel = MethodChannel('com.voyzer.daycount/system');

  static const glanceProviders = [
    'com.voyzer.daycount.widgets.DayCountWidgetReceiver',
    'com.voyzer.daycount.widgets.DayCountPastelWidgetReceiver',
    'com.voyzer.daycount.widgets.DayCountBoldWidgetReceiver',
    'com.voyzer.daycount.widgets.DayCountWideWidgetReceiver',
    'com.voyzer.daycount.widgets.DayCountWidePastelWidgetReceiver',
    'com.voyzer.daycount.widgets.DayCountWideBoldWidgetReceiver',
    'com.voyzer.daycount.widgets.DayCountListWidgetReceiver',
  ];

  static String providerForStyle(
    WidgetStyle style, {
    WidgetSize size = WidgetSize.small,
  }) {
    final isWide = size == WidgetSize.wide;
    return switch ((style, isWide)) {
      (WidgetStyle.list, _) => glanceProviders[6],
      (WidgetStyle.pastel, true) => glanceProviders[4],
      (WidgetStyle.bold, true) => glanceProviders[5],
      (WidgetStyle.minimal, true) => glanceProviders[3],
      (WidgetStyle.pastel, false) => glanceProviders[1],
      (WidgetStyle.bold, false) => glanceProviders[2],
      (WidgetStyle.minimal, false) => glanceProviders[0],
    };
  }

  static Future<void> syncSnapshot({
    required List<DayEvent> events,
    required AppSettings settings,
    Map<String, CardAppearance> appearances = const {},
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
          'iconCodePoint': appIconData(e.icon).codePoint,
          'colorKey': e.colorKey,
          'mode': e.mode.name,
          'effectiveMode': result.effectiveMode.name,
          'sinceFlavor': e.sinceFlavor.name,
          'targetDate': e.targetDate,
          'resolvedDate': result.resolvedDate.toIsoString(),
          'startDate': e.startDate,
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
      for (final provider in glanceProviders) {
        await HomeWidget.updateWidget(qualifiedAndroidName: provider);
      }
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

  static Future<bool> requestPinWidget({
    String? eventId,
    WidgetStyle style = WidgetStyle.minimal,
    WidgetSize size = WidgetSize.small,
    WidgetAccent accent = WidgetAccent.auto,
  }) async {
    try {
      final ok = await _channel.invokeMethod<bool>('pinWidget', {
        'eventId': eventId ?? '',
        'style': style.name,
        'size': size.name,
        'accent': accent.name,
      });
      return ok ?? false;
    } catch (e) {
      debugPrint('WidgetSyncService.pinWidget channel failed, falling back: $e');
      try {
        await HomeWidget.requestPinWidget(
          qualifiedAndroidName: providerForStyle(style, size: size),
        );
        return true;
      } catch (fallbackError) {
        debugPrint('WidgetSyncService.requestPinWidget failed: $fallbackError');
        return false;
      }
    }
  }
}
