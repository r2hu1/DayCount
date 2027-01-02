import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/database/app_database.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/card_appearance.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';
import '../../core/models/presets.dart';
import 'card_appearance_sheet.dart';
import 'icon_picker_sheet.dart';

const _kUntilReminderOffsets = [
  (days: 0, label: 'On the day'),
  (days: 1, label: '1 day before'),
  (days: 3, label: '3 days before'),
  (days: 7, label: '1 week before'),
  (days: 30, label: '1 month before'),
];

const _kMaintenanceReminderOffsets = [
  (days: 0, label: 'When due'),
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
      clipBehavior: Clip.antiAlias,
      backgroundColor: context.dc.canvas,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.95,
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

  late EventMode _mode;
  late bool _modeLocked;
  late SinceFlavor _sinceFlavor;
  late LocalDate _targetDate;
  RepeatFrequency _repeat = RepeatFrequency.none;
  PastBehavior _pastBehavior = PastBehavior.countUp;
  DisplayUnit _displayUnit = DisplayUnit.days;
  String _icon = 'calendar';
  String _colorKey = 'mint';
  CardAppearance _appearance = const CardAppearance.none();
  String? _selectedPresetId;
  String? _categoryId;
  bool _isPinned = false;
  List<int> _reminderOffsets = [];
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  bool _dirty = false;
  bool _saving = false;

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
      _repeat = e.repeatFrequency;
      _pastBehavior = e.pastBehavior;
      _displayUnit = e.displayUnit;
      _icon = e.icon;
      _colorKey = e.colorKey;
      _appearance =
          ref.read(allCardAppearancesProvider)[e.id] ?? const CardAppearance.none();
      _categoryId = e.categoryId;
      _isPinned = e.isPinned;
      _usualGapController.text = e.usualGapDays?.toString() ?? '';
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
    }
    _titleController.addListener(() {
      if (!_dirty) setState(() => _dirty = true);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    _usualGapController.dispose();
    super.dispose();
  }

  void _applyPreset(EventPreset preset, {bool markDirty = true}) {
    final today = LocalDate.fromDateTime(DateTime.now());
    setState(() {
      _selectedPresetId = preset.id;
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
      if (markDirty) _dirty = true;
    });
  }

  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    final dc = context.dc;
    final danger = dc.isDark ? const Color(0xFFFF6B5E) : const Color(0xFFD92D20);
    final res = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withValues(alpha: 0.40),
      transitionDuration: const Duration(milliseconds: 200),
      transitionBuilder: (_, anim, _, child) {
        final curved = CurvedAnimation(
          parent: anim,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeIn,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
      pageBuilder: (ctx, _, _) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(maxWidth: 340),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: dc.card,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Discard changes?',
                    style: TextStyle(
                      fontFamily: AppTypography.family,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.3,
                      color: dc.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'You have unsaved changes to this date.',
                    style: TextStyle(
                      fontFamily: AppTypography.family,
                      fontSize: 14,
                      height: 1.4,
                      color: dc.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: PressableScale(
                          haptic: true,
                          onTap: () => Navigator.of(ctx).pop(false),
                          child: Container(
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: dc.cardMuted,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Text(
                              'Keep editing',
                              style: TextStyle(
                                fontFamily: AppTypography.family,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: dc.ink,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PressableScale(
                          haptic: true,
                          onTap: () => Navigator.of(ctx).pop(true),
                          child: Container(
                            height: 48,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: danger,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Text(
                              'Discard',
                              style: TextStyle(
                                fontFamily: AppTypography.family,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return res ?? false;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_targetDate.year, _targetDate.month, _targetDate.day),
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

  Future<void> _toggleReminder(int offset) async {
    final turningOn = !_reminderOffsets.contains(offset);
    if (turningOn && _reminderOffsets.isEmpty) {
      await ref
          .read(reminderSchedulerProvider)
          .requestNotificationPermission();
    }
    setState(() {
      _reminderOffsets = turningOn
          ? [..._reminderOffsets, offset]
          : _reminderOffsets.where((o) => o != offset).toList();
      _dirty = true;
    });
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

    await ref.read(dayCountActionsProvider).upsertEvent(
          DayEventsCompanion.insert(
            id: id,
            title: title,
            mode: _mode,
            sinceFlavor: Value(_sinceFlavor),
            targetDate: _targetDate.toIsoString(),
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
            pastBehavior: Value(_pastBehavior),
            displayUnit: Value(_displayUnit),
            icon: _icon,
            colorKey: _colorKey,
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
          ),
        );
    if (_isPinned) {
      await ref.read(dayCountActionsProvider).setPinnedEvent(id, true);
    }
    await ref.read(dayCountActionsProvider).setSetting(
          CardAppearance.settingKey(id),
          _appearance.toJsonString(),
        );
    if (widget.isOnboarding) {
      await ref
          .read(dayCountActionsProvider)
          .setSetting('onboardingCompleted', 'true');
    } else if (!_isEditing) {
      await ref.read(dayCountActionsProvider).maybePromptInAppReview();
    }
    HapticFeedback.lightImpact();
    final saved = await ref.read(databaseProvider).getEventById(id);
    if (mounted) Navigator.of(context).pop(saved);
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final canSave = _titleController.text.trim().isNotEmpty && !_saving;
    final dateText = DateFormat('EEE · d MMM y').format(
      DateTime(_targetDate.year, _targetDate.month, _targetDate.day),
    );
    final previewResult = DateMathEngine.evaluate(
      now: DateTime.now(),
      mode: _mode,
      sinceFlavor: _sinceFlavor,
      targetDate: _targetDate,
      repeatFrequency: _repeat,
      pastBehavior: _pastBehavior,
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
      child: ColoredBox(
        color: dc.canvas,
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: dc.track,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screen,
                AppSpacing.md,
                AppSpacing.screen,
                AppSpacing.sm,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _isEditing ? 'Edit date' : 'New date',
                  style: AppTypography.titleBar(dc.ink),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screen,
                  AppSpacing.sm,
                  AppSpacing.screen,
                  MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xxl,
                ),
                children: [
                  if (!_isEditing) ...[
                    SizedBox(
                      height: 86,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: kEventPresets.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.md),
                        itemBuilder: (_, idx) {
                          final p = kEventPresets[idx];
                          final selected = _selectedPresetId == p.id;
                          return PressableScale(
                            haptic: true,
                            onTap: () => _applyPreset(p),
                            child: Column(
                              children: [
                                Builder(
                                  builder: (_) {
                                    final bg =
                                        DayCountTokens.iconBgForKey(p.colorKey);
                                    return PastelAvatar(
                                      color: bg,
                                      selected: selected,
                                      child: AppIcon(
                                        p.icon,
                                        size: 22,
                                        color: DayCountTokens.iconFgForBg(bg),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  p.label.split(' ').first,
                                  style: AppTypography.caption(
                                    selected ? dc.ink : dc.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],

                  // Centered Icon pill + Date pill side by side
                  Center(
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      alignment: WrapAlignment.center,
                      children: [
                        PressableScale(
                          haptic: true,
                          onTap: () async {
                            final res = await IconPickerSheet.show(
                              context,
                              initialIconKey: _icon,
                              initialColorKey: _colorKey,
                            );
                            if (res != null && mounted) {
                              setState(() {
                                _icon = res.iconKey;
                                _colorKey = res.colorKey;
                                _dirty = true;
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              AppSpacing.sm,
                              AppSpacing.xs,
                              AppSpacing.lg,
                              AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: dc.card,
                              borderRadius: AppRadii.pillRadius,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 28,
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: DayCountTokens.iconBgForKey(_colorKey),
                                    shape: BoxShape.circle,
                                    border: _colorKey == 'white'
                                        ? Border.all(color: dc.hairline)
                                        : null,
                                  ),
                                  child: AppIcon(
                                    _icon,
                                    size: 15,
                                    color: DayCountTokens.iconFgForBg(
                                      DayCountTokens.iconBgForKey(_colorKey),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'Icon',
                                  style: AppTypography.tab(dc.ink, selected: true),
                                ),
                              ],
                            ),
                          ),
                        ),
                        PressableScale(
                          haptic: true,
                          onTap: () async {
                            final picked = await CardAppearanceSheet.show(
                              context,
                              initial: _appearance,
                              previewTitle: _titleController.text.trim().isEmpty
                                  ? 'Your event'
                                  : _titleController.text.trim(),
                              previewIcon: _icon,
                              previewCount: previewResult.signedDaysDelta == 0
                                  ? 'Today'
                                  : '${previewResult.absDays}',
                              previewUnit: previewResult.signedDaysDelta == 0
                                  ? ''
                                  : (previewResult.absDays == 1
                                      ? 'day'
                                      : 'days'),
                              previewDate: dateText,
                              defaultIsMesh:
                                  widget.existingEvent?.isPinned ?? false,
                            );
                            if (picked != null && mounted) {
                              setState(() {
                                _appearance = picked;
                                _dirty = true;
                              });
                            }
                          },
                          child: Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              color: dc.card,
                              borderRadius: AppRadii.pillRadius,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 22,
                                  height: 22,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _appearance.isNone
                                        ? dc.cardMuted
                                        : null,
                                    gradient: _appearance.toGradient(),
                                    shape: BoxShape.circle,
                                    border: Border.all(color: dc.hairline),
                                  ),
                                  child: _appearance.isNone
                                      ? Icon(
                                          LucideIcons.palette,
                                          size: 12,
                                          color: dc.ink,
                                        )
                                      : null,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  'Appearance',
                                  style: AppTypography.tab(dc.ink, selected: true),
                                ),
                              ],
                            ),
                          ),
                        ),
                        PressableScale(
                          haptic: true,
                          onTap: _pickDate,
                          child: Container(
                            padding: const EdgeInsetsDirectional.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.sm,
                            ),
                            decoration: BoxDecoration(
                              color: dc.card,
                              borderRadius: AppRadii.pillRadius,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(LucideIcons.calendar, size: 16, color: dc.ink),
                                const SizedBox(width: AppSpacing.sm),
                                Text(
                                  dateText,
                                  style: AppTypography.tab(dc.ink, selected: true),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Huge live preview count
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        RefRollingNumber(
                          text: previewResult.signedDaysDelta == 0
                              ? 'Today'
                              : '${previewResult.absDays}',
                          style: AppTypography.displayXL(dc.ink),
                        ),
                        if (previewResult.signedDaysDelta != 0) ...[
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            previewResult.absDays == 1 ? 'day' : 'days',
                            style: AppTypography.unitHero(dc.textTertiary),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Mode text tabs centered
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PressableScale(
                          haptic: true,
                          onTap: () => setState(() {
                            _mode = EventMode.until;
                            _modeLocked = true;
                            _dirty = true;
                          }),
                          child: Text(
                            'Days until',
                            style: AppTypography.tab(
                              _mode == EventMode.until ? dc.ink : dc.textSecondary,
                              selected: _mode == EventMode.until,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xl),
                        PressableScale(
                          haptic: true,
                          onTap: () => setState(() {
                            _mode = EventMode.since;
                            _modeLocked = true;
                            _dirty = true;
                          }),
                          child: Text(
                            'Days since',
                            style: AppTypography.tab(
                              _mode == EventMode.since ? dc.ink : dc.textSecondary,
                              selected: _mode == EventMode.since,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Name input card right above Repeat
                  RefCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    child: TextField(
                      controller: _titleController,
                      autofocus: !_isEditing,
                      textCapitalization: TextCapitalization.sentences,
                      style: AppTypography.titleRow(dc.ink),
                      decoration: const InputDecoration(
                        hintText: 'Name this date',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Options as white cards
                  RefCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text('Repeat', style: AppTypography.titleRow(dc.ink)),
                            const Spacer(),
                            DropdownButton<RepeatFrequency>(
                              value: _repeat,
                              underline: const SizedBox.shrink(),
                              icon: Padding(
                                padding: const EdgeInsets.only(left: 6),
                                child: Icon(
                                  LucideIcons.chevronDown,
                                  size: 16,
                                  color: dc.textSecondary,
                                ),
                              ),
                              style: AppTypography.body(dc.textSecondary),
                              items: RepeatFrequency.values
                                  .map(
                                    (f) => DropdownMenuItem(
                                      value: f,
                                      child: Text(f.label),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() {
                                    _repeat = v;
                                    _dirty = true;
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                        const RefHairline(),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          child: Row(
                            children: [
                              Text(
                                'Pin to top',
                                style: AppTypography.titleRow(dc.ink),
                              ),
                              const Spacer(),
                              RefToggle(
                                value: _isPinned,
                                onChanged: (v) => setState(() {
                                  _isPinned = v;
                                  _dirty = true;
                                }),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  RefCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reminders (optional)',
                          style: AppTypography.caption(dc.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: reminderChoices.map((c) {
                            final selected = _reminderOffsets.contains(c.days);
                            return PressableScale(
                              haptic: true,
                              onTap: () => _toggleReminder(c.days),
                              child: Container(
                                padding: const EdgeInsetsDirectional.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.sm,
                                ),
                                decoration: BoxDecoration(
                                  color: selected ? dc.black : dc.cardMuted,
                                  borderRadius: AppRadii.pillRadius,
                                ),
                                child: Text(
                                  c.label,
                                  style: AppTypography.caption(
                                    selected ? dc.onBlack : dc.ink,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  RefCard(
                    child: TextField(
                      controller: _notesController,
                      minLines: 2,
                      maxLines: 4,
                      style: AppTypography.body(dc.ink),
                      decoration: const InputDecoration(
                        hintText: 'Add notes (optional)',
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  PrimaryPillButton(
                    label: _isEditing ? 'Save changes' : 'Start counting',
                    onPressed: canSave ? _save : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
