import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:uuid/uuid.dart';

import '../core/database/app_database.dart';
import '../core/design_system/card_appearance.dart';
import '../core/models/app_settings.dart';
import '../core/models/enums.dart';
import '../core/models/local_date.dart';
import '../core/notifications/local_reminder_scheduler.dart';
import '../core/widgets_bridge/widget_sync_service.dart';

const kUuid = Uuid();

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final reminderSchedulerProvider = Provider<LocalReminderScheduler>((ref) {
  return LocalReminderScheduler();
});

final settingsRawProvider = StreamProvider<Map<String, String>>((ref) {
  return ref.watch(databaseProvider).watchAllSettings();
});

final appSettingsProvider = Provider<AppSettings>((ref) {
  final raw = ref.watch(settingsRawProvider).value ?? const <String, String>{};
  return _decodeSettings(raw);
});

final categoriesProvider = StreamProvider<List<EventCategory>>((ref) {
  return ref.watch(databaseProvider).watchCategories();
});

final allEventsProvider = StreamProvider<List<DayEvent>>((ref) {
  return ref.watch(databaseProvider).watchAllNonDeletedEvents();
});

final deletedEventsProvider = StreamProvider<List<DayEvent>>((ref) {
  return ref.watch(databaseProvider).watchDeletedEvents();
});

final allResetLogsProvider = StreamProvider<List<ResetLog>>((ref) {
  return ref.watch(databaseProvider).watchAllResetLogs();
});

final eventByIdProvider =
    StreamProvider.family<DayEvent?, String>((ref, id) {
  return ref.watch(databaseProvider).watchEventById(id);
});

final resetLogsForEventProvider =
    StreamProvider.family<List<ResetLog>, String>((ref, eventId) {
  return ref.watch(databaseProvider).watchResetLogsForEvent(eventId);
});

final checkInsForEventProvider =
    StreamProvider.family<List<CheckIn>, String>((ref, eventId) {
  return ref.watch(databaseProvider).watchCheckInsForEvent(eventId);
});

AppSettings _decodeSettings(Map<String, String> m) {
  T enumOr<T extends Enum>(List<T> values, String? raw, T fallback) {
    if (raw == null) return fallback;
    for (final v in values) {
      if (v.name == raw) return v;
    }
    return fallback;
  }

  return AppSettings(
    themeMode: enumOr(AppThemeMode.values, m['themeMode'], AppThemeMode.light),
    useTrueBlack: m['useTrueBlack'] == 'true',
    useDynamicColor: m['useDynamicColor'] == 'true',
    appAccentKey: m['appAccentKey'] ?? 'ink',
    cardStyle: enumOr(CardStyle.values, m['cardStyle'], CardStyle.minimal),
    defaultDisplayUnit: enumOr(
      DisplayUnit.values,
      m['defaultDisplayUnit'],
      DisplayUnit.days,
    ),
    weekendPreset: enumOr(
      WeekendPreset.values,
      m['weekendPreset'],
      WeekendPreset.satSun,
    ),
    feb29Rule: enumOr(Feb29Rule.values, m['feb29Rule'], Feb29Rule.feb28),
    isGridLayout: m['isGridLayout'] != 'false',
    sortOrder: enumOr(
      EventSortOrder.values,
      m['sortOrder'],
      EventSortOrder.soonestFirst,
    ),
    onboardingCompleted: m['onboardingCompleted'] == 'true',
    widgetBannerDismissed: m['widgetBannerDismissed'] == 'true',
    exactAlarmBannerDismissed: m['exactAlarmBannerDismissed'] == 'true',
    lastWidgetRefreshDate: m['lastWidgetRefreshDate'],
    distinctOpenDays: int.tryParse(m['distinctOpenDays'] ?? '') ?? 0,
    lastOpenDate: m['lastOpenDate'],
    lastReviewPromptAt: int.tryParse(m['lastReviewPromptAt'] ?? ''),
    defaultReminderHour: int.tryParse(m['defaultReminderHour'] ?? '') ?? 9,
    defaultReminderMinute: int.tryParse(m['defaultReminderMinute'] ?? '') ?? 0,
  );
}

class DayCountActions {
  DayCountActions(this.ref);
  final Ref ref;

  AppDatabase get _db => ref.read(databaseProvider);

