// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $EventCategoriesTable extends EventCategories
    with TableInfo<$EventCategoriesTable, EventCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorKeyMeta = const VerificationMeta(
    'colorKey',
  );
  @override
  late final GeneratedColumn<String> colorKey = GeneratedColumn<String>(
    'color_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, colorKey, icon, sortOrder];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'event_categories';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventCategory> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('color_key')) {
      context.handle(
        _colorKeyMeta,
        colorKey.isAcceptableOrUnknown(data['color_key']!, _colorKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_colorKeyMeta);
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventCategory(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      colorKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_key'],
      )!,
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
    );
  }

  @override
  $EventCategoriesTable createAlias(String alias) {
    return $EventCategoriesTable(attachedDatabase, alias);
  }
}

class EventCategory extends DataClass implements Insertable<EventCategory> {
  final String id;
  final String name;
  final String colorKey;
  final String icon;
  final int sortOrder;
  const EventCategory({
    required this.id,
    required this.name,
    required this.colorKey,
    required this.icon,
    required this.sortOrder,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['color_key'] = Variable<String>(colorKey);
    map['icon'] = Variable<String>(icon);
    map['sort_order'] = Variable<int>(sortOrder);
    return map;
  }

  EventCategoriesCompanion toCompanion(bool nullToAbsent) {
    return EventCategoriesCompanion(
      id: Value(id),
      name: Value(name),
      colorKey: Value(colorKey),
      icon: Value(icon),
      sortOrder: Value(sortOrder),
    );
  }

  factory EventCategory.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventCategory(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      colorKey: serializer.fromJson<String>(json['colorKey']),
      icon: serializer.fromJson<String>(json['icon']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'colorKey': serializer.toJson<String>(colorKey),
      'icon': serializer.toJson<String>(icon),
      'sortOrder': serializer.toJson<int>(sortOrder),
    };
  }

  EventCategory copyWith({
    String? id,
    String? name,
    String? colorKey,
    String? icon,
    int? sortOrder,
  }) => EventCategory(
    id: id ?? this.id,
    name: name ?? this.name,
    colorKey: colorKey ?? this.colorKey,
    icon: icon ?? this.icon,
    sortOrder: sortOrder ?? this.sortOrder,
  );
  EventCategory copyWithCompanion(EventCategoriesCompanion data) {
    return EventCategory(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      colorKey: data.colorKey.present ? data.colorKey.value : this.colorKey,
      icon: data.icon.present ? data.icon.value : this.icon,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventCategory(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorKey: $colorKey, ')
          ..write('icon: $icon, ')
          ..write('sortOrder: $sortOrder')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, colorKey, icon, sortOrder);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventCategory &&
          other.id == this.id &&
          other.name == this.name &&
          other.colorKey == this.colorKey &&
          other.icon == this.icon &&
          other.sortOrder == this.sortOrder);
}

class EventCategoriesCompanion extends UpdateCompanion<EventCategory> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> colorKey;
  final Value<String> icon;
  final Value<int> sortOrder;
  final Value<int> rowid;
  const EventCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.colorKey = const Value.absent(),
    this.icon = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventCategoriesCompanion.insert({
    required String id,
    required String name,
    required String colorKey,
    required String icon,
    this.sortOrder = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       colorKey = Value(colorKey),
       icon = Value(icon);
  static Insertable<EventCategory> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? colorKey,
    Expression<String>? icon,
    Expression<int>? sortOrder,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (colorKey != null) 'color_key': colorKey,
      if (icon != null) 'icon': icon,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventCategoriesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? colorKey,
    Value<String>? icon,
    Value<int>? sortOrder,
    Value<int>? rowid,
  }) {
    return EventCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      colorKey: colorKey ?? this.colorKey,
      icon: icon ?? this.icon,
      sortOrder: sortOrder ?? this.sortOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (colorKey.present) {
      map['color_key'] = Variable<String>(colorKey.value);
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('colorKey: $colorKey, ')
          ..write('icon: $icon, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DayEventsTable extends DayEvents
    with TableInfo<$DayEventsTable, DayEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EventMode, String> mode =
      GeneratedColumn<String>(
        'mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EventMode>($DayEventsTable.$convertermode);
  @override
  late final GeneratedColumnWithTypeConverter<SinceFlavor, String> sinceFlavor =
      GeneratedColumn<String>(
        'since_flavor',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('milestone'),
      ).withConverter<SinceFlavor>($DayEventsTable.$convertersinceFlavor);
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<String> targetDate = GeneratedColumn<String>(
    'target_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetMinutesMeta = const VerificationMeta(
    'targetMinutes',
  );
  @override
  late final GeneratedColumn<int> targetMinutes = GeneratedColumn<int>(
    'target_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _includesTimeMeta = const VerificationMeta(
    'includesTime',
  );
  @override
  late final GeneratedColumn<bool> includesTime = GeneratedColumn<bool>(
    'includes_time',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("includes_time" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pinnedTimeZoneIdMeta = const VerificationMeta(
    'pinnedTimeZoneId',
  );
  @override
  late final GeneratedColumn<String> pinnedTimeZoneId = GeneratedColumn<String>(
    'pinned_time_zone_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _startDateMeta = const VerificationMeta(
    'startDate',
  );
  @override
  late final GeneratedColumn<String> startDate = GeneratedColumn<String>(
    'start_date',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usualGapDaysMeta = const VerificationMeta(
    'usualGapDays',
  );
  @override
  late final GeneratedColumn<int> usualGapDays = GeneratedColumn<int>(
    'usual_gap_days',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RepeatFrequency, String>
  repeatFrequency = GeneratedColumn<String>(
    'repeat_frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('none'),
  ).withConverter<RepeatFrequency>($DayEventsTable.$converterrepeatFrequency);
  static const VerificationMeta _customRepeatIntervalMeta =
      const VerificationMeta('customRepeatInterval');
  @override
  late final GeneratedColumn<int> customRepeatInterval = GeneratedColumn<int>(
    'custom_repeat_interval',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<PastBehavior, String>
  pastBehavior = GeneratedColumn<String>(
    'past_behavior',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('countUp'),
  ).withConverter<PastBehavior>($DayEventsTable.$converterpastBehavior);
  @override
  late final GeneratedColumnWithTypeConverter<DisplayUnit, String> displayUnit =
      GeneratedColumn<String>(
        'display_unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('days'),
      ).withConverter<DisplayUnit>($DayEventsTable.$converterdisplayUnit);
  static const VerificationMeta _iconMeta = const VerificationMeta('icon');
  @override
  late final GeneratedColumn<String> icon = GeneratedColumn<String>(
    'icon',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isMaterialSymbolMeta = const VerificationMeta(
    'isMaterialSymbol',
  );
  @override
  late final GeneratedColumn<bool> isMaterialSymbol = GeneratedColumn<bool>(
    'is_material_symbol',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_material_symbol" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _colorKeyMeta = const VerificationMeta(
    'colorKey',
  );
  @override
  late final GeneratedColumn<String> colorKey = GeneratedColumn<String>(
    'color_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _isPinnedMeta = const VerificationMeta(
    'isPinned',
  );
  @override
  late final GeneratedColumn<bool> isPinned = GeneratedColumn<bool>(
    'is_pinned',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pinned" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<int> deletedAt = GeneratedColumn<int>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _reminderOffsetsMeta = const VerificationMeta(
    'reminderOffsets',
  );
  @override
  late final GeneratedColumn<String> reminderOffsets = GeneratedColumn<String>(
    'reminder_offsets',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _reminderHourMeta = const VerificationMeta(
    'reminderHour',
  );
  @override
  late final GeneratedColumn<int> reminderHour = GeneratedColumn<int>(
    'reminder_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(9),
  );
  static const VerificationMeta _reminderMinuteMeta = const VerificationMeta(
    'reminderMinute',
  );
  @override
  late final GeneratedColumn<int> reminderMinute = GeneratedColumn<int>(
    'reminder_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES event_categories (id)',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    mode,
    sinceFlavor,
    targetDate,
    targetMinutes,
    includesTime,
    pinnedTimeZoneId,
    startDate,
    usualGapDays,
    repeatFrequency,
    customRepeatInterval,
    pastBehavior,
    displayUnit,
    icon,
    isMaterialSymbol,
    colorKey,
    photoPath,
    notes,
    isPinned,
    sortOrder,
    isArchived,
    deletedAt,
    reminderOffsets,
    reminderHour,
    reminderMinute,
    categoryId,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    } else if (isInserting) {
      context.missing(_targetDateMeta);
    }
    if (data.containsKey('target_minutes')) {
      context.handle(
        _targetMinutesMeta,
        targetMinutes.isAcceptableOrUnknown(
          data['target_minutes']!,
          _targetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('includes_time')) {
      context.handle(
        _includesTimeMeta,
        includesTime.isAcceptableOrUnknown(
          data['includes_time']!,
          _includesTimeMeta,
        ),
      );
    }
    if (data.containsKey('pinned_time_zone_id')) {
      context.handle(
        _pinnedTimeZoneIdMeta,
        pinnedTimeZoneId.isAcceptableOrUnknown(
          data['pinned_time_zone_id']!,
          _pinnedTimeZoneIdMeta,
        ),
      );
    }
    if (data.containsKey('start_date')) {
      context.handle(
        _startDateMeta,
        startDate.isAcceptableOrUnknown(data['start_date']!, _startDateMeta),
      );
    }
    if (data.containsKey('usual_gap_days')) {
      context.handle(
        _usualGapDaysMeta,
        usualGapDays.isAcceptableOrUnknown(
          data['usual_gap_days']!,
          _usualGapDaysMeta,
        ),
      );
    }
    if (data.containsKey('custom_repeat_interval')) {
      context.handle(
        _customRepeatIntervalMeta,
        customRepeatInterval.isAcceptableOrUnknown(
          data['custom_repeat_interval']!,
          _customRepeatIntervalMeta,
        ),
      );
    }
    if (data.containsKey('icon')) {
      context.handle(
        _iconMeta,
        icon.isAcceptableOrUnknown(data['icon']!, _iconMeta),
      );
    } else if (isInserting) {
      context.missing(_iconMeta);
    }
    if (data.containsKey('is_material_symbol')) {
      context.handle(
        _isMaterialSymbolMeta,
        isMaterialSymbol.isAcceptableOrUnknown(
          data['is_material_symbol']!,
          _isMaterialSymbolMeta,
        ),
      );
    }
    if (data.containsKey('color_key')) {
      context.handle(
        _colorKeyMeta,
        colorKey.isAcceptableOrUnknown(data['color_key']!, _colorKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_colorKeyMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_pinned')) {
      context.handle(
        _isPinnedMeta,
        isPinned.isAcceptableOrUnknown(data['is_pinned']!, _isPinnedMeta),
      );
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('reminder_offsets')) {
      context.handle(
        _reminderOffsetsMeta,
        reminderOffsets.isAcceptableOrUnknown(
          data['reminder_offsets']!,
          _reminderOffsetsMeta,
        ),
      );
    }
    if (data.containsKey('reminder_hour')) {
      context.handle(
        _reminderHourMeta,
        reminderHour.isAcceptableOrUnknown(
          data['reminder_hour']!,
          _reminderHourMeta,
        ),
      );
    }
    if (data.containsKey('reminder_minute')) {
      context.handle(
        _reminderMinuteMeta,
        reminderMinute.isAcceptableOrUnknown(
          data['reminder_minute']!,
          _reminderMinuteMeta,
        ),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DayEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      mode: $DayEventsTable.$convertermode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mode'],
        )!,
      ),
      sinceFlavor: $DayEventsTable.$convertersinceFlavor.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}since_flavor'],
        )!,
      ),
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}target_date'],
      )!,
      targetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_minutes'],
      ),
      includesTime: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}includes_time'],
      )!,
      pinnedTimeZoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pinned_time_zone_id'],
      ),
      startDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_date'],
      ),
      usualGapDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usual_gap_days'],
      ),
      repeatFrequency: $DayEventsTable.$converterrepeatFrequency.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}repeat_frequency'],
        )!,
      ),
      customRepeatInterval: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}custom_repeat_interval'],
      ),
      pastBehavior: $DayEventsTable.$converterpastBehavior.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}past_behavior'],
        )!,
      ),
      displayUnit: $DayEventsTable.$converterdisplayUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}display_unit'],
        )!,
      ),
      icon: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon'],
      )!,
      isMaterialSymbol: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_material_symbol'],
      )!,
      colorKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_key'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      )!,
      isPinned: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pinned'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deleted_at'],
      ),
      reminderOffsets: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reminder_offsets'],
      )!,
      reminderHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_hour'],
      )!,
      reminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minute'],
      )!,
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DayEventsTable createAlias(String alias) {
    return $DayEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EventMode, String, String> $convertermode =
      const EnumNameConverter<EventMode>(EventMode.values);
  static JsonTypeConverter2<SinceFlavor, String, String> $convertersinceFlavor =
      const EnumNameConverter<SinceFlavor>(SinceFlavor.values);
  static JsonTypeConverter2<RepeatFrequency, String, String>
  $converterrepeatFrequency = const EnumNameConverter<RepeatFrequency>(
    RepeatFrequency.values,
  );
  static JsonTypeConverter2<PastBehavior, String, String>
  $converterpastBehavior = const EnumNameConverter<PastBehavior>(
    PastBehavior.values,
  );
  static JsonTypeConverter2<DisplayUnit, String, String> $converterdisplayUnit =
      const EnumNameConverter<DisplayUnit>(DisplayUnit.values);
}

