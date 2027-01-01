import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';

import '../../app/providers.dart';
import '../../core/database/app_database.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/daycount_theme.dart';
import '../../core/design_system/tear_off_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';
import '../../core/models/presets.dart';

const _kUntilReminderOffsets = [
  (days: 0, label: 'On the day'),
  (days: 1, label: '1 day before'),
  (days: 3, label: '3 days before'),
  (days: 7, label: '1 week before'),
  (days: 30, label: '1 month before'),
];

const _kMaintenanceReminderOffsets = [
  (days: 0, label: 'When due (at gap)'),
  (days: -3, label: '3 days overdue'),
];

class AddEditEventSheet extends ConsumerStatefulWidget {
  const AddEditEventSheet({
    super.key,
    this.existingEvent,
    this.initialMode,
    this.initialPreset,
    this.isOnboarding = false,
  });

  final DayEvent? existingEvent;
  final EventMode? initialMode;
  final EventPreset? initialPreset;
  final bool isOnboarding;

  static Future<DayEvent?> show(
    BuildContext context, {
    DayEvent? existingEvent,
    EventMode? initialMode,
    EventPreset? initialPreset,
    bool isOnboarding = false,
  }) {
    return showModalBottomSheet<DayEvent>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.94,
        child: AddEditEventSheet(
          existingEvent: existingEvent,
          initialMode: initialMode,
          initialPreset: initialPreset,
          isOnboarding: isOnboarding,
        ),
      ),
    );
  }

  @override
  ConsumerState<AddEditEventSheet> createState() => _AddEditEventSheetState();
}

class _AddEditEventSheetState extends ConsumerState<AddEditEventSheet> {
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  final _usualGapController = TextEditingController();
  final _customIntervalController = TextEditingController(text: '14');

  late EventMode _mode;
  late bool _modeLocked;
  late SinceFlavor _sinceFlavor;
  late LocalDate _targetDate;
  bool _includesTime = false;
  TimeOfDay _targetTime = const TimeOfDay(hour: 9, minute: 0);
  RepeatFrequency _repeat = RepeatFrequency.none;
  PastBehavior _pastBehavior = PastBehavior.countUp;
  DisplayUnit _displayUnit = DisplayUnit.days;
  String _icon = 'calendar';
  String _colorKey = 'ink';
  String? _photoPath;
  String? _categoryId;
  String? _pinnedTimeZoneId;
  bool _isPinned = false;
  List<int> _reminderOffsets = [];
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  bool _dirty = false;
  bool _saving = false;
  bool _notificationDeniedWarning = false;

  bool get _isEditing => widget.existingEvent != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existingEvent;
    final today = LocalDate.fromDateTime(DateTime.now());
    if (e != null) {
      _titleController.text = e.title;
      _notesController.text = e.notes;
      _mode = e.mode;
      _modeLocked = true;
      _sinceFlavor = e.sinceFlavor;
      _targetDate = LocalDate.parse(e.targetDate);
      _includesTime = e.includesTime;
      if (e.targetMinutes != null) {
        _targetTime = TimeOfDay(
          hour: e.targetMinutes! ~/ 60,
          minute: e.targetMinutes! % 60,
        );
      }
      _repeat = e.repeatFrequency;
      _pastBehavior = e.pastBehavior;
      _displayUnit = e.displayUnit;
      _icon = e.icon;
      _colorKey = e.colorKey;
      _photoPath = e.photoPath;
      _categoryId = e.categoryId;
      _pinnedTimeZoneId = e.pinnedTimeZoneId;
      _isPinned = e.isPinned;
      _usualGapController.text = e.usualGapDays?.toString() ?? '';
      _customIntervalController.text =
          (e.customRepeatInterval ?? 14).toString();
      _reminderOffsets = AppDatabase.parseReminderOffsets(e.reminderOffsets);
      _reminderTime = TimeOfDay(hour: e.reminderHour, minute: e.reminderMinute);
    } else if (widget.initialPreset != null) {
      _applyPreset(widget.initialPreset!, markDirty: false);
    } else {
      _mode = widget.initialMode ?? EventMode.until;
      _modeLocked = widget.initialMode != null;
      _sinceFlavor = SinceFlavor.milestone;
      _targetDate =
          _mode == EventMode.until ? today.addDays(14) : today.addDays(-1);
      final settings = ref.read(appSettingsProvider);
      _displayUnit = settings.defaultDisplayUnit;
      _reminderTime = TimeOfDay(
        hour: settings.defaultReminderHour,
        minute: settings.defaultReminderMinute,
      );
    }