  Future<void> syncSideEffects() async {
    final events = await _db.getAllNonDeletedEvents();
    final raw = await _db.getAllSettings();
    final settings = _decodeSettings(raw);
    final appearances = <String, CardAppearance>{};
    raw.forEach((key, value) {
      if (key.startsWith('card_appearance_')) {
        final eventId = key.substring('card_appearance_'.length);
        final app = CardAppearance.fromJsonString(value);
        if (!app.isNone) appearances[eventId] = app;
      }
    });
    await WidgetSyncService.syncSnapshot(
      events: events,
      settings: settings,
      appearances: appearances,
    );
    await ref.read(reminderSchedulerProvider).rescheduleAll(
          events,
          feb29Rule: settings.feb29Rule,
        );
  }

  Future<void> setSetting(String key, String value) async {
    await _db.setSetting(key, value);
    if (key == 'themeMode' ||
        key == 'useDynamicColor' ||
        key == 'feb29Rule' ||
        key == 'weekendPreset' ||
        key.startsWith('card_appearance_')) {
      await syncSideEffects();
    }
  }

  Future<void> recordAppOpen() async {
    final now = DateTime.now();
    final todayStr = LocalDate.fromDateTime(now).toIsoString();
    await _db.purgeExpiredDeletedEvents(now.millisecondsSinceEpoch);
    final settings = _decodeSettings(await _db.getAllSettings());
    if (settings.lastOpenDate != todayStr) {
      await _db.setSetting('lastOpenDate', todayStr);
      await _db.setSetting(
        'distinctOpenDays',
        (settings.distinctOpenDays + 1).toString(),
      );
    }
    await syncSideEffects();
  }

  Future<void> maybePromptInAppReview() async {
    try {
      final settings = _decodeSettings(await _db.getAllSettings());
      final events = await _db.getAllNonDeletedEvents();
      if (events.length < 3 || settings.distinctOpenDays < 3) return;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      const days120Ms = 120 * 24 * 60 * 60 * 1000;
      if (settings.lastReviewPromptAt != null &&
          nowMs - settings.lastReviewPromptAt! < days120Ms) {
        return;
      }
      final review = InAppReview.instance;
      if (await review.isAvailable()) {
        await _db.setSetting('lastReviewPromptAt', nowMs.toString());
        await review.requestReview();
      }
    } catch (_) {
      // Never disturb user flow if review API isn't available.
    }
  }

  Future<void> upsertEvent(DayEventsCompanion entry) async {
    await _db.upsertEvent(entry);
    await syncSideEffects();
  }

  Future<void> updateEventFields(String id, DayEventsCompanion fields) async {
    await _db.updateEventFields(id, fields);
    await syncSideEffects();
  }

  Future<void> setPinnedEvent(String id, bool pinned) async {
    await _db.setPinnedEvent(id, pinned, DateTime.now().millisecondsSinceEpoch);
    await syncSideEffects();
  }

  Future<void> softDeleteEvent(String id) async {
    await _db.softDeleteEvent(id, DateTime.now().millisecondsSinceEpoch);
    await syncSideEffects();
  }

  Future<void> restoreEvent(String id) async {
    await _db.restoreEvent(id, DateTime.now().millisecondsSinceEpoch);
    await syncSideEffects();
  }

  Future<void> permanentlyDeleteEvent(String id) async {
    await _db.permanentlyDeleteEvent(id);
    await syncSideEffects();
  }

  Future<void> seedExampleEvents() async {
    final now = DateTime.now();
    final today = LocalDate.fromDateTime(now);
    final nowMs = now.millisecondsSinceEpoch;

    await _db.upsertEvent(
      DayEventsCompanion.insert(
        id: kUuid.v4(),
        title: 'Weekend Getaway',
        mode: EventMode.until,
        targetDate: today.addDays(14).toIsoString(),
        startDate: Value(today.toIsoString()),
        icon: 'plane',
        colorKey: 'ocean',
        categoryId: const Value('cat-travel'),
        isPinned: const Value(true),
        createdAt: nowMs,
        updatedAt: nowMs,
      ),
    );

    await _db.upsertEvent(
      DayEventsCompanion.insert(
        id: kUuid.v4(),
        title: 'Started Using DayCount',
        mode: EventMode.since,
        targetDate: today.toIsoString(),
        icon: 'sparkles',
        colorKey: 'emerald',
        categoryId: const Value('cat-personal'),
        createdAt: nowMs,
        updatedAt: nowMs,
      ),
    );

    await _db.setSetting('onboardingCompleted', 'true');
    await syncSideEffects();
  }
}

final dayCountActionsProvider = Provider<DayCountActions>((ref) {
  return DayCountActions(ref);
});
