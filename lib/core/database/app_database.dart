import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../models/enums.dart';
import '../models/presets.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [EventCategories, DayEvents, ResetLogs, CheckIns, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultCategories();
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(checkIns);
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          if (details.wasCreated) {
            await _seedDefaultCategories();
          }
        },
      );

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'daycount_db');
  }

  Future<void> _seedDefaultCategories() async {
    for (final cat in kDefaultCategories) {
      await into(eventCategories).insertOnConflictUpdate(
        EventCategoriesCompanion.insert(
          id: cat.id,
          name: cat.name,
          colorKey: cat.colorKey,
          icon: cat.icon,
          sortOrder: Value(cat.sortOrder),
        ),
      );
    }
  }

  // ---- Events ----

  Stream<List<DayEvent>> watchActiveEvents() {
    return (select(dayEvents)
          ..where((t) => t.deletedAt.isNull() & t.isArchived.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Stream<List<DayEvent>> watchAllNonDeletedEvents() {
    return (select(dayEvents)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Stream<List<DayEvent>> watchDeletedEvents() {
    return (select(dayEvents)
          ..where((t) => t.deletedAt.isNotNull())
          ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
        .watch();
  }

  Future<List<DayEvent>> getAllEventsIncludingDeleted() {
    return select(dayEvents).get();
  }

  Future<List<DayEvent>> getAllNonDeletedEvents() {
    return (select(dayEvents)..where((t) => t.deletedAt.isNull())).get();
  }

  Future<DayEvent?> getEventById(String id) {
    return (select(dayEvents)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Stream<DayEvent?> watchEventById(String id) {
    return (select(dayEvents)..where((t) => t.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<void> upsertEvent(DayEventsCompanion entry) {
    return into(dayEvents).insertOnConflictUpdate(entry);
  }

  /// Partial update by ID (avoids NOT NULL failures from INSERT ON CONFLICT).
  Future<void> updateEventFields(String id, DayEventsCompanion fields) {
    return (update(dayEvents)..where((t) => t.id.equals(id))).write(fields);
  }

  /// Sets pin state for [id]. When pinning, unpins every other event atomically.
  Future<void> setPinnedEvent(String id, bool pinned, int nowMs) async {
    await transaction(() async {
      if (pinned) {
        await update(dayEvents).write(
          DayEventsCompanion(
            isPinned: const Value(false),
            updatedAt: Value(nowMs),
          ),
        );
      }
      await (update(dayEvents)..where((t) => t.id.equals(id))).write(
        DayEventsCompanion(
          isPinned: Value(pinned),
          updatedAt: Value(nowMs),
        ),
      );
    });
  }

  Future<void> softDeleteEvent(String id, int nowMs) {
    return (update(dayEvents)..where((t) => t.id.equals(id))).write(
      DayEventsCompanion(
        deletedAt: Value(nowMs),
        updatedAt: Value(nowMs),
        isPinned: const Value(false),
      ),
    );
  }

  Future<void> restoreEvent(String id, int nowMs) {
    return (update(dayEvents)..where((t) => t.id.equals(id))).write(
      DayEventsCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(nowMs),
      ),
    );
  }

  Future<void> permanentlyDeleteEvent(String id) {
    return (delete(dayEvents)..where((t) => t.id.equals(id))).go();
  }

  /// Purges items soft-deleted more than 30 days ago.
  Future<int> purgeExpiredDeletedEvents(int nowMs) {
    const thirtyDaysMs = 30 * 24 * 60 * 60 * 1000;
    final cutoff = nowMs - thirtyDaysMs;
    return (delete(dayEvents)
          ..where((t) => t.deletedAt.isNotNull() & t.deletedAt.isSmallerThanValue(cutoff)))
        .go();
  }

  Future<void> updateEventSortOrders(List<String> orderedIds, int nowMs) async {
    await transaction(() async {
      for (var i = 0; i < orderedIds.length; i++) {
        await (update(dayEvents)..where((t) => t.id.equals(orderedIds[i])))
            .write(
          DayEventsCompanion(
            sortOrder: Value(i),
            updatedAt: Value(nowMs),
          ),
        );
      }
    });
  }

  // ---- Check-ins ----

  Stream<List<CheckIn>> watchCheckInsForEvent(String eventId) {
    return (select(checkIns)
          ..where((t) => t.eventId.equals(eventId))
          ..orderBy([(t) => OrderingTerm.desc(t.date)]))
        .watch();
  }

  Future<void> upsertCheckIn({
    required String eventId,
    required String dateIso,
    required int createdAtMs,
    bool backfilled = false,
  }) {
    return into(checkIns).insertOnConflictUpdate(
      CheckInsCompanion.insert(
        eventId: eventId,
        date: dateIso,
        createdAt: createdAtMs,
        backfilled: Value(backfilled),
      ),
    );
  }

  Future<void> deleteCheckIn(String eventId, String dateIso) {
    return (delete(checkIns)
          ..where((t) => t.eventId.equals(eventId) & t.date.equals(dateIso)))
        .go();
  }

  // ---- Reset Logs ----

  Stream<List<ResetLog>> watchResetLogsForEvent(String eventId) {
    return (select(resetLogs)
          ..where((t) => t.eventId.equals(eventId))
          ..orderBy([(t) => OrderingTerm.desc(t.resetLocalDate)]))
        .watch();
  }

  Future<List<ResetLog>> getResetLogsForEvent(String eventId) {
    return (select(resetLogs)
          ..where((t) => t.eventId.equals(eventId))
          ..orderBy([(t) => OrderingTerm.desc(t.resetLocalDate)]))
        .get();
  }

  Future<List<ResetLog>> getAllResetLogs() {
    return (select(resetLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.resetAt)]))
        .get();
  }

  Stream<List<ResetLog>> watchAllResetLogs() {
    return (select(resetLogs)
          ..orderBy([(t) => OrderingTerm.desc(t.resetAt)]))
        .watch();
  }

  Future<void> upsertResetLog(ResetLogsCompanion entry) {
    return into(resetLogs).insertOnConflictUpdate(entry);
  }

  Future<void> deleteResetLog(String id) {
    return (delete(resetLogs)..where((t) => t.id.equals(id))).go();
  }

  // ---- Categories ----

  Stream<List<EventCategory>> watchCategories() {
    return (select(eventCategories)
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .watch();
  }

  Future<List<EventCategory>> getAllCategories() {
    return (select(eventCategories)
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  Future<void> upsertCategory(EventCategoriesCompanion entry) {
    return into(eventCategories).insertOnConflictUpdate(entry);
  }

  /// Reassigns events to uncategorized before deleting the category.
  Future<void> deleteCategory(String categoryId) async {
    await transaction(() async {
      await (update(dayEvents)..where((t) => t.categoryId.equals(categoryId)))
          .write(const DayEventsCompanion(categoryId: Value(null)));
      await (delete(eventCategories)..where((t) => t.id.equals(categoryId)))
          .go();
    });
  }

  // ---- Settings ----

  Stream<Map<String, String>> watchAllSettings() {
    return select(settings).watch().map(
          (rows) => {for (final r in rows) r.key: r.value},
        );
  }

  Future<Map<String, String>> getAllSettings() async {
    final rows = await select(settings).get();
    return {for (final r in rows) r.key: r.value};
  }

  Future<String?> getSetting(String key) async {
    final row = await (select(settings)..where((t) => t.key.equals(key)))
        .getSingleOrNull();
    return row?.value;
  }

  Future<void> setSetting(String key, String value) {
    return into(settings).insertOnConflictUpdate(
      SettingsCompanion.insert(key: key, value: value),
    );
  }

  Future<void> clearAllUserData() async {
    await transaction(() async {
      await delete(resetLogs).go();
      await delete(dayEvents).go();
      await delete(eventCategories).go();
      await delete(settings).go();
      await _seedDefaultCategories();
    });
  }

  static List<int> parseReminderOffsets(String jsonStr) {
    try {
      final decoded = jsonDecode(jsonStr);
      if (decoded is List) {
        return decoded.whereType<num>().map((e) => e.toInt()).toList();
      }
      return const [];
    } catch (_) {
      return const [];
    }
  }
}
