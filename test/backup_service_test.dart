import 'package:daycount/core/backup/backup_service.dart';
import 'package:daycount/core/database/app_database.dart';
import 'package:daycount/core/models/enums.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('JSON backup round-trip preserves events and reset logs', () async {
    final nowMs = DateTime.utc(2027, 1, 1).millisecondsSinceEpoch;
    for (var i = 0; i < 5; i++) {
      await db.upsertEvent(
        DayEventsCompanion.insert(
          id: 'ev-$i',
          title: 'Event $i',
          mode: i.isEven ? EventMode.until : EventMode.since,
          targetDate: '2027-02-${(10 + i).toString().padLeft(2, '0')}',
          icon: '📅',
          colorKey: 'ocean',
          createdAt: nowMs,
          updatedAt: nowMs,
        ),
      );
    }
    await db.upsertResetLog(
      ResetLogsCompanion.insert(
        id: 'log-1',
        eventId: 'ev-1',
        resetAt: nowMs,
        resetLocalDate: '2027-01-01',
        previousStreakDays: 12,
        note: const Value('Serviced at 12,400 km — ₹850'),
      ),
    );

    final json = await BackupService.buildJsonBackup(db);
    await db.clearAllUserData();
    expect(await db.getAllEventsIncludingDeleted(), isEmpty);

    final preview = BackupService.parseAndValidate(json);
    expect(preview.eventCount, 5);
    expect(preview.resetLogCount, 1);

    await BackupService.applyImport(
      db: db,
      preview: preview,
      mode: ImportMode.replace,
    );

    final restoredEvents = await db.getAllEventsIncludingDeleted();
    final restoredLogs = await db.getAllResetLogs();
    expect(restoredEvents.length, 5);
    expect(restoredLogs.length, 1);
    expect(restoredLogs.first.note, 'Serviced at 12,400 km — ₹850');
  });

  test('Merge import keeps newer updatedAt and avoids duplicates', () async {
    await db.upsertEvent(
      DayEventsCompanion.insert(
        id: 'ev-same',
        title: 'Newer Local Title',
        mode: EventMode.until,
        targetDate: '2027-05-01',
        icon: '✈️',
        colorKey: 'ocean',
        createdAt: 1000,
        updatedAt: 5000,
      ),
    );

    const olderBackup = '''
    {
      "schemaVersion": 1,
      "categories": [],
      "events": [
        {
          "id": "ev-same",
          "title": "Older Backup Title",
          "mode": "until",
          "targetDate": "2027-05-01",
          "icon": "✈️",
          "colorKey": "ocean",
          "createdAt": 1000,
          "updatedAt": 2000
        }
      ],
      "resetLogs": [],
      "settings": {}
    }
    ''';

    final preview = BackupService.parseAndValidate(olderBackup);
    await BackupService.applyImport(
      db: db,
      preview: preview,
      mode: ImportMode.merge,
    );

    final events = await db.getAllEventsIncludingDeleted();
    expect(events.length, 1);
    expect(events.first.title, 'Newer Local Title');
  });

  test('Corrupt and future-version JSON imports are rejected', () {
    expect(
      () => BackupService.parseAndValidate('not json'),
      throwsA(isA<BackupException>()),
    );
    expect(
      () => BackupService.parseAndValidate(
        '{"schemaVersion": 99, "categories": [], "events": [], "resetLogs": []}',
      ),
      throwsA(isA<BackupException>()),
    );
  });

  test('CSV export includes UTF-8 BOM and escapes commas, quotes, newlines', () async {
    await db.upsertEvent(
      DayEventsCompanion.insert(
        id: 'ev-csv',
        title: 'Exam, "Final"\nDay 1 — परीक्षा 📚',
        mode: EventMode.until,
        targetDate: '2027-06-01',
        icon: '📚',
        colorKey: 'indigo',
        createdAt: 1000,
        updatedAt: 1000,
      ),
    );
    final events = await db.getAllNonDeletedEvents();
    final csv = BackupService.buildEventsCsv(events);
    expect(csv.startsWith('\uFEFF'), isTrue);
    expect(csv.contains('"Exam, ""Final""\nDay 1 — परीक्षा 📚"'), isTrue);
  });

  test('Recently deleted purge removes items older than 30 days', () async {
    final nowMs = DateTime.utc(2027, 3, 1).millisecondsSinceEpoch;
    final oldMs = nowMs - const Duration(days: 35).inMilliseconds;
    final recentMs = nowMs - const Duration(days: 10).inMilliseconds;

    await db.upsertEvent(
      DayEventsCompanion.insert(
        id: 'old',
        title: 'Old Trash',
        mode: EventMode.until,
        targetDate: '2027-05-01',
        icon: '📅',
        colorKey: 'ocean',
        deletedAt: Value(oldMs),
        createdAt: oldMs,
        updatedAt: oldMs,
      ),
    );
    await db.upsertEvent(
      DayEventsCompanion.insert(
        id: 'recent',
        title: 'Recent Trash',
        mode: EventMode.until,
        targetDate: '2027-05-01',
        icon: '📅',
        colorKey: 'ocean',
        deletedAt: Value(recentMs),
        createdAt: recentMs,
        updatedAt: recentMs,
      ),
    );

    final purged = await db.purgeExpiredDeletedEvents(nowMs);
    expect(purged, 1);
    final remaining = await db.getAllEventsIncludingDeleted();
    expect(remaining.length, 1);
    expect(remaining.first.id, 'recent');
  });
}
