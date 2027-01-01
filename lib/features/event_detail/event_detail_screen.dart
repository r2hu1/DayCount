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
import '../../core/design_system/daycount_theme.dart';
import '../../core/design_system/tear_off_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';
import '../../core/widgets_bridge/widget_sync_service.dart';
import '../event_editor/add_edit_event_sheet.dart';
import 'reset_sheet.dart';
import 'share_card_sheet.dart';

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

  void _cycleUnit(DayEvent event, EventCountResult result) {
    final current = _activeUnit ?? event.displayUnit;
    final next = DateMathEngine.nextDisplayUnit(
      current,
      hasProgress: result.progress != null,
      includeLive: true,
    );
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
    await actions.upsertEvent(
      DayEventsCompanion(
        id: Value(event.id),
        targetDate: Value(res.resetDate.toIsoString()),
        updatedAt: Value(nowMs),
      ),
    );
    HapticFeedback.mediumImpact();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        content: const Text('Counter reset'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await db.deleteResetLog(logId);
            await actions.upsertEvent(
              DayEventsCompanion(
                id: Value(event.id),
                targetDate: Value(oldTargetDate),
                updatedAt: Value(oldUpdatedAt),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _editResetLog(ResetLog log, DayEvent event) async {
    final res = await ResetSheet.show(
      context,
      title: event.title,
      initialDate: LocalDate.parse(log.resetLocalDate),
      initialNote: log.note,
      isEditing: true,
    );
    if (res == null) return;
    await ref.read(databaseProvider).upsertResetLog(
          ResetLogsCompanion(
            id: Value(log.id),
            eventId: Value(log.eventId),
            resetAt: Value(log.resetAt),
            resetLocalDate: Value(res.resetDate.toIsoString()),
            previousStreakDays: Value(log.previousStreakDays),
            note: Value(res.note),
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
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('Error loading date: $err')),
      ),
      data: (event) {
        if (event == null) {
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: Text(
                'That date no longer exists.',
                style: AppTypography.bodyLarge(dc.inkSecondary),
              ),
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
        final displayPrimary = isToday ? 'Today' : formatted.primary;
        final displayUnitLabel = isToday
            ? (result.effectiveMode == EventMode.until
                ? "IT'S THE DAY"
                : 'DAYS SINCE')
            : formatted.unitLabel;

        final accent = paletteForKey(event.colorKey).resolve(dc.isDark);
        final logs = logsAsync.value ?? const <ResetLog>[];
        final sinceStats = DateMathEngine.computeSinceStats(
          today: LocalDate.fromDateTime(_now),
          currentSinceDate: target,
          resetDates:
              logs.map((l) => LocalDate.parse(l.resetLocalDate)).toList(),
        );

        final dateText = DateFormat('EEEE, d MMMM y').format(
          DateTime(
            result.resolvedDate.year,
            result.resolvedDate.month,
            result.resolvedDate.day,
          ),
        );

        final actions = ref.read(dayCountActionsProvider);
        final reminderCount =
            AppDatabase.parseReminderOffsets(event.reminderOffsets).length;

        final countScale = switch (unit) {
          DisplayUnit.liveHMS => 44.0,
          DisplayUnit.yearsMonthsDays => 48.0,
          DisplayUnit.monthsAndDays => 56.0,
          DisplayUnit.weeksAndDays => 64.0,
          _ => isToday ? 64.0 : 96.0,
        };

        return Scaffold(
          appBar: AppBar(
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(LucideIcons.moreVertical, size: 22),
                onSelected: (v) async {
                  if (v == 'edit') {
                    AddEditEventSheet.show(context, existingEvent: event);
                  } else if (v == 'pin') {
                    await actions.upsertEvent(
                      DayEventsCompanion(
                        id: Value(event.id),
                        isPinned: Value(!event.isPinned),
                        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
                      ),
                    );
                  } else if (v == 'widget') {
                    await WidgetSyncService.requestPinWidget();
                  } else if (v == 'share') {
                    ShareCardSheet.show(context, event: event, result: result);
                  } else if (v == 'archive') {
                    await actions.upsertEvent(
                      DayEventsCompanion(
                        id: Value(event.id),
                        isArchived: Value(!event.isArchived),
                        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
                      ),
                    );
                  } else if (v == 'delete') {
                    await actions.softDeleteEvent(event.id);
                    if (context.mounted) Navigator.of(context).pop();
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(
                    value: 'pin',
                    child: Text(event.isPinned ? 'Unpin' : 'Pin to top'),
                  ),
                  const PopupMenuItem(
                    value: 'widget',
                    child: Text('Add widget for this event'),
                  ),
                  const PopupMenuItem(
                    value: 'share',
                    child: Text('Share as image'),
                  ),
                  PopupMenuItem(
                    value: 'archive',
                    child: Text(event.isArchived ? 'Unarchive' : 'Archive'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete', style: TextStyle(color: dc.error)),
                  ),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screen,
              AppSpacing.xs,
              AppSpacing.screen,
              AppSpacing.xxxl,
            ),
            children: [
              // Signature "day sheet" hero with perforated top edge
              Material(
                color: dc.surfaceAlt,
                borderRadius: AppRadii.heroRadius,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _cycleUnit(event, result),
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.md),
                      PerforatedEdge(color: dc.hairline),
                      Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          AppSpacing.xl,
                          AppSpacing.xl,
                          AppSpacing.xl,
                          AppSpacing.xxl,
                        ),
                        child: Column(
                          children: [
                            DirectionUnitLabel(
                              mode: result.effectiveMode,
                              label: displayUnitLabel,
                              isToday: isToday &&
                                  result.effectiveMode == EventMode.until,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            RollingCountText(
                              text: displayPrimary,
                              textAlign: TextAlign.center,
                              style: AppTypography.displayCount(
                                dc.ink,
                                scale: countScale,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              '${unit.label} · Tap number to change',
                              style: AppTypography.caption(dc.inkSecondary),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppSpacing.xl),
              Text(
                event.title,
                style: AppTypography.headlineSmall(dc.ink),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                dateText,
                style: AppTypography.bodyMedium(dc.inkSecondary),
              ),

              if (result.progress != null) ...[
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadii.mark),
                        child: LinearProgressIndicator(
                          value: result.progress!.clamp(0.0, 1.0),
                          minHeight: 4,
                          backgroundColor: dc.hairline,
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      '${(result.progress! * 100).round()}%',
                      style: AppTypography.caption(dc.inkSecondary),
                    ),
                  ],
                ),
              ],

              if (result.effectiveMode == EventMode.since) ...[
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: dc.ink,
                      side: BorderSide(color: dc.ink),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadii.buttonRadius,
                      ),
                    ),
                    onPressed: () => _handleReset(event),
                    icon: const Icon(LucideIcons.rotateCcw, size: 18),
                    label: Text(
                      'Reset counter',
                      style: AppTypography.labelLarge(dc.ink),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const HairlineDivider(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Row(
                    children: [
                      _StatCol(
                        label: 'CURRENT',
                        value: '${sinceStats.currentStreakDays}',
                      ),
                      _vDivider(dc),
                      _StatCol(
                        label: 'LONGEST',
                        value: '${sinceStats.longestStreakDays}',
                      ),
                      _vDivider(dc),
                      _StatCol(
                        label: 'AVERAGE',
                        value: sinceStats.averageGapDays == null
                            ? '—'
                            : '${sinceStats.averageGapDays!.round()}',
                      ),
                      _vDivider(dc),
                      _StatCol(
                        label: 'RESETS',
                        value: '${sinceStats.totalResets}',
                      ),
                    ],
                  ),
                ),
                const HairlineDivider(),
                if (logs.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'RESET HISTORY',
                    style: AppTypography.labelCaps(dc.inkSecondary),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final log in logs) ...[
                    Builder(
                      builder: (_) {
                        final d = LocalDate.parse(log.resetLocalDate);
                        final logDate = DateFormat('d MMM y')
                            .format(DateTime(d.year, d.month, d.day));
                        return InkWell(
                          onTap: () => _editResetLog(log, event),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.md,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        logDate,
                                        style: AppTypography.bodyLarge(dc.ink),
                                      ),
                                      if (log.note.isNotEmpty)
                                        Text(
                                          log.note,
                                          style: AppTypography.bodyMedium(
                                            dc.inkSecondary,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${log.previousStreakDays}d',
                                  style: AppTypography.caption(dc.inkSecondary),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Delete entry',
                                  icon: Icon(
                                    LucideIcons.trash2,
                                    size: 16,
                                    color: dc.inkSecondary,
                                  ),
                                  onPressed: () => ref
                                      .read(databaseProvider)
                                      .deleteResetLog(log.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const HairlineDivider(),
                  ],
                ],
              ],

              const SizedBox(height: AppSpacing.xxl),
              const HairlineDivider(),
              _DetailRow(
                label: 'Reminders',
                value: reminderCount == 0 ? 'Off' : '$reminderCount active',
                onTap: () => AddEditEventSheet.show(
                  context,
                  existingEvent: event,
                ),
              ),
              const HairlineDivider(),
              _DetailRow(
                label: 'Repeat',
                value: event.repeatFrequency.label,
              ),
              if (event.notes.isNotEmpty) ...[
                const HairlineDivider(),
                _DetailRow(
                  label: 'Notes',
                  value: event.notes,
                ),
              ],
              const HairlineDivider(),
              const SizedBox(height: AppSpacing.xl),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: dc.ink,
                    padding: EdgeInsets.zero,
                  ),
                  onPressed: () => ShareCardSheet.show(
                    context,
                    event: event,
                    result: result,
                  ),
                  icon: const Icon(LucideIcons.share, size: 18),
                  label: Text(
                    'Share as image',
                    style: AppTypography.labelLarge(dc.ink),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _vDivider(DayCountTokens dc) {
    return Container(width: 1, height: 36, color: dc.hairline);
  }
}

class _StatCol extends StatelessWidget {
  const _StatCol({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppTypography.rowCount(dc.ink, sizeOverride: 28),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelCaps(dc.inkSecondary),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 96,
              child: Text(
                label,
                style: AppTypography.bodyMedium(dc.inkSecondary),
              ),
            ),
            Expanded(
              child: Text(
                value,
                style: AppTypography.bodyLarge(dc.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