class DayEvent extends DataClass implements Insertable<DayEvent> {
  final String id;
  final String title;
  final EventMode mode;
  final SinceFlavor sinceFlavor;
  final String targetDate;
  final int? targetMinutes;
  final bool includesTime;
  final String? pinnedTimeZoneId;
  final String? startDate;
  final int? usualGapDays;
  final RepeatFrequency repeatFrequency;
  final int? customRepeatInterval;
  final PastBehavior pastBehavior;
  final DisplayUnit displayUnit;
  final String icon;
  final bool isMaterialSymbol;
  final String colorKey;
  final String? photoPath;
  final String notes;
  final bool isPinned;
  final int sortOrder;
  final bool isArchived;
  final int? deletedAt;
  final String reminderOffsets;
  final int reminderHour;
  final int reminderMinute;
  final String? categoryId;
  final int createdAt;
  final int updatedAt;
  const DayEvent({
    required this.id,
    required this.title,
    required this.mode,
    required this.sinceFlavor,
    required this.targetDate,
    this.targetMinutes,
    required this.includesTime,
    this.pinnedTimeZoneId,
    this.startDate,
    this.usualGapDays,
    required this.repeatFrequency,
    this.customRepeatInterval,
    required this.pastBehavior,
    required this.displayUnit,
    required this.icon,
    required this.isMaterialSymbol,
    required this.colorKey,
    this.photoPath,
    required this.notes,
    required this.isPinned,
    required this.sortOrder,
    required this.isArchived,
    this.deletedAt,
    required this.reminderOffsets,
    required this.reminderHour,
    required this.reminderMinute,
    this.categoryId,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    {
      map['mode'] = Variable<String>(
        $DayEventsTable.$convertermode.toSql(mode),
      );
    }
    {
      map['since_flavor'] = Variable<String>(
        $DayEventsTable.$convertersinceFlavor.toSql(sinceFlavor),
      );
    }
    map['target_date'] = Variable<String>(targetDate);
    if (!nullToAbsent || targetMinutes != null) {
      map['target_minutes'] = Variable<int>(targetMinutes);
    }
    map['includes_time'] = Variable<bool>(includesTime);
    if (!nullToAbsent || pinnedTimeZoneId != null) {
      map['pinned_time_zone_id'] = Variable<String>(pinnedTimeZoneId);
    }
    if (!nullToAbsent || startDate != null) {
      map['start_date'] = Variable<String>(startDate);
    }
    if (!nullToAbsent || usualGapDays != null) {
      map['usual_gap_days'] = Variable<int>(usualGapDays);
    }
    {
      map['repeat_frequency'] = Variable<String>(
        $DayEventsTable.$converterrepeatFrequency.toSql(repeatFrequency),
      );
    }
    if (!nullToAbsent || customRepeatInterval != null) {
      map['custom_repeat_interval'] = Variable<int>(customRepeatInterval);
    }
    {
      map['past_behavior'] = Variable<String>(
        $DayEventsTable.$converterpastBehavior.toSql(pastBehavior),
      );
    }
    {
      map['display_unit'] = Variable<String>(
        $DayEventsTable.$converterdisplayUnit.toSql(displayUnit),
      );
    }
    map['icon'] = Variable<String>(icon);
    map['is_material_symbol'] = Variable<bool>(isMaterialSymbol);
    map['color_key'] = Variable<String>(colorKey);
    if (!nullToAbsent || photoPath != null) {
      map['photo_path'] = Variable<String>(photoPath);
    }
    map['notes'] = Variable<String>(notes);
    map['is_pinned'] = Variable<bool>(isPinned);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_archived'] = Variable<bool>(isArchived);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<int>(deletedAt);
    }
    map['reminder_offsets'] = Variable<String>(reminderOffsets);
    map['reminder_hour'] = Variable<int>(reminderHour);
    map['reminder_minute'] = Variable<int>(reminderMinute);
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DayEventsCompanion toCompanion(bool nullToAbsent) {
    return DayEventsCompanion(
      id: Value(id),
      title: Value(title),
      mode: Value(mode),
      sinceFlavor: Value(sinceFlavor),
      targetDate: Value(targetDate),
      targetMinutes: targetMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(targetMinutes),
      includesTime: Value(includesTime),
      pinnedTimeZoneId: pinnedTimeZoneId == null && nullToAbsent
          ? const Value.absent()
          : Value(pinnedTimeZoneId),
      startDate: startDate == null && nullToAbsent
          ? const Value.absent()
          : Value(startDate),
      usualGapDays: usualGapDays == null && nullToAbsent
          ? const Value.absent()
          : Value(usualGapDays),
      repeatFrequency: Value(repeatFrequency),
      customRepeatInterval: customRepeatInterval == null && nullToAbsent
          ? const Value.absent()
          : Value(customRepeatInterval),
      pastBehavior: Value(pastBehavior),
      displayUnit: Value(displayUnit),
      icon: Value(icon),
      isMaterialSymbol: Value(isMaterialSymbol),
      colorKey: Value(colorKey),
      photoPath: photoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(photoPath),
      notes: Value(notes),
      isPinned: Value(isPinned),
      sortOrder: Value(sortOrder),
      isArchived: Value(isArchived),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      reminderOffsets: Value(reminderOffsets),
      reminderHour: Value(reminderHour),
      reminderMinute: Value(reminderMinute),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DayEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayEvent(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      mode: $DayEventsTable.$convertermode.fromJson(
        serializer.fromJson<String>(json['mode']),
      ),
      sinceFlavor: $DayEventsTable.$convertersinceFlavor.fromJson(
        serializer.fromJson<String>(json['sinceFlavor']),
      ),
      targetDate: serializer.fromJson<String>(json['targetDate']),
      targetMinutes: serializer.fromJson<int?>(json['targetMinutes']),
      includesTime: serializer.fromJson<bool>(json['includesTime']),
      pinnedTimeZoneId: serializer.fromJson<String?>(json['pinnedTimeZoneId']),
      startDate: serializer.fromJson<String?>(json['startDate']),
      usualGapDays: serializer.fromJson<int?>(json['usualGapDays']),
      repeatFrequency: $DayEventsTable.$converterrepeatFrequency.fromJson(
        serializer.fromJson<String>(json['repeatFrequency']),
      ),
      customRepeatInterval: serializer.fromJson<int?>(
        json['customRepeatInterval'],
      ),
      pastBehavior: $DayEventsTable.$converterpastBehavior.fromJson(
        serializer.fromJson<String>(json['pastBehavior']),
      ),
      displayUnit: $DayEventsTable.$converterdisplayUnit.fromJson(
        serializer.fromJson<String>(json['displayUnit']),
      ),
      icon: serializer.fromJson<String>(json['icon']),
      isMaterialSymbol: serializer.fromJson<bool>(json['isMaterialSymbol']),
      colorKey: serializer.fromJson<String>(json['colorKey']),
      photoPath: serializer.fromJson<String?>(json['photoPath']),
      notes: serializer.fromJson<String>(json['notes']),
      isPinned: serializer.fromJson<bool>(json['isPinned']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      deletedAt: serializer.fromJson<int?>(json['deletedAt']),
      reminderOffsets: serializer.fromJson<String>(json['reminderOffsets']),
      reminderHour: serializer.fromJson<int>(json['reminderHour']),
      reminderMinute: serializer.fromJson<int>(json['reminderMinute']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'mode': serializer.toJson<String>(
        $DayEventsTable.$convertermode.toJson(mode),
      ),
      'sinceFlavor': serializer.toJson<String>(
        $DayEventsTable.$convertersinceFlavor.toJson(sinceFlavor),
      ),
      'targetDate': serializer.toJson<String>(targetDate),
      'targetMinutes': serializer.toJson<int?>(targetMinutes),
      'includesTime': serializer.toJson<bool>(includesTime),
      'pinnedTimeZoneId': serializer.toJson<String?>(pinnedTimeZoneId),
      'startDate': serializer.toJson<String?>(startDate),
      'usualGapDays': serializer.toJson<int?>(usualGapDays),
      'repeatFrequency': serializer.toJson<String>(
        $DayEventsTable.$converterrepeatFrequency.toJson(repeatFrequency),
      ),
      'customRepeatInterval': serializer.toJson<int?>(customRepeatInterval),
      'pastBehavior': serializer.toJson<String>(
        $DayEventsTable.$converterpastBehavior.toJson(pastBehavior),
      ),
      'displayUnit': serializer.toJson<String>(
        $DayEventsTable.$converterdisplayUnit.toJson(displayUnit),
      ),
      'icon': serializer.toJson<String>(icon),
      'isMaterialSymbol': serializer.toJson<bool>(isMaterialSymbol),
      'colorKey': serializer.toJson<String>(colorKey),
      'photoPath': serializer.toJson<String?>(photoPath),
      'notes': serializer.toJson<String>(notes),
      'isPinned': serializer.toJson<bool>(isPinned),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isArchived': serializer.toJson<bool>(isArchived),
      'deletedAt': serializer.toJson<int?>(deletedAt),
      'reminderOffsets': serializer.toJson<String>(reminderOffsets),
      'reminderHour': serializer.toJson<int>(reminderHour),
      'reminderMinute': serializer.toJson<int>(reminderMinute),
      'categoryId': serializer.toJson<String?>(categoryId),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DayEvent copyWith({
    String? id,
    String? title,
    EventMode? mode,
    SinceFlavor? sinceFlavor,
    String? targetDate,
    Value<int?> targetMinutes = const Value.absent(),
    bool? includesTime,
    Value<String?> pinnedTimeZoneId = const Value.absent(),
    Value<String?> startDate = const Value.absent(),
    Value<int?> usualGapDays = const Value.absent(),
    RepeatFrequency? repeatFrequency,
    Value<int?> customRepeatInterval = const Value.absent(),
    PastBehavior? pastBehavior,
    DisplayUnit? displayUnit,
    String? icon,
    bool? isMaterialSymbol,
    String? colorKey,
    Value<String?> photoPath = const Value.absent(),
    String? notes,
    bool? isPinned,
    int? sortOrder,
    bool? isArchived,
    Value<int?> deletedAt = const Value.absent(),
    String? reminderOffsets,
    int? reminderHour,
    int? reminderMinute,
    Value<String?> categoryId = const Value.absent(),
    int? createdAt,
    int? updatedAt,
  }) => DayEvent(
    id: id ?? this.id,
    title: title ?? this.title,
    mode: mode ?? this.mode,
    sinceFlavor: sinceFlavor ?? this.sinceFlavor,
    targetDate: targetDate ?? this.targetDate,
    targetMinutes: targetMinutes.present
        ? targetMinutes.value
        : this.targetMinutes,
    includesTime: includesTime ?? this.includesTime,
    pinnedTimeZoneId: pinnedTimeZoneId.present
        ? pinnedTimeZoneId.value
        : this.pinnedTimeZoneId,
    startDate: startDate.present ? startDate.value : this.startDate,
    usualGapDays: usualGapDays.present ? usualGapDays.value : this.usualGapDays,
    repeatFrequency: repeatFrequency ?? this.repeatFrequency,
    customRepeatInterval: customRepeatInterval.present
        ? customRepeatInterval.value
        : this.customRepeatInterval,
    pastBehavior: pastBehavior ?? this.pastBehavior,
    displayUnit: displayUnit ?? this.displayUnit,
    icon: icon ?? this.icon,
    isMaterialSymbol: isMaterialSymbol ?? this.isMaterialSymbol,
    colorKey: colorKey ?? this.colorKey,
    photoPath: photoPath.present ? photoPath.value : this.photoPath,
    notes: notes ?? this.notes,
    isPinned: isPinned ?? this.isPinned,
    sortOrder: sortOrder ?? this.sortOrder,
    isArchived: isArchived ?? this.isArchived,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    reminderOffsets: reminderOffsets ?? this.reminderOffsets,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DayEvent copyWithCompanion(DayEventsCompanion data) {
    return DayEvent(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      mode: data.mode.present ? data.mode.value : this.mode,
      sinceFlavor: data.sinceFlavor.present
          ? data.sinceFlavor.value
          : this.sinceFlavor,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      targetMinutes: data.targetMinutes.present
          ? data.targetMinutes.value
          : this.targetMinutes,
      includesTime: data.includesTime.present
          ? data.includesTime.value
          : this.includesTime,
      pinnedTimeZoneId: data.pinnedTimeZoneId.present
          ? data.pinnedTimeZoneId.value
          : this.pinnedTimeZoneId,
      startDate: data.startDate.present ? data.startDate.value : this.startDate,
      usualGapDays: data.usualGapDays.present
          ? data.usualGapDays.value
          : this.usualGapDays,
      repeatFrequency: data.repeatFrequency.present
          ? data.repeatFrequency.value
          : this.repeatFrequency,
      customRepeatInterval: data.customRepeatInterval.present
          ? data.customRepeatInterval.value
          : this.customRepeatInterval,
      pastBehavior: data.pastBehavior.present
          ? data.pastBehavior.value
          : this.pastBehavior,
      displayUnit: data.displayUnit.present
          ? data.displayUnit.value
          : this.displayUnit,
      icon: data.icon.present ? data.icon.value : this.icon,
      isMaterialSymbol: data.isMaterialSymbol.present
          ? data.isMaterialSymbol.value
          : this.isMaterialSymbol,
      colorKey: data.colorKey.present ? data.colorKey.value : this.colorKey,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      notes: data.notes.present ? data.notes.value : this.notes,
      isPinned: data.isPinned.present ? data.isPinned.value : this.isPinned,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      reminderOffsets: data.reminderOffsets.present
          ? data.reminderOffsets.value
          : this.reminderOffsets,
      reminderHour: data.reminderHour.present
          ? data.reminderHour.value
          : this.reminderHour,
      reminderMinute: data.reminderMinute.present
          ? data.reminderMinute.value
          : this.reminderMinute,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayEvent(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('mode: $mode, ')
          ..write('sinceFlavor: $sinceFlavor, ')
          ..write('targetDate: $targetDate, ')
          ..write('targetMinutes: $targetMinutes, ')
          ..write('includesTime: $includesTime, ')
          ..write('pinnedTimeZoneId: $pinnedTimeZoneId, ')
          ..write('startDate: $startDate, ')
          ..write('usualGapDays: $usualGapDays, ')
          ..write('repeatFrequency: $repeatFrequency, ')
          ..write('customRepeatInterval: $customRepeatInterval, ')
          ..write('pastBehavior: $pastBehavior, ')
          ..write('displayUnit: $displayUnit, ')
          ..write('icon: $icon, ')
          ..write('isMaterialSymbol: $isMaterialSymbol, ')
          ..write('colorKey: $colorKey, ')
          ..write('photoPath: $photoPath, ')
          ..write('notes: $notes, ')
          ..write('isPinned: $isPinned, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('reminderOffsets: $reminderOffsets, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('categoryId: $categoryId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    title,
    mode,
    sinceFlavor,
    targetDate,
    targetMinutes,
    includesTime,
    pinnedTimeZoneId,
    startDate,
    usualGapDays,
    repeatFrequency,
    customRepeatInterval,
    pastBehavior,
    displayUnit,
    icon,
    isMaterialSymbol,
    colorKey,
    photoPath,
    notes,
    isPinned,
    sortOrder,
    isArchived,
    deletedAt,
    reminderOffsets,
    reminderHour,
    reminderMinute,
    categoryId,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayEvent &&
          other.id == this.id &&
          other.title == this.title &&
          other.mode == this.mode &&
          other.sinceFlavor == this.sinceFlavor &&
          other.targetDate == this.targetDate &&
          other.targetMinutes == this.targetMinutes &&
          other.includesTime == this.includesTime &&
          other.pinnedTimeZoneId == this.pinnedTimeZoneId &&
          other.startDate == this.startDate &&
          other.usualGapDays == this.usualGapDays &&
          other.repeatFrequency == this.repeatFrequency &&
          other.customRepeatInterval == this.customRepeatInterval &&
          other.pastBehavior == this.pastBehavior &&
          other.displayUnit == this.displayUnit &&
          other.icon == this.icon &&
          other.isMaterialSymbol == this.isMaterialSymbol &&
          other.colorKey == this.colorKey &&
          other.photoPath == this.photoPath &&
          other.notes == this.notes &&
          other.isPinned == this.isPinned &&
          other.sortOrder == this.sortOrder &&
          other.isArchived == this.isArchived &&
          other.deletedAt == this.deletedAt &&
          other.reminderOffsets == this.reminderOffsets &&
          other.reminderHour == this.reminderHour &&
          other.reminderMinute == this.reminderMinute &&
          other.categoryId == this.categoryId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DayEventsCompanion extends UpdateCompanion<DayEvent> {
  final Value<String> id;
  final Value<String> title;
  final Value<EventMode> mode;
  final Value<SinceFlavor> sinceFlavor;
  final Value<String> targetDate;
  final Value<int?> targetMinutes;
  final Value<bool> includesTime;
  final Value<String?> pinnedTimeZoneId;
  final Value<String?> startDate;
  final Value<int?> usualGapDays;
  final Value<RepeatFrequency> repeatFrequency;
  final Value<int?> customRepeatInterval;
  final Value<PastBehavior> pastBehavior;
  final Value<DisplayUnit> displayUnit;
  final Value<String> icon;
  final Value<bool> isMaterialSymbol;
  final Value<String> colorKey;
  final Value<String?> photoPath;
  final Value<String> notes;
  final Value<bool> isPinned;
  final Value<int> sortOrder;
  final Value<bool> isArchived;
  final Value<int?> deletedAt;
  final Value<String> reminderOffsets;
  final Value<int> reminderHour;
  final Value<int> reminderMinute;
  final Value<String?> categoryId;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const DayEventsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.mode = const Value.absent(),
    this.sinceFlavor = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.targetMinutes = const Value.absent(),
    this.includesTime = const Value.absent(),
    this.pinnedTimeZoneId = const Value.absent(),
    this.startDate = const Value.absent(),
    this.usualGapDays = const Value.absent(),
    this.repeatFrequency = const Value.absent(),
    this.customRepeatInterval = const Value.absent(),
    this.pastBehavior = const Value.absent(),
    this.displayUnit = const Value.absent(),
    this.icon = const Value.absent(),
    this.isMaterialSymbol = const Value.absent(),
    this.colorKey = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.notes = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.reminderOffsets = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayEventsCompanion.insert({
    required String id,
    required String title,
    required EventMode mode,
    this.sinceFlavor = const Value.absent(),
    required String targetDate,
    this.targetMinutes = const Value.absent(),
    this.includesTime = const Value.absent(),
    this.pinnedTimeZoneId = const Value.absent(),
    this.startDate = const Value.absent(),
    this.usualGapDays = const Value.absent(),
    this.repeatFrequency = const Value.absent(),
    this.customRepeatInterval = const Value.absent(),
    this.pastBehavior = const Value.absent(),
    this.displayUnit = const Value.absent(),
    required String icon,
    this.isMaterialSymbol = const Value.absent(),
    required String colorKey,
    this.photoPath = const Value.absent(),
    this.notes = const Value.absent(),
    this.isPinned = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.reminderOffsets = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.categoryId = const Value.absent(),
    required int createdAt,
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       mode = Value(mode),
       targetDate = Value(targetDate),
       icon = Value(icon),
       colorKey = Value(colorKey),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DayEvent> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? mode,
    Expression<String>? sinceFlavor,
    Expression<String>? targetDate,
    Expression<int>? targetMinutes,
    Expression<bool>? includesTime,
    Expression<String>? pinnedTimeZoneId,
    Expression<String>? startDate,
    Expression<int>? usualGapDays,
    Expression<String>? repeatFrequency,
    Expression<int>? customRepeatInterval,
    Expression<String>? pastBehavior,
    Expression<String>? displayUnit,
    Expression<String>? icon,
    Expression<bool>? isMaterialSymbol,
    Expression<String>? colorKey,
    Expression<String>? photoPath,
    Expression<String>? notes,
    Expression<bool>? isPinned,
    Expression<int>? sortOrder,
    Expression<bool>? isArchived,
    Expression<int>? deletedAt,
    Expression<String>? reminderOffsets,
    Expression<int>? reminderHour,
    Expression<int>? reminderMinute,
    Expression<String>? categoryId,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (mode != null) 'mode': mode,
      if (sinceFlavor != null) 'since_flavor': sinceFlavor,
      if (targetDate != null) 'target_date': targetDate,
      if (targetMinutes != null) 'target_minutes': targetMinutes,
      if (includesTime != null) 'includes_time': includesTime,
      if (pinnedTimeZoneId != null) 'pinned_time_zone_id': pinnedTimeZoneId,
      if (startDate != null) 'start_date': startDate,
      if (usualGapDays != null) 'usual_gap_days': usualGapDays,
      if (repeatFrequency != null) 'repeat_frequency': repeatFrequency,
      if (customRepeatInterval != null)
        'custom_repeat_interval': customRepeatInterval,
      if (pastBehavior != null) 'past_behavior': pastBehavior,
      if (displayUnit != null) 'display_unit': displayUnit,
      if (icon != null) 'icon': icon,
      if (isMaterialSymbol != null) 'is_material_symbol': isMaterialSymbol,
      if (colorKey != null) 'color_key': colorKey,
      if (photoPath != null) 'photo_path': photoPath,
      if (notes != null) 'notes': notes,
      if (isPinned != null) 'is_pinned': isPinned,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isArchived != null) 'is_archived': isArchived,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (reminderOffsets != null) 'reminder_offsets': reminderOffsets,
      if (reminderHour != null) 'reminder_hour': reminderHour,
      if (reminderMinute != null) 'reminder_minute': reminderMinute,
      if (categoryId != null) 'category_id': categoryId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayEventsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<EventMode>? mode,
    Value<SinceFlavor>? sinceFlavor,
    Value<String>? targetDate,
    Value<int?>? targetMinutes,
    Value<bool>? includesTime,
    Value<String?>? pinnedTimeZoneId,
    Value<String?>? startDate,
    Value<int?>? usualGapDays,
    Value<RepeatFrequency>? repeatFrequency,
    Value<int?>? customRepeatInterval,
    Value<PastBehavior>? pastBehavior,
    Value<DisplayUnit>? displayUnit,
    Value<String>? icon,
    Value<bool>? isMaterialSymbol,
    Value<String>? colorKey,
    Value<String?>? photoPath,
    Value<String>? notes,
    Value<bool>? isPinned,
    Value<int>? sortOrder,
    Value<bool>? isArchived,
    Value<int?>? deletedAt,
    Value<String>? reminderOffsets,
    Value<int>? reminderHour,
    Value<int>? reminderMinute,
    Value<String?>? categoryId,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return DayEventsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      mode: mode ?? this.mode,
      sinceFlavor: sinceFlavor ?? this.sinceFlavor,
      targetDate: targetDate ?? this.targetDate,
      targetMinutes: targetMinutes ?? this.targetMinutes,
      includesTime: includesTime ?? this.includesTime,
      pinnedTimeZoneId: pinnedTimeZoneId ?? this.pinnedTimeZoneId,
      startDate: startDate ?? this.startDate,
      usualGapDays: usualGapDays ?? this.usualGapDays,
      repeatFrequency: repeatFrequency ?? this.repeatFrequency,
      customRepeatInterval: customRepeatInterval ?? this.customRepeatInterval,
      pastBehavior: pastBehavior ?? this.pastBehavior,
      displayUnit: displayUnit ?? this.displayUnit,
      icon: icon ?? this.icon,
      isMaterialSymbol: isMaterialSymbol ?? this.isMaterialSymbol,
      colorKey: colorKey ?? this.colorKey,
      photoPath: photoPath ?? this.photoPath,
      notes: notes ?? this.notes,
      isPinned: isPinned ?? this.isPinned,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
      deletedAt: deletedAt ?? this.deletedAt,
      reminderOffsets: reminderOffsets ?? this.reminderOffsets,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      categoryId: categoryId ?? this.categoryId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(
        $DayEventsTable.$convertermode.toSql(mode.value),
      );
    }
    if (sinceFlavor.present) {
      map['since_flavor'] = Variable<String>(
        $DayEventsTable.$convertersinceFlavor.toSql(sinceFlavor.value),
      );
    }
    if (targetDate.present) {
      map['target_date'] = Variable<String>(targetDate.value);
    }
    if (targetMinutes.present) {
      map['target_minutes'] = Variable<int>(targetMinutes.value);
    }
    if (includesTime.present) {
      map['includes_time'] = Variable<bool>(includesTime.value);
    }
    if (pinnedTimeZoneId.present) {
      map['pinned_time_zone_id'] = Variable<String>(pinnedTimeZoneId.value);
    }
    if (startDate.present) {
      map['start_date'] = Variable<String>(startDate.value);
    }
    if (usualGapDays.present) {
      map['usual_gap_days'] = Variable<int>(usualGapDays.value);
    }
    if (repeatFrequency.present) {
      map['repeat_frequency'] = Variable<String>(
        $DayEventsTable.$converterrepeatFrequency.toSql(repeatFrequency.value),
      );
    }
    if (customRepeatInterval.present) {
      map['custom_repeat_interval'] = Variable<int>(customRepeatInterval.value);
    }
    if (pastBehavior.present) {
      map['past_behavior'] = Variable<String>(
        $DayEventsTable.$converterpastBehavior.toSql(pastBehavior.value),
      );
    }
    if (displayUnit.present) {
      map['display_unit'] = Variable<String>(
        $DayEventsTable.$converterdisplayUnit.toSql(displayUnit.value),
      );
    }
    if (icon.present) {
      map['icon'] = Variable<String>(icon.value);
    }
    if (isMaterialSymbol.present) {
      map['is_material_symbol'] = Variable<bool>(isMaterialSymbol.value);
    }
    if (colorKey.present) {
      map['color_key'] = Variable<String>(colorKey.value);
    }
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isPinned.present) {
      map['is_pinned'] = Variable<bool>(isPinned.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<int>(deletedAt.value);
    }
    if (reminderOffsets.present) {
      map['reminder_offsets'] = Variable<String>(reminderOffsets.value);
    }
    if (reminderHour.present) {
      map['reminder_hour'] = Variable<int>(reminderHour.value);
    }
    if (reminderMinute.present) {
      map['reminder_minute'] = Variable<int>(reminderMinute.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayEventsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('mode: $mode, ')
          ..write('sinceFlavor: $sinceFlavor, ')
          ..write('targetDate: $targetDate, ')
          ..write('targetMinutes: $targetMinutes, ')
          ..write('includesTime: $includesTime, ')
          ..write('pinnedTimeZoneId: $pinnedTimeZoneId, ')
          ..write('startDate: $startDate, ')
          ..write('usualGapDays: $usualGapDays, ')
          ..write('repeatFrequency: $repeatFrequency, ')
          ..write('customRepeatInterval: $customRepeatInterval, ')
          ..write('pastBehavior: $pastBehavior, ')
          ..write('displayUnit: $displayUnit, ')
          ..write('icon: $icon, ')
          ..write('isMaterialSymbol: $isMaterialSymbol, ')
          ..write('colorKey: $colorKey, ')
          ..write('photoPath: $photoPath, ')
          ..write('notes: $notes, ')
          ..write('isPinned: $isPinned, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('reminderOffsets: $reminderOffsets, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('categoryId: $categoryId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResetLogsTable extends ResetLogs
    with TableInfo<$ResetLogsTable, ResetLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResetLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES day_events (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _resetAtMeta = const VerificationMeta(
    'resetAt',
  );
  @override
  late final GeneratedColumn<int> resetAt = GeneratedColumn<int>(
    'reset_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _resetLocalDateMeta = const VerificationMeta(
    'resetLocalDate',
  );
  @override
  late final GeneratedColumn<String> resetLocalDate = GeneratedColumn<String>(
    'reset_local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _previousStreakDaysMeta =
      const VerificationMeta('previousStreakDays');
  @override
  late final GeneratedColumn<int> previousStreakDays = GeneratedColumn<int>(
    'previous_streak_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventId,
    resetAt,
    resetLocalDate,
    previousStreakDays,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reset_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ResetLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('reset_at')) {
      context.handle(
        _resetAtMeta,
        resetAt.isAcceptableOrUnknown(data['reset_at']!, _resetAtMeta),
      );
    } else if (isInserting) {
      context.missing(_resetAtMeta);
    }
    if (data.containsKey('reset_local_date')) {
      context.handle(
        _resetLocalDateMeta,
        resetLocalDate.isAcceptableOrUnknown(
          data['reset_local_date']!,
          _resetLocalDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_resetLocalDateMeta);
    }
    if (data.containsKey('previous_streak_days')) {
      context.handle(
        _previousStreakDaysMeta,
        previousStreakDays.isAcceptableOrUnknown(
          data['previous_streak_days']!,
          _previousStreakDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_previousStreakDaysMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ResetLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ResetLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      resetAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reset_at'],
      )!,
      resetLocalDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reset_local_date'],
      )!,
      previousStreakDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_streak_days'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
    );
  }

  @override
  $ResetLogsTable createAlias(String alias) {
    return $ResetLogsTable(attachedDatabase, alias);
  }
}

class ResetLog extends DataClass implements Insertable<ResetLog> {
  final String id;
  final String eventId;
  final int resetAt;
  final String resetLocalDate;
  final int previousStreakDays;
  final String note;
  const ResetLog({
    required this.id,
    required this.eventId,
    required this.resetAt,
    required this.resetLocalDate,
    required this.previousStreakDays,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['event_id'] = Variable<String>(eventId);
    map['reset_at'] = Variable<int>(resetAt);
    map['reset_local_date'] = Variable<String>(resetLocalDate);
    map['previous_streak_days'] = Variable<int>(previousStreakDays);
    map['note'] = Variable<String>(note);
    return map;
  }

  ResetLogsCompanion toCompanion(bool nullToAbsent) {
    return ResetLogsCompanion(
      id: Value(id),
      eventId: Value(eventId),
      resetAt: Value(resetAt),
      resetLocalDate: Value(resetLocalDate),
      previousStreakDays: Value(previousStreakDays),
      note: Value(note),
    );
  }

  factory ResetLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ResetLog(
      id: serializer.fromJson<String>(json['id']),
      eventId: serializer.fromJson<String>(json['eventId']),
      resetAt: serializer.fromJson<int>(json['resetAt']),
      resetLocalDate: serializer.fromJson<String>(json['resetLocalDate']),
      previousStreakDays: serializer.fromJson<int>(json['previousStreakDays']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'eventId': serializer.toJson<String>(eventId),
      'resetAt': serializer.toJson<int>(resetAt),
      'resetLocalDate': serializer.toJson<String>(resetLocalDate),
      'previousStreakDays': serializer.toJson<int>(previousStreakDays),
      'note': serializer.toJson<String>(note),
    };
  }

  ResetLog copyWith({
    String? id,
    String? eventId,
    int? resetAt,
    String? resetLocalDate,
    int? previousStreakDays,
    String? note,
  }) => ResetLog(
    id: id ?? this.id,
    eventId: eventId ?? this.eventId,
    resetAt: resetAt ?? this.resetAt,
    resetLocalDate: resetLocalDate ?? this.resetLocalDate,
    previousStreakDays: previousStreakDays ?? this.previousStreakDays,
    note: note ?? this.note,
  );
  ResetLog copyWithCompanion(ResetLogsCompanion data) {
    return ResetLog(
      id: data.id.present ? data.id.value : this.id,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      resetAt: data.resetAt.present ? data.resetAt.value : this.resetAt,
      resetLocalDate: data.resetLocalDate.present
          ? data.resetLocalDate.value
          : this.resetLocalDate,
      previousStreakDays: data.previousStreakDays.present
          ? data.previousStreakDays.value
          : this.previousStreakDays,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ResetLog(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('resetAt: $resetAt, ')
          ..write('resetLocalDate: $resetLocalDate, ')
          ..write('previousStreakDays: $previousStreakDays, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    eventId,
    resetAt,
    resetLocalDate,
    previousStreakDays,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ResetLog &&
          other.id == this.id &&
          other.eventId == this.eventId &&
          other.resetAt == this.resetAt &&
          other.resetLocalDate == this.resetLocalDate &&
          other.previousStreakDays == this.previousStreakDays &&
          other.note == this.note);
}

class ResetLogsCompanion extends UpdateCompanion<ResetLog> {
  final Value<String> id;
  final Value<String> eventId;
  final Value<int> resetAt;
  final Value<String> resetLocalDate;
  final Value<int> previousStreakDays;
  final Value<String> note;
  final Value<int> rowid;
  const ResetLogsCompanion({
    this.id = const Value.absent(),
    this.eventId = const Value.absent(),
    this.resetAt = const Value.absent(),
    this.resetLocalDate = const Value.absent(),
    this.previousStreakDays = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ResetLogsCompanion.insert({
    required String id,
    required String eventId,
    required int resetAt,
    required String resetLocalDate,
    required int previousStreakDays,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       eventId = Value(eventId),
       resetAt = Value(resetAt),
       resetLocalDate = Value(resetLocalDate),
       previousStreakDays = Value(previousStreakDays);
  static Insertable<ResetLog> custom({
    Expression<String>? id,
    Expression<String>? eventId,
    Expression<int>? resetAt,
    Expression<String>? resetLocalDate,
    Expression<int>? previousStreakDays,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventId != null) 'event_id': eventId,
      if (resetAt != null) 'reset_at': resetAt,
      if (resetLocalDate != null) 'reset_local_date': resetLocalDate,
      if (previousStreakDays != null)
        'previous_streak_days': previousStreakDays,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ResetLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? eventId,
    Value<int>? resetAt,
    Value<String>? resetLocalDate,
    Value<int>? previousStreakDays,
    Value<String>? note,
    Value<int>? rowid,
  }) {
    return ResetLogsCompanion(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      resetAt: resetAt ?? this.resetAt,
      resetLocalDate: resetLocalDate ?? this.resetLocalDate,
      previousStreakDays: previousStreakDays ?? this.previousStreakDays,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (resetAt.present) {
      map['reset_at'] = Variable<int>(resetAt.value);
    }
    if (resetLocalDate.present) {
      map['reset_local_date'] = Variable<String>(resetLocalDate.value);
    }
    if (previousStreakDays.present) {
      map['previous_streak_days'] = Variable<int>(previousStreakDays.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResetLogsCompanion(')
          ..write('id: $id, ')
          ..write('eventId: $eventId, ')
          ..write('resetAt: $resetAt, ')
          ..write('resetLocalDate: $resetLocalDate, ')
          ..write('previousStreakDays: $previousStreakDays, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CheckInsTable extends CheckIns with TableInfo<$CheckInsTable, CheckIn> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CheckInsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES day_events (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _backfilledMeta = const VerificationMeta(
    'backfilled',
  );
  @override
  late final GeneratedColumn<bool> backfilled = GeneratedColumn<bool>(
    'backfilled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("backfilled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [eventId, date, createdAt, backfilled];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'check_ins';
  @override
  VerificationContext validateIntegrity(
    Insertable<CheckIn> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('backfilled')) {
      context.handle(
        _backfilledMeta,
        backfilled.isAcceptableOrUnknown(data['backfilled']!, _backfilledMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventId, date};
  @override
  CheckIn map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CheckIn(
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      backfilled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}backfilled'],
      )!,
    );
  }

  @override
  $CheckInsTable createAlias(String alias) {
    return $CheckInsTable(attachedDatabase, alias);
  }
}

class CheckIn extends DataClass implements Insertable<CheckIn> {
  final String eventId;
  final String date;
  final int createdAt;
  final bool backfilled;
  const CheckIn({
    required this.eventId,
    required this.date,
    required this.createdAt,
    required this.backfilled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['event_id'] = Variable<String>(eventId);
    map['date'] = Variable<String>(date);
    map['created_at'] = Variable<int>(createdAt);
    map['backfilled'] = Variable<bool>(backfilled);
    return map;
  }

  CheckInsCompanion toCompanion(bool nullToAbsent) {
    return CheckInsCompanion(
      eventId: Value(eventId),
      date: Value(date),
      createdAt: Value(createdAt),
      backfilled: Value(backfilled),
    );
  }

  factory CheckIn.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CheckIn(
      eventId: serializer.fromJson<String>(json['eventId']),
      date: serializer.fromJson<String>(json['date']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      backfilled: serializer.fromJson<bool>(json['backfilled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventId': serializer.toJson<String>(eventId),
      'date': serializer.toJson<String>(date),
      'createdAt': serializer.toJson<int>(createdAt),
      'backfilled': serializer.toJson<bool>(backfilled),
    };
  }

  CheckIn copyWith({
    String? eventId,
    String? date,
    int? createdAt,
    bool? backfilled,
  }) => CheckIn(
    eventId: eventId ?? this.eventId,
    date: date ?? this.date,
    createdAt: createdAt ?? this.createdAt,
    backfilled: backfilled ?? this.backfilled,
  );
  CheckIn copyWithCompanion(CheckInsCompanion data) {
    return CheckIn(
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      date: data.date.present ? data.date.value : this.date,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      backfilled: data.backfilled.present
          ? data.backfilled.value
          : this.backfilled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CheckIn(')
          ..write('eventId: $eventId, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt, ')
          ..write('backfilled: $backfilled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(eventId, date, createdAt, backfilled);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CheckIn &&
          other.eventId == this.eventId &&
          other.date == this.date &&
          other.createdAt == this.createdAt &&
          other.backfilled == this.backfilled);
}

class CheckInsCompanion extends UpdateCompanion<CheckIn> {
  final Value<String> eventId;
  final Value<String> date;
  final Value<int> createdAt;
  final Value<bool> backfilled;
  final Value<int> rowid;
  const CheckInsCompanion({
    this.eventId = const Value.absent(),
    this.date = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.backfilled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CheckInsCompanion.insert({
    required String eventId,
    required String date,
    required int createdAt,
    this.backfilled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : eventId = Value(eventId),
       date = Value(date),
       createdAt = Value(createdAt);
  static Insertable<CheckIn> custom({
    Expression<String>? eventId,
    Expression<String>? date,
    Expression<int>? createdAt,
    Expression<bool>? backfilled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventId != null) 'event_id': eventId,
      if (date != null) 'date': date,
      if (createdAt != null) 'created_at': createdAt,
      if (backfilled != null) 'backfilled': backfilled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CheckInsCompanion copyWith({
    Value<String>? eventId,
    Value<String>? date,
    Value<int>? createdAt,
    Value<bool>? backfilled,
    Value<int>? rowid,
  }) {
    return CheckInsCompanion(
      eventId: eventId ?? this.eventId,
      date: date ?? this.date,
      createdAt: createdAt ?? this.createdAt,
      backfilled: backfilled ?? this.backfilled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (backfilled.present) {
      map['backfilled'] = Variable<bool>(backfilled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CheckInsCompanion(')
          ..write('eventId: $eventId, ')
          ..write('date: $date, ')
          ..write('createdAt: $createdAt, ')
          ..write('backfilled: $backfilled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $EventCategoriesTable eventCategories = $EventCategoriesTable(
    this,
  );
  late final $DayEventsTable dayEvents = $DayEventsTable(this);
  late final $ResetLogsTable resetLogs = $ResetLogsTable(this);
  late final $CheckInsTable checkIns = $CheckInsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    eventCategories,
    dayEvents,
    resetLogs,
    checkIns,
    settings,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'day_events',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('reset_logs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'day_events',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('check_ins', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$EventCategoriesTableCreateCompanionBuilder =
    EventCategoriesCompanion Function({
      required String id,
      required String name,
      required String colorKey,
      required String icon,
      Value<int> sortOrder,
      Value<int> rowid,
    });
typedef $$EventCategoriesTableUpdateCompanionBuilder =
    EventCategoriesCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<String> colorKey,
      Value<String> icon,
      Value<int> sortOrder,
      Value<int> rowid,
    });

final class $$EventCategoriesTableReferences
    extends
        BaseReferences<_$AppDatabase, $EventCategoriesTable, EventCategory> {
  $$EventCategoriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$DayEventsTable, List<DayEvent>>
  _dayEventsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.dayEvents,
    aliasName: 'event_categories__id__day_events__category_id',
  );

  $$DayEventsTableProcessedTableManager get dayEventsRefs {
    final manager = $$DayEventsTableTableManager(
      $_db,
      $_db.dayEvents,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dayEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$EventCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $EventCategoriesTable> {
  $$EventCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorKey => $composableBuilder(
    column: $table.colorKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> dayEventsRefs(
    Expression<bool> Function($$DayEventsTableFilterComposer f) f,
  ) {
    final $$DayEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayEvents,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayEventsTableFilterComposer(
            $db: $db,
            $table: $db.dayEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EventCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $EventCategoriesTable> {
  $$EventCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorKey => $composableBuilder(
    column: $table.colorKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $EventCategoriesTable> {
  $$EventCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get colorKey =>
      $composableBuilder(column: $table.colorKey, builder: (column) => column);

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  Expression<T> dayEventsRefs<T extends Object>(
    Expression<T> Function($$DayEventsTableAnnotationComposer a) f,
  ) {
    final $$DayEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayEvents,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.dayEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$EventCategoriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EventCategoriesTable,
          EventCategory,
          $$EventCategoriesTableFilterComposer,
          $$EventCategoriesTableOrderingComposer,
          $$EventCategoriesTableAnnotationComposer,
          $$EventCategoriesTableCreateCompanionBuilder,
          $$EventCategoriesTableUpdateCompanionBuilder,
          (EventCategory, $$EventCategoriesTableReferences),
          EventCategory,
          PrefetchHooks Function({bool dayEventsRefs})
        > {
  $$EventCategoriesTableTableManager(
    _$AppDatabase db,
    $EventCategoriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventCategoriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> colorKey = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventCategoriesCompanion(
                id: id,
                name: name,
                colorKey: colorKey,
                icon: icon,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String colorKey,
                required String icon,
                Value<int> sortOrder = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventCategoriesCompanion.insert(
                id: id,
                name: name,
                colorKey: colorKey,
                icon: icon,
                sortOrder: sortOrder,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventCategoriesTable, EventCategory>(table),
                  $$EventCategoriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({dayEventsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (dayEventsRefs) db.dayEvents],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (dayEventsRefs)
                    await $_getPrefetchedDataByColumns<
                      EventCategory,
                      $EventCategoriesTable,
                      DayEvent,
                      $DayEventsTable
                    >(
                      currentTable: table,
                      referencedTable: $$EventCategoriesTableReferences
                          ._dayEventsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$EventCategoriesTableReferences(
                            db,
                            table,
                            p0,
                          ).dayEventsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'category_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$EventCategoriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EventCategoriesTable,
      EventCategory,
      $$EventCategoriesTableFilterComposer,
      $$EventCategoriesTableOrderingComposer,
      $$EventCategoriesTableAnnotationComposer,
      $$EventCategoriesTableCreateCompanionBuilder,
      $$EventCategoriesTableUpdateCompanionBuilder,
      (EventCategory, $$EventCategoriesTableReferences),
      EventCategory,
      PrefetchHooks Function({bool dayEventsRefs})
    >;
typedef $$DayEventsTableCreateCompanionBuilder = DayEventsCompanion Function({
  required String id,
  required String title,
  required EventMode mode,
  Value<SinceFlavor> sinceFlavor,
  required String targetDate,
  Value<int?> targetMinutes,
  Value<bool> includesTime,
  Value<String?> pinnedTimeZoneId,
  Value<String?> startDate,
  Value<int?> usualGapDays,
  Value<RepeatFrequency> repeatFrequency,
  Value<int?> customRepeatInterval,
  Value<PastBehavior> pastBehavior,
  Value<DisplayUnit> displayUnit,
  required String icon,
  Value<bool> isMaterialSymbol,
  required String colorKey,
  Value<String?> photoPath,
  Value<String> notes,
  Value<bool> isPinned,
  Value<int> sortOrder,
  Value<bool> isArchived,
  Value<int?> deletedAt,
  Value<String> reminderOffsets,
  Value<int> reminderHour,
  Value<int> reminderMinute,
  Value<String?> categoryId,
  required int createdAt,
  required int updatedAt,
  Value<int> rowid,
});
typedef $$DayEventsTableUpdateCompanionBuilder = DayEventsCompanion Function({
  Value<String> id,
  Value<String> title,
  Value<EventMode> mode,
  Value<SinceFlavor> sinceFlavor,
  Value<String> targetDate,
  Value<int?> targetMinutes,
  Value<bool> includesTime,
  Value<String?> pinnedTimeZoneId,
  Value<String?> startDate,
  Value<int?> usualGapDays,
  Value<RepeatFrequency> repeatFrequency,
  Value<int?> customRepeatInterval,
  Value<PastBehavior> pastBehavior,
  Value<DisplayUnit> displayUnit,
  Value<String> icon,
  Value<bool> isMaterialSymbol,
  Value<String> colorKey,
  Value<String?> photoPath,
  Value<String> notes,
  Value<bool> isPinned,
  Value<int> sortOrder,
  Value<bool> isArchived,
  Value<int?> deletedAt,
  Value<String> reminderOffsets,
  Value<int> reminderHour,
  Value<int> reminderMinute,
  Value<String?> categoryId,
  Value<int> createdAt,
  Value<int> updatedAt,
  Value<int> rowid,
});

final class $$DayEventsTableReferences
    extends BaseReferences<_$AppDatabase, $DayEventsTable, DayEvent> {
  $$DayEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $EventCategoriesTable _categoryIdTable(_$AppDatabase db) => db
      .eventCategories
      .createAlias('day_events__category_id__event_categories__id');

  $$EventCategoriesTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$EventCategoriesTableTableManager(
      $_db,
      $_db.eventCategories,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ResetLogsTable, List<ResetLog>>
  _resetLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.resetLogs,
    aliasName: 'day_events__id__reset_logs__event_id',
  );

  $$ResetLogsTableProcessedTableManager get resetLogsRefs {
    final manager = $$ResetLogsTableTableManager(
      $_db,
      $_db.resetLogs,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_resetLogsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CheckInsTable, List<CheckIn>> _checkInsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.checkIns,
    aliasName: 'day_events__id__check_ins__event_id',
  );

  $$CheckInsTableProcessedTableManager get checkInsRefs {
    final manager = $$CheckInsTableTableManager(
      $_db,
      $_db.checkIns,
    ).filter((f) => f.eventId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_checkInsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DayEventsTableFilterComposer
    extends Composer<_$AppDatabase, $DayEventsTable> {
  $$DayEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EventMode, EventMode, String> get mode =>
      $composableBuilder(
        column: $table.mode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<SinceFlavor, SinceFlavor, String>
  get sinceFlavor => $composableBuilder(
    column: $table.sinceFlavor,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get includesTime => $composableBuilder(
    column: $table.includesTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinnedTimeZoneId => $composableBuilder(
    column: $table.pinnedTimeZoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usualGapDays => $composableBuilder(
    column: $table.usualGapDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RepeatFrequency, RepeatFrequency, String>
  get repeatFrequency => $composableBuilder(
    column: $table.repeatFrequency,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get customRepeatInterval => $composableBuilder(
    column: $table.customRepeatInterval,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<PastBehavior, PastBehavior, String>
  get pastBehavior => $composableBuilder(
    column: $table.pastBehavior,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DisplayUnit, DisplayUnit, String>
  get displayUnit => $composableBuilder(
    column: $table.displayUnit,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isMaterialSymbol => $composableBuilder(
    column: $table.isMaterialSymbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorKey => $composableBuilder(
    column: $table.colorKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reminderOffsets => $composableBuilder(
    column: $table.reminderOffsets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$EventCategoriesTableFilterComposer get categoryId {
    final $$EventCategoriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.eventCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventCategoriesTableFilterComposer(
            $db: $db,
            $table: $db.eventCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> resetLogsRefs(
    Expression<bool> Function($$ResetLogsTableFilterComposer f) f,
  ) {
    final $$ResetLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.resetLogs,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResetLogsTableFilterComposer(
            $db: $db,
            $table: $db.resetLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> checkInsRefs(
    Expression<bool> Function($$CheckInsTableFilterComposer f) f,
  ) {
    final $$CheckInsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checkIns,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckInsTableFilterComposer(
            $db: $db,
            $table: $db.checkIns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DayEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $DayEventsTable> {
  $$DayEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sinceFlavor => $composableBuilder(
    column: $table.sinceFlavor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get includesTime => $composableBuilder(
    column: $table.includesTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinnedTimeZoneId => $composableBuilder(
    column: $table.pinnedTimeZoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startDate => $composableBuilder(
    column: $table.startDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usualGapDays => $composableBuilder(
    column: $table.usualGapDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get repeatFrequency => $composableBuilder(
    column: $table.repeatFrequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get customRepeatInterval => $composableBuilder(
    column: $table.customRepeatInterval,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pastBehavior => $composableBuilder(
    column: $table.pastBehavior,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayUnit => $composableBuilder(
    column: $table.displayUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icon => $composableBuilder(
    column: $table.icon,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isMaterialSymbol => $composableBuilder(
    column: $table.isMaterialSymbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorKey => $composableBuilder(
    column: $table.colorKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPinned => $composableBuilder(
    column: $table.isPinned,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reminderOffsets => $composableBuilder(
    column: $table.reminderOffsets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$EventCategoriesTableOrderingComposer get categoryId {
    final $$EventCategoriesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.eventCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventCategoriesTableOrderingComposer(
            $db: $db,
            $table: $db.eventCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DayEventsTable> {
  $$DayEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EventMode, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SinceFlavor, String> get sinceFlavor =>
      $composableBuilder(
        column: $table.sinceFlavor,
        builder: (column) => column,
      );

  GeneratedColumn<String> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetMinutes => $composableBuilder(
    column: $table.targetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get includesTime => $composableBuilder(
    column: $table.includesTime,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pinnedTimeZoneId => $composableBuilder(
    column: $table.pinnedTimeZoneId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get startDate =>
      $composableBuilder(column: $table.startDate, builder: (column) => column);

  GeneratedColumn<int> get usualGapDays => $composableBuilder(
    column: $table.usualGapDays,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<RepeatFrequency, String>
  get repeatFrequency => $composableBuilder(
    column: $table.repeatFrequency,
    builder: (column) => column,
  );

  GeneratedColumn<int> get customRepeatInterval => $composableBuilder(
    column: $table.customRepeatInterval,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<PastBehavior, String> get pastBehavior =>
      $composableBuilder(
        column: $table.pastBehavior,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DisplayUnit, String> get displayUnit =>
      $composableBuilder(
        column: $table.displayUnit,
        builder: (column) => column,
      );

  GeneratedColumn<String> get icon =>
      $composableBuilder(column: $table.icon, builder: (column) => column);

  GeneratedColumn<bool> get isMaterialSymbol => $composableBuilder(
    column: $table.isMaterialSymbol,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorKey =>
      $composableBuilder(column: $table.colorKey, builder: (column) => column);

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isPinned =>
      $composableBuilder(column: $table.isPinned, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<int> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get reminderOffsets => $composableBuilder(
    column: $table.reminderOffsets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$EventCategoriesTableAnnotationComposer get categoryId {
    final $$EventCategoriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.categoryId,
      referencedTable: $db.eventCategories,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventCategoriesTableAnnotationComposer(
            $db: $db,
            $table: $db.eventCategories,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> resetLogsRefs<T extends Object>(
    Expression<T> Function($$ResetLogsTableAnnotationComposer a) f,
  ) {
    final $$ResetLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.resetLogs,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResetLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.resetLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> checkInsRefs<T extends Object>(
    Expression<T> Function($$CheckInsTableAnnotationComposer a) f,
  ) {
    final $$CheckInsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.checkIns,
      getReferencedColumn: (t) => t.eventId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CheckInsTableAnnotationComposer(
            $db: $db,
            $table: $db.checkIns,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DayEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DayEventsTable,
          DayEvent,
          $$DayEventsTableFilterComposer,
          $$DayEventsTableOrderingComposer,
          $$DayEventsTableAnnotationComposer,
          $$DayEventsTableCreateCompanionBuilder,
          $$DayEventsTableUpdateCompanionBuilder,
          (DayEvent, $$DayEventsTableReferences),
          DayEvent,
          PrefetchHooks Function({
            bool categoryId,
            bool resetLogsRefs,
            bool checkInsRefs,
          })
        > {
  $$DayEventsTableTableManager(_$AppDatabase db, $DayEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<EventMode> mode = const Value.absent(),
                Value<SinceFlavor> sinceFlavor = const Value.absent(),
                Value<String> targetDate = const Value.absent(),
                Value<int?> targetMinutes = const Value.absent(),
                Value<bool> includesTime = const Value.absent(),
                Value<String?> pinnedTimeZoneId = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<int?> usualGapDays = const Value.absent(),
                Value<RepeatFrequency> repeatFrequency = const Value.absent(),
                Value<int?> customRepeatInterval = const Value.absent(),
                Value<PastBehavior> pastBehavior = const Value.absent(),
                Value<DisplayUnit> displayUnit = const Value.absent(),
                Value<String> icon = const Value.absent(),
                Value<bool> isMaterialSymbol = const Value.absent(),
                Value<String> colorKey = const Value.absent(),
                Value<String?> photoPath = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> reminderOffsets = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayEventsCompanion(
                id: id,
                title: title,
                mode: mode,
                sinceFlavor: sinceFlavor,
                targetDate: targetDate,
                targetMinutes: targetMinutes,
                includesTime: includesTime,
                pinnedTimeZoneId: pinnedTimeZoneId,
                startDate: startDate,
                usualGapDays: usualGapDays,
                repeatFrequency: repeatFrequency,
                customRepeatInterval: customRepeatInterval,
                pastBehavior: pastBehavior,
                displayUnit: displayUnit,
                icon: icon,
                isMaterialSymbol: isMaterialSymbol,
                colorKey: colorKey,
                photoPath: photoPath,
                notes: notes,
                isPinned: isPinned,
                sortOrder: sortOrder,
                isArchived: isArchived,
                deletedAt: deletedAt,
                reminderOffsets: reminderOffsets,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                categoryId: categoryId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required EventMode mode,
                Value<SinceFlavor> sinceFlavor = const Value.absent(),
                required String targetDate,
                Value<int?> targetMinutes = const Value.absent(),
                Value<bool> includesTime = const Value.absent(),
                Value<String?> pinnedTimeZoneId = const Value.absent(),
                Value<String?> startDate = const Value.absent(),
                Value<int?> usualGapDays = const Value.absent(),
                Value<RepeatFrequency> repeatFrequency = const Value.absent(),
                Value<int?> customRepeatInterval = const Value.absent(),
                Value<PastBehavior> pastBehavior = const Value.absent(),
                Value<DisplayUnit> displayUnit = const Value.absent(),
                required String icon,
                Value<bool> isMaterialSymbol = const Value.absent(),
                required String colorKey,
                Value<String?> photoPath = const Value.absent(),
                Value<String> notes = const Value.absent(),
                Value<bool> isPinned = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<int?> deletedAt = const Value.absent(),
                Value<String> reminderOffsets = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                required int createdAt,
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => DayEventsCompanion.insert(
                id: id,
                title: title,
                mode: mode,
                sinceFlavor: sinceFlavor,
                targetDate: targetDate,
                targetMinutes: targetMinutes,
                includesTime: includesTime,
                pinnedTimeZoneId: pinnedTimeZoneId,
                startDate: startDate,
                usualGapDays: usualGapDays,
                repeatFrequency: repeatFrequency,
                customRepeatInterval: customRepeatInterval,
                pastBehavior: pastBehavior,
                displayUnit: displayUnit,
                icon: icon,
                isMaterialSymbol: isMaterialSymbol,
                colorKey: colorKey,
                photoPath: photoPath,
                notes: notes,
                isPinned: isPinned,
                sortOrder: sortOrder,
                isArchived: isArchived,
                deletedAt: deletedAt,
                reminderOffsets: reminderOffsets,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                categoryId: categoryId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayEventsTable, DayEvent>(table),
                  $$DayEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                resetLogsRefs = false,
                checkInsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (resetLogsRefs) db.resetLogs,
                    if (checkInsRefs) db.checkIns,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$DayEventsTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$DayEventsTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (resetLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          DayEvent,
                          $DayEventsTable,
                          ResetLog,
                          $ResetLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DayEventsTableReferences
                              ._resetLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DayEventsTableReferences(
                                db,
                                table,
                                p0,
                              ).resetLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                      if (checkInsRefs)
                        await $_getPrefetchedDataByColumns<
                          DayEvent,
                          $DayEventsTable,
                          CheckIn,
                          $CheckInsTable
                        >(
                          currentTable: table,
                          referencedTable: $$DayEventsTableReferences
                              ._checkInsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DayEventsTableReferences(
                                db,
                                table,
                                p0,
                              ).checkInsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'event_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DayEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DayEventsTable,
      DayEvent,
      $$DayEventsTableFilterComposer,
      $$DayEventsTableOrderingComposer,
      $$DayEventsTableAnnotationComposer,
      $$DayEventsTableCreateCompanionBuilder,
      $$DayEventsTableUpdateCompanionBuilder,
      (DayEvent, $$DayEventsTableReferences),
      DayEvent,
      PrefetchHooks Function({
        bool categoryId,
        bool resetLogsRefs,
        bool checkInsRefs,
      })
    >;
typedef $$ResetLogsTableCreateCompanionBuilder = ResetLogsCompanion Function({
  required String id,
  required String eventId,
  required int resetAt,
  required String resetLocalDate,
  required int previousStreakDays,
  Value<String> note,
  Value<int> rowid,
});
typedef $$ResetLogsTableUpdateCompanionBuilder = ResetLogsCompanion Function({
  Value<String> id,
  Value<String> eventId,
  Value<int> resetAt,
  Value<String> resetLocalDate,
  Value<int> previousStreakDays,
  Value<String> note,
  Value<int> rowid,
});

final class $$ResetLogsTableReferences
    extends BaseReferences<_$AppDatabase, $ResetLogsTable, ResetLog> {
  $$ResetLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DayEventsTable _eventIdTable(_$AppDatabase db) =>
      db.dayEvents.createAlias('reset_logs__event_id__day_events__id');

  $$DayEventsTableProcessedTableManager get eventId {
    final $_column = $_itemColumn<String>('event_id')!;

    final manager = $$DayEventsTableTableManager(
      $_db,
      $_db.dayEvents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ResetLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ResetLogsTable> {
  $$ResetLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get resetAt => $composableBuilder(
    column: $table.resetAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get resetLocalDate => $composableBuilder(
    column: $table.resetLocalDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousStreakDays => $composableBuilder(
    column: $table.previousStreakDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$DayEventsTableFilterComposer get eventId {
    final $$DayEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.dayEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayEventsTableFilterComposer(
            $db: $db,
            $table: $db.dayEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResetLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ResetLogsTable> {
  $$ResetLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get resetAt => $composableBuilder(
    column: $table.resetAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get resetLocalDate => $composableBuilder(
    column: $table.resetLocalDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousStreakDays => $composableBuilder(
    column: $table.previousStreakDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$DayEventsTableOrderingComposer get eventId {
    final $$DayEventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.dayEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayEventsTableOrderingComposer(
            $db: $db,
            $table: $db.dayEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResetLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ResetLogsTable> {
  $$ResetLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get resetAt =>
      $composableBuilder(column: $table.resetAt, builder: (column) => column);

  GeneratedColumn<String> get resetLocalDate => $composableBuilder(
    column: $table.resetLocalDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousStreakDays => $composableBuilder(
    column: $table.previousStreakDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$DayEventsTableAnnotationComposer get eventId {
    final $$DayEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.dayEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.dayEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResetLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ResetLogsTable,
          ResetLog,
          $$ResetLogsTableFilterComposer,
          $$ResetLogsTableOrderingComposer,
          $$ResetLogsTableAnnotationComposer,
          $$ResetLogsTableCreateCompanionBuilder,
          $$ResetLogsTableUpdateCompanionBuilder,
          (ResetLog, $$ResetLogsTableReferences),
          ResetLog,
          PrefetchHooks Function({bool eventId})
        > {
  $$ResetLogsTableTableManager(_$AppDatabase db, $ResetLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResetLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ResetLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ResetLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<int> resetAt = const Value.absent(),
                Value<String> resetLocalDate = const Value.absent(),
                Value<int> previousStreakDays = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResetLogsCompanion(
                id: id,
                eventId: eventId,
                resetAt: resetAt,
                resetLocalDate: resetLocalDate,
                previousStreakDays: previousStreakDays,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String eventId,
                required int resetAt,
                required String resetLocalDate,
                required int previousStreakDays,
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResetLogsCompanion.insert(
                id: id,
                eventId: eventId,
                resetAt: resetAt,
                resetLocalDate: resetLocalDate,
                previousStreakDays: previousStreakDays,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ResetLogsTable, ResetLog>(table),
                  $$ResetLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.eventId,
                        referencedTable: $$ResetLogsTableReferences
                            ._eventIdTable(db),
                        referencedColumn: $$ResetLogsTableReferences
                            ._eventIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ResetLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ResetLogsTable,
      ResetLog,
      $$ResetLogsTableFilterComposer,
      $$ResetLogsTableOrderingComposer,
      $$ResetLogsTableAnnotationComposer,
      $$ResetLogsTableCreateCompanionBuilder,
      $$ResetLogsTableUpdateCompanionBuilder,
      (ResetLog, $$ResetLogsTableReferences),
      ResetLog,
      PrefetchHooks Function({bool eventId})
    >;
typedef $$CheckInsTableCreateCompanionBuilder = CheckInsCompanion Function({
  required String eventId,
  required String date,
  required int createdAt,
  Value<bool> backfilled,
  Value<int> rowid,
});
typedef $$CheckInsTableUpdateCompanionBuilder = CheckInsCompanion Function({
  Value<String> eventId,
  Value<String> date,
  Value<int> createdAt,
  Value<bool> backfilled,
  Value<int> rowid,
});

final class $$CheckInsTableReferences
    extends BaseReferences<_$AppDatabase, $CheckInsTable, CheckIn> {
  $$CheckInsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DayEventsTable _eventIdTable(_$AppDatabase db) =>
      db.dayEvents.createAlias('check_ins__event_id__day_events__id');

  $$DayEventsTableProcessedTableManager get eventId {
    final $_column = $_itemColumn<String>('event_id')!;

    final manager = $$DayEventsTableTableManager(
      $_db,
      $_db.dayEvents,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_eventIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CheckInsTableFilterComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get backfilled => $composableBuilder(
    column: $table.backfilled,
    builder: (column) => ColumnFilters(column),
  );

  $$DayEventsTableFilterComposer get eventId {
    final $$DayEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.dayEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayEventsTableFilterComposer(
            $db: $db,
            $table: $db.dayEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CheckInsTableOrderingComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get backfilled => $composableBuilder(
    column: $table.backfilled,
    builder: (column) => ColumnOrderings(column),
  );

  $$DayEventsTableOrderingComposer get eventId {
    final $$DayEventsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.dayEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayEventsTableOrderingComposer(
            $db: $db,
            $table: $db.dayEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CheckInsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CheckInsTable> {
  $$CheckInsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get backfilled => $composableBuilder(
    column: $table.backfilled,
    builder: (column) => column,
  );

  $$DayEventsTableAnnotationComposer get eventId {
    final $$DayEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.eventId,
      referencedTable: $db.dayEvents,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.dayEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CheckInsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CheckInsTable,
          CheckIn,
          $$CheckInsTableFilterComposer,
          $$CheckInsTableOrderingComposer,
          $$CheckInsTableAnnotationComposer,
          $$CheckInsTableCreateCompanionBuilder,
          $$CheckInsTableUpdateCompanionBuilder,
          (CheckIn, $$CheckInsTableReferences),
          CheckIn,
          PrefetchHooks Function({bool eventId})
        > {
  $$CheckInsTableTableManager(_$AppDatabase db, $CheckInsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CheckInsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CheckInsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CheckInsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventId = const Value.absent(),
                Value<String> date = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<bool> backfilled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckInsCompanion(
                eventId: eventId,
                date: date,
                createdAt: createdAt,
                backfilled: backfilled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventId,
                required String date,
                required int createdAt,
                Value<bool> backfilled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CheckInsCompanion.insert(
                eventId: eventId,
                date: date,
                createdAt: createdAt,
                backfilled: backfilled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CheckInsTable, CheckIn>(table),
                  $$CheckInsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({eventId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (eventId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.eventId,
                        referencedTable: $$CheckInsTableReferences
                            ._eventIdTable(db),
                        referencedColumn: $$CheckInsTableReferences
                            ._eventIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$CheckInsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CheckInsTable,
      CheckIn,
      $$CheckInsTableFilterComposer,
      $$CheckInsTableOrderingComposer,
      $$CheckInsTableAnnotationComposer,
      $$CheckInsTableCreateCompanionBuilder,
      $$CheckInsTableUpdateCompanionBuilder,
      (CheckIn, $$CheckInsTableReferences),
      CheckIn,
      PrefetchHooks Function({bool eventId})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$EventCategoriesTableTableManager get eventCategories =>
      $$EventCategoriesTableTableManager(_db, _db.eventCategories);
  $$DayEventsTableTableManager get dayEvents =>
      $$DayEventsTableTableManager(_db, _db.dayEvents);
  $$ResetLogsTableTableManager get resetLogs =>
      $$ResetLogsTableTableManager(_db, _db.resetLogs);
  $$CheckInsTableTableManager get checkIns =>
      $$CheckInsTableTableManager(_db, _db.checkIns);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
