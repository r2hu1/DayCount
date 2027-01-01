import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../database/app_database.dart';
import '../date_math/date_math_engine.dart';
import '../models/enums.dart';
import '../models/local_date.dart';

class ReminderScheduleEntry {
  const ReminderScheduleEntry({
    required this.notificationId,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.payload,
  });

  final int notificationId;
  final String title;
  final String body;
  final tz.TZDateTime scheduledAt;
  final String payload;
}

class LocalReminderScheduler {
  LocalReminderScheduler() : _plugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  void Function(String payload)? onTapPayload;

  static const remindersChannelId = 'daycount_reminders';
  static const remindersChannelName = 'Reminders';
  static const countdownChannelId = 'daycount_countdown';
  static const countdownChannelName = 'Final countdown';

  Future<void> initialize({void Function(String payload)? onTap}) async {
    onTapPayload = onTap;
    if (_initialized) return;

    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Fallback to UTC if device timezone lookup fails in tests/emulators.
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload != null && payload.isNotEmpty) {
          onTapPayload?.call(payload);
        }
      },
    );

    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          remindersChannelId,
          remindersChannelName,
          description: 'Opt-in reminders for your DayCount dates.',
          importance: Importance.defaultImportance,
        ),
      );
      await androidPlugin.createNotificationChannel(
        const AndroidNotificationChannel(
          countdownChannelId,
          countdownChannelName,
          description: 'Silent ongoing countdown for final hours.',
          importance: Importance.low,
          playSound: false,
        ),
      );
    }

    _initialized = true;
  }

  Future<bool> requestNotificationPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return true;
    return (await androidPlugin.requestNotificationsPermission()) ?? false;
  }

  Future<bool> canScheduleExactAlarms() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return true;
    return (await androidPlugin.canScheduleExactNotifications()) ?? false;
  }

  Future<void> requestExactAlarmsPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestExactAlarmsPermission();
  }

  /// Pure helper for computing upcoming reminder instants (unit-testable).
  static List<ReminderScheduleEntry> computeEntriesForEvent({
    required DayEvent event,
    required tz.TZDateTime now,
    required Feb29Rule feb29Rule,
  }) {
    if (event.deletedAt != null || event.isArchived) return const [];
    final offsets = AppDatabase.parseReminderOffsets(event.reminderOffsets);
    if (offsets.isEmpty) return const [];

    final target = LocalDate.parse(event.targetDate);
    final entries = <ReminderScheduleEntry>[];

    if (event.mode == EventMode.until) {
      final occurrence = event.repeatFrequency == RepeatFrequency.none
          ? target
          : DateMathEngine.nextOccurrence(
              anchorDate: target,
              today: LocalDate(now.year, now.month, now.day),
              frequency: event.repeatFrequency,
              customRepeatInterval: event.customRepeatInterval,
              feb29Rule: feb29Rule,
            );

      for (final offsetDays in offsets) {
        final fireDate = occurrence.addDays(-offsetDays);
        final fireAt = tz.TZDateTime(
          now.location,
          fireDate.year,
          fireDate.month,
          fireDate.day,
          event.reminderHour,
          event.reminderMinute,
        );
        if (fireAt.isAfter(now)) {
          final body = offsetDays == 0
              ? 'Today is the day.'
              : offsetDays == 1
                  ? 'Tomorrow — 1 day left.'
                  : '$offsetDays days left.';
          entries.add(
            ReminderScheduleEntry(
              notificationId: _stableId(event.id, offsetDays),
              title: event.title,
              body: body,
              scheduledAt: fireAt,
              payload: 'daycount://event/${event.id}',
            ),
          );
        }
      }
    } else if (event.sinceFlavor == SinceFlavor.maintenance &&
        event.usualGapDays != null &&
        event.usualGapDays! > 0) {
      // Negative/zero offsets for maintenance: 0 = when due at gap, -3 = 3 days overdue
      for (final offsetDays in offsets) {
        final fireDate = target.addDays(event.usualGapDays! - offsetDays);
        final fireAt = tz.TZDateTime(
          now.location,
          fireDate.year,
          fireDate.month,
          fireDate.day,
          event.reminderHour,
          event.reminderMinute,
        );
        if (fireAt.isAfter(now)) {
          final body = offsetDays == 0
              ? 'Usual gap of ${event.usualGapDays} days reached.'
              : '${offsetDays.abs()} days past usual gap.';
          entries.add(
            ReminderScheduleEntry(
              notificationId: _stableId(event.id, offsetDays),
              title: event.title,
              body: body,
              scheduledAt: fireAt,
              payload: 'daycount://event/${event.id}',
            ),
          );
        }
      }
    }

    return entries;
  }

  Future<void> rescheduleAll(
    List<DayEvent> events, {
    required Feb29Rule feb29Rule,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
      final exactAllowed = await canScheduleExactAlarms();
      final scheduleMode = exactAllowed
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;
      final now = tz.TZDateTime.now(tz.local);

      for (final event in events) {
        final entries = computeEntriesForEvent(
          event: event,
          now: now,
          feb29Rule: feb29Rule,
        );
        for (final entry in entries) {
          await _plugin.zonedSchedule(
            id: entry.notificationId,
            title: entry.title,
            body: entry.body,
            scheduledDate: entry.scheduledAt,
            notificationDetails: const NotificationDetails(
              android: AndroidNotificationDetails(
                remindersChannelId,
                remindersChannelName,
                importance: Importance.defaultImportance,
                priority: Priority.defaultPriority,
              ),
            ),
            androidScheduleMode: scheduleMode,
            payload: entry.payload,
          );
        }
      }
    } catch (e) {
      debugPrint('DayCount reminder reschedule failed: $e');
    }
  }

  static int _stableId(String eventId, int offsetDays) {
    final hash = eventId.hashCode ^ (offsetDays * 9973);
    return hash & 0x7FFFFFFF;
  }
}
