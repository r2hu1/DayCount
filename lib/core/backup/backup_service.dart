import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../database/app_database.dart';
import '../models/enums.dart';
import '../models/local_date.dart';

class BackupPreview {
  const BackupPreview({
    required this.rawJson,
    required this.schemaVersion,
    required this.eventCount,
    required this.resetLogCount,
    required this.categoryCount,
  });

  final Map<String, dynamic> rawJson;
  final int schemaVersion;
  final int eventCount;
  final int resetLogCount;
  final int categoryCount;
}

class BackupException implements Exception {
  const BackupException(this.message);
  final String message;

  @override
  String toString() => message;
}

enum ImportMode { merge, replace }

class BackupService {
  static const int currentSchemaVersion = 1;

  /// Generates lossless JSON backup string from the database.
  static Future<String> buildJsonBackup(AppDatabase db) async {
    final categories = await db.getAllCategories();
    final events = await db.getAllEventsIncludingDeleted();
    final logs = await db.getAllResetLogs();
    final settings = await db.getAllSettings();

    final payload = {
      'schemaVersion': currentSchemaVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'app': 'DayCount',
      'categories': categories
          .map(
            (c) => {
              'id': c.id,
              'name': c.name,
              'colorKey': c.colorKey,
              'icon': c.icon,
              'sortOrder': c.sortOrder,
            },
          )
          .toList(),
      'events': events
          .map(
            (e) => {
              'id': e.id,
              'title': e.title,
              'mode': e.mode.name,
              'sinceFlavor': e.sinceFlavor.name,
              'targetDate': e.targetDate,
              'targetMinutes': e.targetMinutes,
              'includesTime': e.includesTime,
              'pinnedTimeZoneId': e.pinnedTimeZoneId,
              'startDate': e.startDate,
              'usualGapDays': e.usualGapDays,
              'repeatFrequency': e.repeatFrequency.name,
              'customRepeatInterval': e.customRepeatInterval,
              'pastBehavior': e.pastBehavior.name,
              'displayUnit': e.displayUnit.name,
              'icon': e.icon,
              'isMaterialSymbol': e.isMaterialSymbol,
              'colorKey': e.colorKey,
              'photoPath': e.photoPath,
              'notes': e.notes,
              'isPinned': e.isPinned,
              'sortOrder': e.sortOrder,
              'isArchived': e.isArchived,
              'deletedAt': e.deletedAt,
              'reminderOffsets': e.reminderOffsets,
              'reminderHour': e.reminderHour,
              'reminderMinute': e.reminderMinute,
              'categoryId': e.categoryId,
              'createdAt': e.createdAt,
              'updatedAt': e.updatedAt,
            },
          )
          .toList(),
      'resetLogs': logs
          .map(
            (l) => {
              'id': l.id,
              'eventId': l.eventId,
              'resetAt': l.resetAt,
              'resetLocalDate': l.resetLocalDate,
              'previousStreakDays': l.previousStreakDays,
              'note': l.note,
            },
          )
          .toList(),
      'settings': settings,
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Validates a JSON backup string strictly without modifying the database.
  static BackupPreview parseAndValidate(String jsonString) {
    final dynamic decoded;
    try {
      decoded = jsonDecode(jsonString);
    } catch (_) {
      throw const BackupException('This file is not valid JSON.');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const BackupException('Invalid backup format.');
    }
    final version = decoded['schemaVersion'];
    if (version is! int || version > currentSchemaVersion || version < 1) {
      throw BackupException(
        'Unsupported backup version ($version). Please update DayCount.',
      );
    }
    final events = decoded['events'];
    final logs = decoded['resetLogs'];
    final categories = decoded['categories'];
    if (events is! List || logs is! List || categories is! List) {
      throw const BackupException(
        'Backup file is missing required sections (categories, events, or resetLogs).',
      );
    }

    // Validate dates on events
    for (final e in events) {
      if (e is! Map<String, dynamic> ||
          e['id'] is! String ||
          e['title'] is! String ||
          e['targetDate'] is! String) {
        throw const BackupException('Backup contains an invalid event record.');
      }
      try {
        LocalDate.parse(e['targetDate'] as String);
      } catch (_) {
        throw BackupException(
          'Invalid date format in event "${e['title']}".',
        );
      }
    }

    return BackupPreview(
      rawJson: decoded,
      schemaVersion: version,
      eventCount: events.length,
      resetLogCount: logs.length,
      categoryCount: categories.length,
    );
  }

  /// Applies a validated preview using Merge (newer `updatedAt` wins) or Replace.
  static Future<void> applyImport({
    required AppDatabase db,
    required BackupPreview preview,
    required ImportMode mode,
  }) async {
    final categories =
        (preview.rawJson['categories'] as List).cast<Map<String, dynamic>>();
    final events =
        (preview.rawJson['events'] as List).cast<Map<String, dynamic>>();
    final logs =
        (preview.rawJson['resetLogs'] as List).cast<Map<String, dynamic>>();
    final settingsMap =
        preview.rawJson['settings'] as Map<String, dynamic>? ?? const {};

    await db.transaction(() async {
      if (mode == ImportMode.replace) {
        await db.clearAllUserData();
      }

      for (final c in categories) {
        await db.upsertCategory(
          EventCategoriesCompanion.insert(
            id: c['id'] as String,
            name: c['name'] as String,
            colorKey: (c['colorKey'] as String?) ?? 'ocean',
            icon: (c['icon'] as String?) ?? 'sparkles',
            sortOrder: Value((c['sortOrder'] as num?)?.toInt() ?? 0),
          ),
        );
      }

      final existingEvents = mode == ImportMode.merge
          ? {
              for (final e in await db.getAllEventsIncludingDeleted()) e.id: e,
            }
          : <String, DayEvent>{};

      for (final e in events) {
        final id = e['id'] as String;
        final incomingUpdated = (e['updatedAt'] as num?)?.toInt() ?? 0;
        final existing = existingEvents[id];
        if (existing != null && existing.updatedAt >= incomingUpdated) {
          continue; // Keep newer existing record on merge conflict
        }

        await db.upsertEvent(
          DayEventsCompanion.insert(
            id: id,
            title: e['title'] as String,
            mode: _enumByName(EventMode.values, e['mode'], EventMode.until),
            sinceFlavor: Value(
              _enumByName(
                SinceFlavor.values,
                e['sinceFlavor'],
                SinceFlavor.milestone,
              ),
            ),
            targetDate: e['targetDate'] as String,
            targetMinutes: Value((e['targetMinutes'] as num?)?.toInt()),
            includesTime: Value((e['includesTime'] as bool?) ?? false),
            pinnedTimeZoneId: Value(e['pinnedTimeZoneId'] as String?),
            startDate: Value(e['startDate'] as String?),
            usualGapDays: Value((e['usualGapDays'] as num?)?.toInt()),
            repeatFrequency: Value(
              _enumByName(
                RepeatFrequency.values,
                e['repeatFrequency'],
                RepeatFrequency.none,
              ),
            ),
            customRepeatInterval:
                Value((e['customRepeatInterval'] as num?)?.toInt()),
            pastBehavior: Value(
              _enumByName(
                PastBehavior.values,
                e['pastBehavior'],
                PastBehavior.countUp,
              ),
            ),
            displayUnit: Value(
              _enumByName(
                DisplayUnit.values,
                e['displayUnit'],
                DisplayUnit.days,
              ),
            ),
            icon: (e['icon'] as String?) ?? 'calendar',
            isMaterialSymbol: Value((e['isMaterialSymbol'] as bool?) ?? false),
            colorKey: (e['colorKey'] as String?) ?? 'ocean',
            photoPath: Value(e['photoPath'] as String?),
            notes: Value((e['notes'] as String?) ?? ''),
            isPinned: Value((e['isPinned'] as bool?) ?? false),
            sortOrder: Value((e['sortOrder'] as num?)?.toInt() ?? 0),
            isArchived: Value((e['isArchived'] as bool?) ?? false),
            deletedAt: Value((e['deletedAt'] as num?)?.toInt()),
            reminderOffsets: Value((e['reminderOffsets'] as String?) ?? '[]'),
            reminderHour: Value((e['reminderHour'] as num?)?.toInt() ?? 9),
            reminderMinute: Value((e['reminderMinute'] as num?)?.toInt() ?? 0),
            categoryId: Value(e['categoryId'] as String?),
            createdAt: (e['createdAt'] as num?)?.toInt() ?? incomingUpdated,
            updatedAt: incomingUpdated,
          ),
        );
      }

      for (final l in logs) {
        await db.upsertResetLog(
          ResetLogsCompanion.insert(
            id: l['id'] as String,
            eventId: l['eventId'] as String,
            resetAt: (l['resetAt'] as num).toInt(),
            resetLocalDate: l['resetLocalDate'] as String,
            previousStreakDays: (l['previousStreakDays'] as num).toInt(),
            note: Value((l['note'] as String?) ?? ''),
          ),
        );
      }

      for (final entry in settingsMap.entries) {
        if (entry.value is String) {
          await db.setSetting(entry.key, entry.value as String);
        }
      }
    });
  }

  /// Generates RFC 4180 CSV with UTF-8 BOM for spreadsheet compatibility.
  static String buildEventsCsv(List<DayEvent> events) {
    const bom = '\uFEFF';
    final buf = StringBuffer(bom);
    buf.writeln(
      'id,title,mode,since_flavor,target_date,repeat,usual_gap_days,category_id,is_pinned,is_archived,notes',
    );
    for (final e in events) {
      buf.writeln([
        _csvEscape(e.id),
        _csvEscape(e.title),
        _csvEscape(e.mode.name),
        _csvEscape(e.sinceFlavor.name),
        _csvEscape(e.targetDate),
        _csvEscape(e.repeatFrequency.name),
        e.usualGapDays?.toString() ?? '',
        _csvEscape(e.categoryId ?? ''),
        e.isPinned ? 'true' : 'false',
        e.isArchived ? 'true' : 'false',
        _csvEscape(e.notes),
      ].join(','));
    }
    return buf.toString();
  }

  static String _csvEscape(String value) {
    final needsQuote = value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuote) return value;
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  static T _enumByName<T extends Enum>(
    List<T> values,
    dynamic raw,
    T fallback,
  ) {
    if (raw is! String) return fallback;
    for (final v in values) {
      if (v.name == raw) return v;
    }
    return fallback;
  }

  static Future<Uri?> saveJsonWithPicker(AppDatabase db) async {
    final json = await buildJsonBackup(db);
    final bytes = utf8.encode(json);
    final fileName =
        'daycount-backup-${LocalDate.fromDateTime(DateTime.now()).toIsoString()}.json';
    return FilePicker.saveFile(
      dialogTitle: 'Export DayCount Backup',
      fileName: fileName,
      bytes: bytes,
    );
  }

  static Future<Uri?> saveCsvWithPicker(AppDatabase db) async {
    final events = await db.getAllNonDeletedEvents();
    final csv = buildEventsCsv(events);
    final bytes = utf8.encode(csv);
    final fileName =
        'daycount-events-${LocalDate.fromDateTime(DateTime.now()).toIsoString()}.csv';
    return FilePicker.saveFile(
      dialogTitle: 'Export DayCount CSV',
      fileName: fileName,
      bytes: bytes,
    );
  }

  static Future<void> shareJsonBackup(AppDatabase db) async {
    final json = await buildJsonBackup(db);
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/daycount-backup-${LocalDate.fromDateTime(DateTime.now()).toIsoString()}.json',
    );
    await file.writeAsString(json);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'DayCount Backup',
      ),
    );
  }

  static Future<BackupPreview?> pickAndValidateJson() async {
    final pickedFiles = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (pickedFiles.isEmpty) return null;
    final picked = pickedFiles.first;
    final bytes = await picked.readAsBytes();
    final content = utf8.decode(bytes);
    return parseAndValidate(content);
  }
}
