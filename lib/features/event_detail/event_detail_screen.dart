import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/database/app_database.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';
import '../event_editor/add_edit_event_sheet.dart';
import '../widget_gallery/widget_gallery_screen.dart';
import 'reset_sheet.dart';
import 'share_card_sheet.dart';

const _kUnitTabs = [
  (unit: DisplayUnit.days, label: 'Days'),
  (unit: DisplayUnit.weeksAndDays, label: 'Weeks'),
  (unit: DisplayUnit.monthsAndDays, label: 'Months'),
  (unit: DisplayUnit.yearsMonthsDays, label: 'Y/M/D'),
  (unit: DisplayUnit.businessDays, label: 'Workdays'),
  (unit: DisplayUnit.liveHMS, label: 'Live'),
];

class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen>
    with WidgetsBindingObserver {
  DisplayUnit? _activeUnit;
  Timer? _liveTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _liveTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _syncTimerState();
      setState(() => _now = DateTime.now());
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      _liveTimer?.cancel();
      _liveTimer = null;
    }
  }

  void _syncTimerState() {
    if (_activeUnit == DisplayUnit.liveHMS) {
      _liveTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _now = DateTime.now());
      });
    } else {
      _liveTimer?.cancel();
      _liveTimer = null;
    }
  }

  void _selectUnit(DisplayUnit next) {
    HapticFeedback.selectionClick();
    setState(() {
      _activeUnit = next;
      _now = DateTime.now();
    });
    _syncTimerState();
  }

  Future<void> _handleReset(DayEvent event) async {
    final res = await ResetSheet.show(context, title: event.title);
    if (res == null || !mounted) return;

    final db = ref.read(databaseProvider);
    final actions = ref.read(dayCountActionsProvider);
    final oldTargetDate = event.targetDate;
    final oldUpdatedAt = event.updatedAt;
    final prevStart = LocalDate.parse(oldTargetDate);
    final prevStreak = prevStart.daysUntil(res.resetDate).clamp(0, 999999);
    final logId = kUuid.v4();
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    await db.upsertResetLog(
      ResetLogsCompanion.insert(
        id: logId,
        eventId: event.id,
        resetAt: nowMs,
        resetLocalDate: res.resetDate.toIsoString(),
        previousStreakDays: prevStreak,
        note: Value(res.note),
      ),
    );
    await actions.updateEventFields(
      event.id,
      DayEventsCompanion(
        targetDate: Value(res.resetDate.toIsoString()),
        updatedAt: Value(nowMs),
      ),
    );
    HapticFeedback.mediumImpact();

    if (!mounted) return;
    showRefSnackbar(
      context,
      'Counter reset',
      actionLabel: 'Undo',
      onAction: () async {
        await db.deleteResetLog(logId);
        await actions.updateEventFields(
          event.id,
          DayEventsCompanion(
            targetDate: Value(oldTargetDate),
            updatedAt: Value(oldUpdatedAt),
          ),
        );
      },
    );
  }

  Future<void> _showOverflow(DayEvent event, EventCountResult result) async {
    final actions = ref.read(dayCountActionsProvider);
    final dc = context.dc;
    await showModalBottomSheet(
      context: context,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: dc.track,
                    borderRadius: AppRadii.pillRadius,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(event.title, style: AppTypography.titleHero(dc.ink)),
              const SizedBox(height: AppSpacing.md),
              const RefHairline(),
              _OverflowItem(
                icon: LucideIcons.pencil,
                label: 'Edit',
                onTap: () {
                  Navigator.of(ctx).pop();
                  AddEditEventSheet.show(context, existingEvent: event);
                },
              ),
              _OverflowItem(
                icon: LucideIcons.pin,
                label: event.isPinned ? 'Unpin' : 'Pin to top',
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await actions.setPinnedEvent(event.id, !event.isPinned);
                },
              ),
              _OverflowItem(
                icon: LucideIcons.layoutGrid,
                label: 'Add widget for this event',
                onTap: () {
                  Navigator.of(ctx).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          WidgetGalleryScreen(initialEventId: event.id),
                    ),
                  );
                },
              ),
              _OverflowItem(
                icon: LucideIcons.share,
                label: 'Share card',
                onTap: () {
                  Navigator.of(ctx).pop();
                  ShareCardSheet.show(context, event: event, result: result);
                },
              ),
              _OverflowItem(
                icon: LucideIcons.archive,
                label: event.isArchived ? 'Unarchive' : 'Archive',
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await actions.updateEventFields(
                    event.id,
                    DayEventsCompanion(
                      isArchived: Value(!event.isArchived),
                      updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
                    ),
                  );
                },
              ),
              _OverflowItem(
                icon: LucideIcons.trash2,
                label: 'Delete',
                destructive: true,
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await actions.softDeleteEvent(event.id);
                  if (mounted) Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final eventAsync = ref.watch(eventByIdProvider(widget.eventId));
    final settings = ref.watch(appSettingsProvider);
    final logsAsync = ref.watch(resetLogsForEventProvider(widget.eventId));

    return eventAsync.when(
      loading: () => const Scaffold(body: SizedBox.shrink()),
      error: (err, _) => Scaffold(
        body: Column(
          children: [
            RefTopBar(
              leading: CircleIconButton(
                icon: LucideIcons.chevronLeft,
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            Expanded(child: Center(child: Text('Error: $err'))),
          ],
        ),
      ),
      data: (event) {
        if (event == null) {
          return Scaffold(
            body: Column(
              children: [
                RefTopBar(
                  leading: CircleIconButton(
                    icon: LucideIcons.chevronLeft,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: Text(
                      'That date no longer exists.',
                      style: AppTypography.body(dc.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        final target = LocalDate.parse(event.targetDate);
        final start =
            event.startDate != null ? LocalDate.parse(event.startDate!) : null;
        final result = DateMathEngine.evaluate(
          now: _now,
          mode: event.mode,
          sinceFlavor: event.sinceFlavor,
          targetDate: target,
          startDate: start,
          usualGapDays: event.usualGapDays,
          repeatFrequency: event.repeatFrequency,
          customRepeatInterval: event.customRepeatInterval,
          pastBehavior: event.pastBehavior,
          feb29Rule: settings.feb29Rule,
          weekendWeekdays: settings.weekendPreset.weekdays,
          includesTime: event.includesTime,
          targetMinutes: event.targetMinutes,
        );

        final unit = _activeUnit ?? event.displayUnit;
        final liveDelta = unit == DisplayUnit.liveHMS
            ? DateMathEngine.liveDuration(
                now: _now,
                resolvedDate: result.resolvedDate,
                includesTime: event.includesTime,
                targetMinutes: event.targetMinutes,
              )
            : null;
        final formatted = DateMathEngine.formatCount(
          result,
          unit,
          liveDelta: liveDelta,
        );
        final isToday = result.signedDaysDelta == 0 && unit == DisplayUnit.days;

        final logs = logsAsync.value ?? const <ResetLog>[];
        final sinceStats = DateMathEngine.computeSinceStats(
          today: LocalDate.fromDateTime(_now),
          currentSinceDate: target,
          resetDates:
              logs.map((l) => LocalDate.parse(l.resetLocalDate)).toList(),
        );

        final dateText = DateFormat('d MMM y · EEEE').format(
          DateTime(
            result.resolvedDate.year,
            result.resolvedDate.month,
            result.resolvedDate.day,
          ),
        );
        final reminderCount =
            AppDatabase.parseReminderOffsets(event.reminderOffsets).length;
        final tabIdx = _kUnitTabs
            .indexWhere((t) => t.unit == unit)
            .clamp(0, _kUnitTabs.length - 1);

        final sparkValues = [
          ...logs.reversed.map((l) => l.previousStreakDays.toDouble()),
          sinceStats.currentStreakDays.toDouble(),
        ];

        final countSize = switch (unit) {
          DisplayUnit.liveHMS => 36.0,
          DisplayUnit.yearsMonthsDays => 40.0,
          DisplayUnit.monthsAndDays => 48.0,
          DisplayUnit.weeksAndDays => 52.0,
          _ => isToday ? 48.0 : 64.0,
        };

        return Scaffold(
          body: Column(
            children: [
              RefTopBar(
                leading: CircleIconButton(
                  icon: LucideIcons.chevronLeft,
                  tooltip: 'Back',
                  onTap: () => Navigator.of(context).pop(),
                ),
                title: event.title,
                trailing: CircleIconButton(
                  icon: LucideIcons.share,
                  tooltip: 'Share',
                  onTap: () => ShareCardSheet.show(
                    context,
                    event: event,
                    result: result,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.screen,
                    AppSpacing.sm,
                    AppSpacing.screen,
                    AppSpacing.xxxl,
                  ),
                  children: [
                    Text(
                      result.effectiveMode == EventMode.until
                          ? 'Days left'
                          : 'Days since',
                      style: AppTypography.caption(dc.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    PressableScale(
                      haptic: true,
                      onTap: () => _selectUnit(
                        DateMathEngine.nextDisplayUnit(
                          unit,
                          hasProgress: result.progress != null,
                          includeLive: true,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: RefRollingNumber(
                              text: isToday ? 'Today' : formatted.primary,
                              style: AppTypography.displayL(
                                dc.ink,
                                sizeOverride: countSize,
                              ),
                            ),
                          ),
                          if (!isToday && unit == DisplayUnit.days) ...[
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              result.absDays == 1 ? 'day' : 'days',
                              style: AppTypography.unitHero(dc.textTertiary),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      dateText,
                      style: AppTypography.body(dc.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    RefTextTabs(
                      padding: EdgeInsets.zero,
                      labels: _kUnitTabs.map((t) => t.label).toList(),
                      selectedIndex: tabIdx,
                      onSelected: (i) => _selectUnit(_kUnitTabs[i].unit),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Progress visual
                    if (result.effectiveMode == EventMode.since &&
                        logs.isNotEmpty) ...[
                      RefCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Streak history',
                              style: AppTypography.caption(dc.textSecondary),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SparklineChart(values: sparkValues, height: 110),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ] else if (result.progress != null) ...[
                      RefCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Progress',
                                  style: AppTypography.caption(dc.textSecondary),
                                ),
                                const Spacer(),
                                Text(
                                  '${(result.progress! * 100).round()}%',
                                  style: AppTypography.titleRow(dc.ink),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ThinProgressBar(progress: result.progress!),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],

                    // 3 Stat Tiles (§6.2)
                    Row(
                      children: result.effectiveMode == EventMode.since
                          ? [
                              _StatTile(
                                label: 'Current',
                                value: '${sinceStats.currentStreakDays}',
                                suffix: 'd',
                              ),
                              const SizedBox(width: AppSpacing.md),
                              _StatTile(
                                label: 'Longest',
                                value: '${sinceStats.longestStreakDays}',
                                suffix: 'd',
                              ),
                              const SizedBox(width: AppSpacing.md),
                              _StatTile(
                                label: 'Avg gap',
                                value: sinceStats.averageGapDays == null
                                    ? '—'
                                    : '${sinceStats.averageGapDays!.round()}',
                                suffix: sinceStats.averageGapDays == null ? '' : 'd',
                              ),
                            ]
                          : [
                              _StatTile(
                                label: 'Started',
                                value: start == null
                                    ? '—'
                                    : DateFormat('d MMM').format(
                                        DateTime(start.year, start.month, start.day),
                                      ),
                                suffix: '',
                              ),
                              const SizedBox(width: AppSpacing.md),
                              _StatTile(
                                label: 'Progress',
                                value: result.progress == null
                                    ? '—'
                                    : '${(result.progress! * 100).round()}%',
                                suffix: '',
                              ),
                              const SizedBox(width: AppSpacing.md),
                              _StatTile(
                                label: 'Workdays',
                                value: '${result.businessDays}',
                                suffix: 'd',
                              ),
                            ],
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Detail white row cards
                    _RowCard(
                      icon: LucideIcons.repeat,
                      label: 'Repeat',
                      value: event.repeatFrequency.label,
                      onTap: () => AddEditEventSheet.show(
                        context,
                        existingEvent: event,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _RowCard(
                      icon: LucideIcons.bell,
                      label: 'Reminders',
                      value: reminderCount == 0 ? 'Off' : '$reminderCount active',
                      onTap: () => AddEditEventSheet.show(
                        context,
                        existingEvent: event,
                      ),
                    ),
                    if (event.notes.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.md),
                      _RowCard(
                        icon: LucideIcons.fileText,
                        label: 'Notes',
                        value: event.notes,
                        onTap: () => AddEditEventSheet.show(
                          context,
                          existingEvent: event,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    _RowCard(
                      icon: LucideIcons.moreHorizontal,
                      label: 'More actions',
                      value: 'Edit, pin, widget, delete',
                      onTap: () => _showOverflow(event, result),
                    ),

                    if (result.effectiveMode == EventMode.since) ...[
                      const SizedBox(height: AppSpacing.xl),
                      PrimaryPillButton(
                        label: 'Reset counter',
                        icon: LucideIcons.rotateCcw,
                        onPressed: () => _handleReset(event),
                      ),
                      if (logs.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          'Reset history',
                          style: AppTypography.caption(dc.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        RefCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.lg,
                            vertical: AppSpacing.sm,
                          ),
                          child: Column(
                            children: [
                              for (var i = 0; i < logs.length; i++) ...[
                                if (i > 0) const RefHairline(),
                                Builder(
                                  builder: (_) {
                                    final log = logs[i];
                                    final d = LocalDate.parse(log.resetLocalDate);
                                    final logDate = DateFormat('d MMM y').format(
                                      DateTime(d.year, d.month, d.day),
                                    );
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: AppSpacing.md,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  logDate,
                                                  style: AppTypography.titleRow(
                                                    dc.ink,
                                                  ),
                                                ),
                                                if (log.note.isNotEmpty)
                                                  Text(
                                                    log.note,
                                                    style: AppTypography.caption(
                                                      dc.textSecondary,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            '${log.previousStreakDays}d',
                                            style: AppTypography.caption(
                                              dc.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.sm),
                                          CircleIconButton(
                                            icon: LucideIcons.trash2,
                                            size: 36,
                                            iconSize: 16,
                                            color: dc.textSecondary,
                                            onTap: () => ref
                                                .read(databaseProvider)
                                                .deleteResetLog(log.id),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.suffix,
  });

  final String label;
  final String value;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: dc.cardMuted,
          borderRadius: AppRadii.cardRadius,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption(dc.textSecondary),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.numberM(dc.ink).copyWith(
                      fontSize: value.length > 4 ? 18 : 26,
                    ),
                  ),
                ),
                if (suffix.isNotEmpty) ...[
                  const SizedBox(width: 2),
                  Text(suffix, style: AppTypography.unitSmall(dc.textTertiary)),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RowCard extends StatelessWidget {
  const _RowCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return RefCard(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: dc.cardMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: dc.ink),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.caption(dc.textSecondary)),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleRow(dc.ink),
                ),
              ],
            ),
          ),
          Icon(LucideIcons.chevronRight, size: 18, color: dc.textSecondary),
        ],
      ),
    );
  }
}

class _OverflowItem extends StatelessWidget {
  const _OverflowItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final color = destructive ? dc.destructive : dc.ink;
    return PressableScale(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: AppSpacing.md),
            Text(label, style: AppTypography.titleRow(color)),
          ],
        ),
      ),
    );
  }
}
