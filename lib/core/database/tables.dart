import 'package:drift/drift.dart';
import '../models/enums.dart';

class EventCategories extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get colorKey => text()();
  TextColumn get icon => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class DayEvents extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get mode => textEnum<EventMode>()();
  TextColumn get sinceFlavor =>
      textEnum<SinceFlavor>().withDefault(const Constant('milestone'))();
  // Floating calendar date stored as 'YYYY-MM-DD' text so dates never shift across time zones.
  TextColumn get targetDate => text()();
  IntColumn get targetMinutes => integer().nullable()();
  BoolColumn get includesTime => boolean().withDefault(const Constant(false))();
  TextColumn get pinnedTimeZoneId => text().nullable()();
  TextColumn get startDate => text().nullable()();
  IntColumn get usualGapDays => integer().nullable()();
  TextColumn get repeatFrequency =>
      textEnum<RepeatFrequency>().withDefault(const Constant('none'))();
  IntColumn get customRepeatInterval => integer().nullable()();
  TextColumn get pastBehavior =>
      textEnum<PastBehavior>().withDefault(const Constant('countUp'))();
  TextColumn get displayUnit =>
      textEnum<DisplayUnit>().withDefault(const Constant('days'))();
  TextColumn get icon => text()();
  BoolColumn get isMaterialSymbol =>
      boolean().withDefault(const Constant(false))();
  TextColumn get colorKey => text()();
  TextColumn get photoPath => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  IntColumn get deletedAt => integer().nullable()();
  TextColumn get reminderOffsets =>
      text().withDefault(const Constant('[]'))();
  IntColumn get reminderHour => integer().withDefault(const Constant(9))();
  IntColumn get reminderMinute => integer().withDefault(const Constant(0))();
  TextColumn get categoryId =>
      text().nullable().references(EventCategories, #id)();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

class ResetLogs extends Table {
  TextColumn get id => text()();
  TextColumn get eventId =>
      text().references(DayEvents, #id, onDelete: KeyAction.cascade)();
  IntColumn get resetAt => integer()();
  TextColumn get resetLocalDate => text()();
  IntColumn get previousStreakDays => integer()();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

class CheckIns extends Table {
  TextColumn get eventId =>
      text().references(DayEvents, #id, onDelete: KeyAction.cascade)();
  // Floating local calendar date stored as 'YYYY-MM-DD'.
  TextColumn get date => text()();
  IntColumn get createdAt => integer()();
  BoolColumn get backfilled => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {eventId, date};
}

class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}