    _titleController.addListener(() {
      if (!_dirty) setState(() => _dirty = true);
    });
    _notesController.addListener(() {
      if (!_dirty) setState(() => _dirty = true);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _usualGapController.dispose();
    _customIntervalController.dispose();
    super.dispose();
  }

  void _applyPreset(EventPreset preset, {bool markDirty = true}) {
    final today = LocalDate.fromDateTime(DateTime.now());
    setState(() {
      if (preset.suggestedTitle.isNotEmpty) {
        _titleController.text = preset.suggestedTitle;
      }
      _icon = preset.icon;
      _colorKey = preset.colorKey;
      _mode = preset.mode;
      _modeLocked = false;
      _sinceFlavor = preset.sinceFlavor;
      _repeat = preset.repeatFrequency;
      _pastBehavior = preset.repeatFrequency != RepeatFrequency.none
          ? PastBehavior.rollOver
          : PastBehavior.countUp;
      _targetDate = today.addDays(preset.defaultDaysOffset);
      _usualGapController.text = preset.usualGapDays?.toString() ?? '';
      _categoryId = preset.categoryId;
      _reminderOffsets = [];
      if (markDirty) _dirty = true;
    });
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('You have unsaved changes to this date.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Keep editing'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Discard', style: TextStyle(color: ctx.dc.error)),
          ),
        ],
      ),
    );
    return res ?? false;
  }

  Future<void> _pickDate() async {
    final initial =
        DateTime(_targetDate.year, _targetDate.month, _targetDate.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: DateTime(2150),
    );
    if (picked == null) return;
    final next = LocalDate.fromDateTime(picked);
    final today = LocalDate.fromDateTime(DateTime.now());
    setState(() {
      _targetDate = next;
      _dirty = true;
      if (!_modeLocked) {
        _mode = next < today ? EventMode.since : EventMode.until;
      }
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _targetTime,
    );
    if (picked != null) {
      setState(() {
        _targetTime = picked;
        _dirty = true;
      });
    }
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null) {
      setState(() {
        _reminderTime = picked;
        _dirty = true;
      });
    }
  }

  Future<void> _toggleReminderOffset(int offset) async {
    final turningOn = !_reminderOffsets.contains(offset);
    if (turningOn && _reminderOffsets.isEmpty) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Enable reminder?'),
          content: const Text(
            "We'll only notify you for reminders you turn on.",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Not now'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: const Text('Continue'),
            ),
          ],
        ),
      );
      if (proceed != true) return;
      final granted = await ref
          .read(reminderSchedulerProvider)
          .requestNotificationPermission();
      if (!granted && mounted) {
        setState(() => _notificationDeniedWarning = true);
      }
    }
    setState(() {
      if (turningOn) {
        _reminderOffsets = [..._reminderOffsets, offset];
      } else {
        _reminderOffsets = _reminderOffsets.where((o) => o != offset).toList();
      }
      _dirty = true;
    });
  }

  Future<void> _pickPhoto() async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 85,
      );
      if (file == null) return;
      final appDir = await getApplicationDocumentsDirectory();
      final photosDir = Directory('${appDir.path}/event_photos');
      if (!photosDir.existsSync()) photosDir.createSync(recursive: true);
      final dest = File('${photosDir.path}/${kUuid.v4()}.jpg');
      await File(file.path).copy(dest.path);
      setState(() {
        _photoPath = dest.path;
        _dirty = true;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not attach photo: $e')),
      );
    }
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty || _saving) return;
    setState(() => _saving = true);

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final today = LocalDate.fromDateTime(DateTime.now());
    final existing = widget.existingEvent;
    final id = existing?.id ?? kUuid.v4();
    final usualGap = int.tryParse(_usualGapController.text.trim());
    final customInterval = int.tryParse(_customIntervalController.text.trim());

    final companion = DayEventsCompanion.insert(
      id: id,
      title: title,
      mode: _mode,
      sinceFlavor: Value(_sinceFlavor),
      targetDate: _targetDate.toIsoString(),
      targetMinutes: Value(
        _includesTime ? _targetTime.hour * 60 + _targetTime.minute : null,
      ),
      includesTime: Value(_includesTime),
      pinnedTimeZoneId: Value(_pinnedTimeZoneId),
      startDate: Value(
        existing?.startDate ??
            (_mode == EventMode.until && _targetDate > today
                ? today.toIsoString()
                : null),
      ),
      usualGapDays: Value(
        _mode == EventMode.since && _sinceFlavor == SinceFlavor.maintenance
            ? usualGap
            : null,
      ),
      repeatFrequency: Value(_repeat),
      customRepeatInterval: Value(
        _repeat == RepeatFrequency.customDays
            ? (customInterval ?? 14).clamp(1, 36500)
            : null,
      ),
      pastBehavior: Value(_pastBehavior),
      displayUnit: Value(_displayUnit),
      icon: _icon,
      colorKey: _colorKey,
      photoPath: Value(_photoPath),
      notes: Value(_notesController.text.trim()),
      isPinned: Value(_isPinned),
      sortOrder: Value(existing?.sortOrder ?? 0),
      isArchived: Value(existing?.isArchived ?? false),
      reminderOffsets: Value(jsonEncode(_reminderOffsets)),
      reminderHour: Value(_reminderTime.hour),
      reminderMinute: Value(_reminderTime.minute),
      categoryId: Value(_categoryId),
      createdAt: existing?.createdAt ?? nowMs,
      updatedAt: nowMs,
    );

    final actions = ref.read(dayCountActionsProvider);
    await actions.upsertEvent(companion);
    if (widget.isOnboarding) {
      await actions.setSetting('onboardingCompleted', 'true');
    } else if (!_isEditing) {
      await actions.maybePromptInAppReview();
    }

    HapticFeedback.lightImpact();
    final saved = await ref.read(databaseProvider).getEventById(id);
    if (mounted) Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final canSave = _titleController.text.trim().isNotEmpty && !_saving;
    final dateText = DateFormat('EEEE, d MMMM y').format(
      DateTime(_targetDate.year, _targetDate.month, _targetDate.day),
    );
    final reminderChoices = (_mode == EventMode.since &&
            _sinceFlavor == SinceFlavor.maintenance)
        ? _kMaintenanceReminderOffsets
        : _kUntilReminderOffsets;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && context.mounted) Navigator.of(context).pop();
      },
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.sm,
              0,
              AppSpacing.sm,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                TextButton(
                  onPressed: () async {
                    if (await _confirmDiscard() && context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  child: Text(
                    'Cancel',
                    style: AppTypography.labelLarge(dc.inkSecondary),
                  ),
                ),
                const Spacer(),
                Text(
                  _isEditing ? 'Edit date' : 'New date',
                  style: AppTypography.headlineSmall(dc.ink),
                ),
                const Spacer(),
                TextButton(
                  onPressed: canSave ? _save : null,
                  child: Text(
                    'Save',
                    style: AppTypography.labelLarge(
                      canSave ? dc.ink : dc.inkTertiary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const HairlineDivider(),
          Expanded(
            child: ListView(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.screen,
                AppSpacing.lg,
                AppSpacing.screen,
                MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xxl,
              ),
              children: [
                if (!_isEditing) ...[
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: kEventPresets.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (_, idx) {
                        final p = kEventPresets[idx];
                        return InkWell(
                          borderRadius: AppRadii.tileRadius,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _applyPreset(p);
                          },
                          child: Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: AppRadii.tileRadius,
                              border: Border.all(color: dc.hairline),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppIcon(p.icon, size: 16, color: dc.ink),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  p.label,
                                  style: AppTypography.bodyMedium(dc.ink),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],

                // Mode underline tabs
                Row(
                  children: [
                    _ModeTab(
                      label: 'Days until',
                      selected: _mode == EventMode.until,
                      onTap: () => setState(() {
                        _mode = EventMode.until;
                        _modeLocked = true;
                        _dirty = true;
                      }),
                    ),
                    const SizedBox(width: AppSpacing.xl),
                    _ModeTab(
                      label: 'Days since',
                      selected: _mode == EventMode.since,
                      onTap: () => setState(() {
                        _mode = EventMode.since;
                        _modeLocked = true;
                        _dirty = true;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),

                // Large borderless underline title field
                TextField(
                  controller: _titleController,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  style: AppTypography.headlineSmall(dc.ink),
                  decoration: const InputDecoration(
                    hintText: 'What are you counting?',
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // Date row
                InkWell(
                  onTap: _pickDate,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                    child: Row(
                      children: [
                        Icon(LucideIcons.calendar, size: 20, color: dc.ink),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            dateText,
                            style: AppTypography.titleMedium(dc.ink),
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 18,
                          color: dc.inkSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
                const HairlineDivider(),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    'Include time',
                    style: AppTypography.bodyLarge(dc.ink),
                  ),
                  subtitle: _includesTime
                      ? Text(
                          _targetTime.format(context),
                          style: AppTypography.bodyMedium(dc.inkSecondary),
                        )
                      : null,
                  value: _includesTime,
                  onChanged: (v) {
                    setState(() {
                      _includesTime = v;
                      _dirty = true;
                    });
                    if (v) _pickTime();
                  },
                ),
                const HairlineDivider(),

                if (_mode == EventMode.since) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text('STYLE', style: AppTypography.labelCaps(dc.inkSecondary)),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      for (final f in SinceFlavor.values) ...[
                        _ModeTab(
                          label: f.label,
                          selected: _sinceFlavor == f,
                          onTap: () => setState(() {
                            _sinceFlavor = f;
                            _dirty = true;
                          }),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                      ],
                    ],
                  ),
                  if (_sinceFlavor == SinceFlavor.maintenance) ...[
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _usualGapController,
                      keyboardType: TextInputType.number,
                      style: AppTypography.bodyLarge(dc.ink),
                      decoration: const InputDecoration(
                        labelText: 'Usual gap (days)',
                        hintText: 'e.g. 90 for bike service',
                      ),
                      onChanged: (_) => _dirty = true,
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                ],

                const SizedBox(height: AppSpacing.xl),
                Text(
                  'APPEARANCE',
                  style: AppTypography.labelCaps(dc.inkSecondary),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: kAppIconChoices.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (_, idx) {
                      final choice = kAppIconChoices[idx];
                      final selected = choice.key == _icon;
                      return Semantics(
                        label: choice.label,
                        selected: selected,
                        button: true,
                        child: InkWell(
                          borderRadius: AppRadii.tileRadius,
                          onTap: () => setState(() {
                            _icon = choice.key;
                            _dirty = true;
                          }),
                          child: Container(
                            width: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? dc.surfaceAlt : dc.background,
                              borderRadius: AppRadii.tileRadius,
                              border: Border.all(
                                color: selected ? dc.ink : dc.hairline,
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            child: Icon(choice.data, size: 20, color: dc.ink),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    for (final p in kDayCountPalettes) ...[
                      Expanded(
                        child: Semantics(
                          label: '${p.name} accent',
                          selected: p.key == _colorKey,
                          button: true,
                          child: InkWell(
                            onTap: () => setState(() {
                              _colorKey = p.key;
                              _dirty = true;
                            }),
                            child: Container(
                              height: 32,
                              margin: const EdgeInsetsDirectional.only(
                                end: AppSpacing.sm,
                              ),
                              decoration: BoxDecoration(
                                color: p.resolve(dc.isDark),
                                borderRadius: BorderRadius.circular(AppRadii.input),
                                border: p.key == _colorKey
                                    ? Border.all(color: dc.ink, width: 2)
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: dc.ink,
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: _pickPhoto,
                      icon: const Icon(LucideIcons.image, size: 18),
                      label: Text(
                        _photoPath == null
                            ? 'Add background photo'
                            : 'Change photo',
                      ),
                    ),
                    if (_photoPath != null) ...[
                      const SizedBox(width: AppSpacing.md),
                      TextButton(
                        onPressed: () => setState(() {
                          _photoPath = null;
                          _dirty = true;
                        }),
                        child: Text(
                          'Remove',
                          style: TextStyle(color: dc.error),
                        ),
                      ),
                    ],
                  ],
                ),

                const SizedBox(height: AppSpacing.xl),
                const HairlineDivider(),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<RepeatFrequency>(
                  initialValue: _repeat,
                  decoration: const InputDecoration(labelText: 'Repeat'),
                  items: RepeatFrequency.values
                      .map(
                        (f) => DropdownMenuItem(value: f, child: Text(f.label)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() {
                      _repeat = v;
                      if (v != RepeatFrequency.none) {
                        _pastBehavior = PastBehavior.rollOver;
                      }
                      _dirty = true;
                    });
                  },
                ),
                if (_repeat == RepeatFrequency.customDays) ...[
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _customIntervalController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Repeat every N days',
                    ),
                    onChanged: (_) => _dirty = true,
                  ),
                ],

                const SizedBox(height: AppSpacing.xl),
                Text(
                  'REMINDERS (OPTIONAL)',
                  style: AppTypography.labelCaps(dc.inkSecondary),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: reminderChoices.map((c) {
                    final selected = _reminderOffsets.contains(c.days);
                    return InkWell(
                      borderRadius: AppRadii.tileRadius,
                      onTap: () => _toggleReminderOffset(c.days),
                      child: Container(
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? dc.ink : dc.surface,
                          borderRadius: AppRadii.tileRadius,
                          border: Border.all(
                            color: selected ? dc.ink : dc.hairline,
                          ),
                        ),
                        child: Text(
                          c.label,
                          style: AppTypography.bodyMedium(
                            selected ? dc.background : dc.ink,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (_reminderOffsets.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(LucideIcons.clock, size: 18, color: dc.ink),
                    title: const Text('Reminder time'),
                    trailing: Text(
                      _reminderTime.format(context),
                      style: AppTypography.bodyLarge(dc.inkSecondary),
                    ),
                    onTap: _pickReminderTime,
                  ),
                ],
                if (_notificationDeniedWarning)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Text(
                      'Notifications are off for DayCount. Enable them in system settings to receive reminders.',
                      style: AppTypography.caption(dc.error),
                    ),
                  ),

                const SizedBox(height: AppSpacing.xl),
                if (categories.isNotEmpty) ...[
                  DropdownButtonFormField<String?>(
                    initialValue: categories.any((c) => c.id == _categoryId)
                        ? _categoryId
                        : null,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('Uncategorized'),
                      ),
                      ...categories.map(
                        (c) => DropdownMenuItem<String?>(
                          value: c.id,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              AppIcon(c.icon, size: 16, color: dc.ink),
                              const SizedBox(width: AppSpacing.sm),
                              Text(c.name),
                            ],
                          ),
                        ),
                      ),
                    ],
                    onChanged: (v) => setState(() {
                      _categoryId = v;
                      _dirty = true;
                    }),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                TextField(
                  controller: _notesController,
                  minLines: 2,
                  maxLines: 5,
                  style: AppTypography.bodyLarge(dc.ink),
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    hintText: 'Packing list, mileage, shop contact',
                  ),
                ),

                const SizedBox(height: AppSpacing.lg),
                ExpansionTile(
                  title: Text('Advanced', style: AppTypography.titleMedium(dc.ink)),
                  tilePadding: EdgeInsets.zero,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Pin to top'),
                      value: _isPinned,
                      onChanged: (v) => setState(() {
                        _isPinned = v;
                        _dirty = true;
                      }),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    DropdownButtonFormField<DisplayUnit>(
                      initialValue: _displayUnit,
                      decoration: const InputDecoration(
                        labelText: 'Default display unit',
                      ),
                      items: DisplayUnit.values
                          .map(
                            (u) => DropdownMenuItem(
                              value: u,
                              child: Text(u.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() {
                            _displayUnit = v;
                            _dirty = true;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<PastBehavior>(
                      initialValue: _pastBehavior,
                      decoration: const InputDecoration(
                        labelText: 'After day 0',
                      ),
                      items: PastBehavior.values
                          .map(
                            (p) => DropdownMenuItem(
                              value: p,
                              child: Text(p.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() {
                            _pastBehavior = v;
                            _dirty = true;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  const _ModeTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTypography.labelLarge(
              selected ? dc.ink : dc.inkSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          AnimatedContainer(
            duration: AppMotion.fast,
            height: 2,
            width: selected ? 28 : 0,
            color: dc.accent,
          ),
        ],
      ),
    );
  }
}
