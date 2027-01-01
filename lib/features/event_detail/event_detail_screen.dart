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
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';
import '../event_editor/add_edit_event_sheet.dart';
import '../home/event_action_sheet.dart';
import '../widget_gallery/widget_gallery_screen.dart';
import 'custom_date_picker_sheet.dart';
import 'custom_time_picker_sheet.dart';
import 'reset_sheet.dart';
import 'share_card_sheet.dart';

const _kSinceUnitTabs = [
  (unit: DisplayUnit.days, label: 'Days'),
  (unit: DisplayUnit.weeksAndDays, label: 'Weeks'),
  (unit: DisplayUnit.monthsAndDays, label: 'Months'),
  (unit: DisplayUnit.yearsMonthsDays, label: 'Full'),
  (unit: DisplayUnit.liveHMS, label: 'Live'),
];

const _kUntilUnitTabs = [
  (unit: DisplayUnit.days, label: 'Days'),
  (unit: DisplayUnit.weeksAndDays, label: 'Weeks'),
  (unit: DisplayUnit.monthsAndDays, label: 'Months'),
  (unit: DisplayUnit.businessDays, label: 'Workdays'),
  (unit: DisplayUnit.yearsMonthsDays, label: 'Full'),
  (unit: DisplayUnit.liveHMS, label: 'Live'),
];

const _kMilestoneLadder = [1, 3, 7, 14, 30, 60, 90, 180, 365];

String _milestoneLabel(int days) {
  return switch (days) {
    1 => '1 day',
    3 => '3 days',
    7 => '1 week',
    14 => '2 weeks',
    30 => '1 month',
    60 => '2 months',
    90 => '3 months',
    180 => '6 months',
    365 => '1 year',
    _ => days % 365 == 0 ? '${days ~/ 365} years' : '$days days',
  };
}

String _shortBadgeLabel(int days) {
  return switch (days) {
    7 => '1w',
    14 => '2w',
    30 => '1m',
    60 => '2m',
    90 => '3m',
    180 => '6m',
    365 => '1y',
    _ => '${days}d',
  };
}

({int nextDays, int prevDays}) _computeNextMilestone(int currentDays) {
  var prev = 0;
  for (final m in _kMilestoneLadder) {
    if (currentDays < m) return (nextDays: m, prevDays: prev);
    prev = m;
  }
  final nextYear = ((currentDays ~/ 365) + 1) * 365;
  final prevYear = (currentDays ~/ 365) * 365;
  return (nextDays: nextYear, prevDays: prevYear);
}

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
  bool _showAllHistory = false;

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

  Future<void> _selectUnit(DayEvent event, DisplayUnit next) async {
    HapticFeedback.selectionClick();
    setState(() {
      _activeUnit = next;
      _now = DateTime.now();
    });
    _syncTimerState();
    await ref.read(dayCountActionsProvider).updateEventFields(
          event.id,
          DayEventsCompanion(
            displayUnit: Value(next),
            updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
  }

  Future<void> _handleReset(DayEvent event, int currentStreakDays) async {
    final res = await ResetSheet.show(
      context,
      title: event.title,
      currentStreakDays: currentStreakDays,
    );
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
      'Streak reset',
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

  Future<void> _toggleMilestoneReminder(DayEvent event, bool enabled) async {
    HapticFeedback.selectionClick();
    final actions = ref.read(dayCountActionsProvider);
    final currentOffsets =
        AppDatabase.parseReminderOffsets(event.reminderOffsets);
    final nextOffsets = enabled
        ? (currentOffsets.isEmpty ? [0] : currentOffsets)
        : <int>[];
    await actions.updateEventFields(
      event.id,
      DayEventsCompanion(
        reminderOffsets: Value(nextOffsets.toString()),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  Future<void> _pickStartDate(DayEvent event, LocalDate current) async {
    HapticFeedback.selectionClick();
    final maxD = event.mode == EventMode.since
        ? LocalDate.fromDateTime(DateTime.now())
        : null;
    final picked = await CustomDatePickerSheet.show(
      context,
      initialDate: current,
      title: event.mode == EventMode.since ? 'Start date' : 'Target date',
      maxDate: maxD,
    );
    if (picked == null) return;
    await ref.read(dayCountActionsProvider).updateEventFields(
          event.id,
          DayEventsCompanion(
            targetDate: Value(picked.toIsoString()),
            updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
          ),
        );
  }

  Future<void> _pickDailyCheckIn(DayEvent event, TimeOfDay current) async {
    HapticFeedback.selectionClick();
    final picked = await CustomTimePickerSheet.show(
      context,
      initialTime: current,
      title: 'Remind me daily',
    );
    if (picked == null) return;
    final actions = ref.read(dayCountActionsProvider);
    await actions.setSetting(
      'checkin_reminder_hour_${event.id}',
      picked.hour.toString(),
    );
    await actions.setSetting(
      'checkin_reminder_min_${event.id}',
      picked.minute.toString(),
    );
    await actions.updateEventFields(
      event.id,
      DayEventsCompanion(
        reminderHour: Value(picked.hour),
        reminderMinute: Value(picked.minute),
        updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
      ),
    );
  }

  int _computeCheckInStreak(List<CheckIn> checkIns, LocalDate today) {
    if (checkIns.isEmpty) return 0;
    final dates = checkIns.map((c) => LocalDate.parse(c.date)).toSet();
    final cursor = dates.contains(today)
        ? today
        : dates.contains(today.addDays(-1))
            ? today.addDays(-1)
            : null;
    if (cursor == null) return 0;
    var streak = 0;
    var d = cursor;
    while (dates.contains(d)) {
      streak++;
      d = d.addDays(-1);
    }
    return streak;
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final eventAsync = ref.watch(eventByIdProvider(widget.eventId));
    final settings = ref.watch(appSettingsProvider);
    final rawSettings =
        ref.watch(settingsRawProvider).value ?? const <String, String>{};
    final logsAsync = ref.watch(resetLogsForEventProvider(widget.eventId));
    final checkInsAsync = ref.watch(checkInsForEventProvider(widget.eventId));

    return eventAsync.when(
      loading: () => Scaffold(
        backgroundColor: dc.canvas,
        body: const SizedBox.shrink(),
      ),
      error: (err, _) => Scaffold(
        backgroundColor: dc.canvas,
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
            backgroundColor: dc.canvas,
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

        final isSince = event.mode == EventMode.since;
        final unitTabs = isSince ? _kSinceUnitTabs : _kUntilUnitTabs;
        var unit = _activeUnit ?? event.displayUnit;
        if (isSince && unit == DisplayUnit.businessDays) {
          unit = DisplayUnit.days;
        }
        if (_activeUnit == null && unit == DisplayUnit.liveHMS) {
          _activeUnit = DisplayUnit.liveHMS;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _syncTimerState();
          });
        }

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

        final logs = logsAsync.value ?? const <ResetLog>[];
        final checkIns = checkInsAsync.value ?? const <CheckIn>[];
        final todayLocal = LocalDate.fromDateTime(_now);
        final checkInStreak = _computeCheckInStreak(checkIns, todayLocal);
        final checkInByDate = {for (final c in checkIns) c.date: c};
        final todayCheckIn = checkInByDate[todayLocal.toIsoString()];

        final reminderEnabledForCheckIn =
            rawSettings['checkin_reminder_enabled_${event.id}'] == 'true';
        final checkInHour =
            int.tryParse(rawSettings['checkin_reminder_hour_${event.id}'] ?? '') ??
                21; // Default 9:00 PM
        final checkInMin =
            int.tryParse(rawSettings['checkin_reminder_min_${event.id}'] ?? '') ??
                0;
        final checkInTimeOfDay = TimeOfDay(hour: checkInHour, minute: checkInMin);
        final checkInTimeLabel = checkInTimeOfDay.format(context);
        final sinceStats = DateMathEngine.computeSinceStats(
          today: todayLocal,
          currentSinceDate: target,
          resetDates:
              logs.map((l) => LocalDate.parse(l.resetLocalDate)).toList(),
        );

        final resolvedDt = DateTime(
          result.resolvedDate.year,
          result.resolvedDate.month,
          result.resolvedDate.day,
        );
        final dateCaption = isSince
            ? 'since ${DateFormat('EEE, d MMM y').format(resolvedDt)}'
            : 'until ${DateFormat('EEE, d MMM y').format(resolvedDt)}';

        final reminderOffsets =
            AppDatabase.parseReminderOffsets(event.reminderOffsets);
        final remindersEnabled = reminderOffsets.isNotEmpty;
        final reminderCount = reminderOffsets.length;

        final heroAccent = isSince
            ? DayCountTokens.heroMint
            : DayCountTokens.heroLavender;
        final heroBgBase =
            dc.isDark ? const Color(0xFF1A1F1D) : const Color(0xFFFFFFFF);
        final heroBlobColor =
            heroAccent.withValues(alpha: dc.isDark ? 0.45 : 0.85);
        final heroInk = DayCountTokens.heroInk;
        final heroSub = DayCountTokens.heroSecondary;
        final chipRawBg = DayCountTokens.iconBgForKey(event.colorKey);
        final chipBg = chipRawBg.toARGB32() == 0xFFFFFFFF
            ? Colors.white.withValues(alpha: 0.9)
            : chipRawBg;
        final chipFg = DayCountTokens.iconFgForBg(chipRawBg);

        final isDayZeroSince =
            isSince && result.absDays == 0 && unit == DisplayUnit.days;
        final countNumeral = isDayZeroSince
            ? 'Today'
            : unit == DisplayUnit.days
                ? NumberFormat.decimalPattern().format(result.absDays)
                : formatted.primary;
        final countUnit = isDayZeroSince
            ? ''
            : unit == DisplayUnit.days
                ? (result.absDays == 1 ? 'day' : 'days')
                : '';

        final countSize = switch (unit) {
          DisplayUnit.liveHMS => 34.0,
          DisplayUnit.yearsMonthsDays => 38.0,
          DisplayUnit.monthsAndDays => 46.0,
          DisplayUnit.weeksAndDays => 50.0,
          _ => 72.0,
        };
        final milestoneInfo = _computeNextMilestone(result.absDays);
        final milestoneSpan =
            (milestoneInfo.nextDays - milestoneInfo.prevDays).clamp(1, 999999);
        final milestoneProgress =
            ((result.absDays - milestoneInfo.prevDays) / milestoneSpan)
                .clamp(0.0, 1.0);
        final daysToMilestone =
            (milestoneInfo.nextDays - result.absDays).clamp(0, 999999);

        final visibleLogs =
            _showAllHistory ? logs : logs.take(5).toList();
        final bestStreak = logs.isEmpty
            ? sinceStats.currentStreakDays
            : [
                sinceStats.currentStreakDays,
                ...logs.map((l) => l.previousStreakDays),
              ].reduce((a, b) => a > b ? a : b);

        final divColor =
            dc.isDark ? const Color(0xFF2A2A2D) : const Color(0xFFEEEDF1);
        final trackColor =
            dc.isDark ? const Color(0xFF2A2A2D) : const Color(0xFFEEEDF1);
        final topPad = MediaQuery.paddingOf(context).top;
        final bottomPad = MediaQuery.paddingOf(context).bottom;

        return Scaffold(
          backgroundColor: dc.canvas,
          body: Column(
            children: [
              // 1. Top bar: back chevron left, 3 × 40dp icon buttons right (edit, share, more)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screen - 8,
                  topPad + 6,
                  AppSpacing.screen - 6,
                  6,
                ),
                child: SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      CircleIconButton(
                        icon: LucideIcons.chevronLeft,
                        tooltip: 'Back',
                        size: 40,
                        iconSize: 22,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      CircleIconButton(
                        icon: LucideIcons.pencil,
                        tooltip: 'Edit',
                        size: 40,
                        iconSize: 20,
                        onTap: () => AddEditEventSheet.show(
                          context,
                          existingEvent: event,
                        ),
                      ),
                      const SizedBox(width: 2),
                      CircleIconButton(
                        icon: LucideIcons.share,
                        tooltip: 'Share',
                        size: 40,
                        iconSize: 20,
                        onTap: () => ShareCardSheet.show(
                          context,
                          event: event,
                          result: result,
                        ),
                      ),
                      const SizedBox(width: 2),
                      CircleIconButton(
                        icon: LucideIcons.ellipsis,
                        tooltip: 'More actions',
                        size: 40,
                        iconSize: 20,
                        onTap: () => EventActionSheet.show(
                          context,
                          event: event,
                          settings: settings,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Expanded(
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screen,
                    8,
                    AppSpacing.screen,
                    bottomPad + 32,
                  ),
                  children: [
                    // 2. Hero card (pastel mesh in event mode color, dark ink readable in both themes)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: heroBgBase,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            heroBlobColor,
                            Color.lerp(heroAccent, const Color(0xFFFFFFFF), dc.isDark ? 0.15 : 0.45)!,
                            Color.lerp(heroAccent, DayCountTokens.heroYellow, 0.35)!,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: chipBg,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: AppIcon(
                                  event.icon,
                                  size: 22,
                                  color: chipFg,
                                ),
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.58),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  isSince ? 'Since' : 'Until',
                                  style: TextStyle(
                                    fontFamily: AppTypography.family,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: heroInk,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            event.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTypography.family,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              letterSpacing: -0.4,
                              height: 1.15,
                              color: heroInk,
                            ),
                          ),
                          const SizedBox(height: 12),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
                                  transitionBuilder: (child, anim) =>
                                      FadeTransition(
                                    opacity: anim,
                                    child: SlideTransition(
                                      position: Tween<Offset>(
                                        begin: const Offset(0, 0.25),
                                        end: Offset.zero,
                                      ).animate(anim),
                                      child: child,
                                    ),
                                  ),
                                  child: Text(
                                    countNumeral,
                                    key: ValueKey('${unit.name}|$countNumeral'),
                                    style: TextStyle(
                                      fontFamily: AppTypography.family,
                                      fontSize: countSize,
                                      fontWeight: FontWeight.w600,
                                      height: 1.0,
                                      letterSpacing: -2.0,
                                      color: heroInk,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ),
                                if (countUnit.isNotEmpty) ...[
                                  const SizedBox(width: 6),
                                  Text(
                                    countUnit,
                                    style: TextStyle(
                                      fontFamily: AppTypography.family,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w500,
                                      color: heroSub,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 6),
                          PressableScale(
                            haptic: true,
                            onTap: () => _pickStartDate(event, target),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  dateCaption,
                                  style: TextStyle(
                                    fontFamily: AppTypography.family,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    color: heroSub,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Icon(
                                  LucideIcons.pencil,
                                  size: 12,
                                  color: heroSub.withValues(alpha: 0.75),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Unit switcher segmented track inside hero
                          Container(
                            height: 36,
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.50),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              children: [
                                for (final t in unitTabs)
                                  Expanded(
                                    child: PressableScale(
                                      haptic: true,
                                      onTap: () => _selectUnit(event, t.unit),
                                      child: AnimatedContainer(
                                        duration: AppMotion.fast,
                                        curve: AppMotion.easeOut,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: unit == t.unit
                                              ? const Color(0xFF141316)
                                              : Colors.transparent,
                                          borderRadius:
                                              BorderRadius.circular(15),
                                        ),
                                        child: FittedBox(
                                          fit: BoxFit.scaleDown,
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 4,
                                            ),
                                            child: Text(
                                              t.label,
                                              maxLines: 1,
                                              style: TextStyle(
                                                fontFamily: AppTypography.family,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: unit == t.unit
                                                    ? Colors.white
                                                    : heroInk,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Today's check-in card (Since events only, directly under hero)
                    if (isSince) ...[
                      _TodayCheckInCard(
                        event: event,
                        today: todayLocal,
                        checkInByDate: checkInByDate,
                        todayCheckIn: todayCheckIn,
                        streak: checkInStreak,
                        reminderEnabled: reminderEnabledForCheckIn,
                        reminderTimeLabel: checkInTimeLabel,
                        onCheckInToday: () async {
                          HapticFeedback.lightImpact();
                          final nowMs = DateTime.now().millisecondsSinceEpoch;
                          await ref.read(databaseProvider).upsertCheckIn(
                                eventId: event.id,
                                dateIso: todayLocal.toIsoString(),
                                createdAtMs: nowMs,
                                backfilled: false,
                              );
                        },
                        onUndoToday: () async {
                          HapticFeedback.lightImpact();
                          await ref.read(databaseProvider).deleteCheckIn(
                                event.id,
                                todayLocal.toIsoString(),
                              );
                        },
                        onToggleBackfill: (day) async {
                          HapticFeedback.lightImpact();
                          final key = day.toIsoString();
                          final db = ref.read(databaseProvider);
                          if (checkInByDate.containsKey(key)) {
                            await db.deleteCheckIn(event.id, key);
                            if (context.mounted) {
                              showRefSnackbar(
                                context,
                                'Removed check-in for ${DateFormat('d MMM').format(DateTime(day.year, day.month, day.day))}',
                              );
                            }
                          } else {
                            await db.upsertCheckIn(
                              eventId: event.id,
                              dateIso: key,
                              createdAtMs: DateTime.now().millisecondsSinceEpoch,
                              backfilled: true,
                            );
                            if (context.mounted) {
                              showRefSnackbar(
                                context,
                                'Checked in for ${DateFormat('d MMM').format(DateTime(day.year, day.month, day.day))}',
                              );
                            }
                          }
                        },
                        onToggleReminder: (v) async {
                          HapticFeedback.selectionClick();
                          final actions = ref.read(dayCountActionsProvider);
                          await actions.setSetting(
                            'checkin_reminder_enabled_${event.id}',
                            v.toString(),
                          );
                        },
                        onPickTime: () =>
                            _pickDailyCheckIn(event, checkInTimeOfDay),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // 3. Next milestone card (Since) OR Progress bar card (Until)
                    if (isSince)
                      RefCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Next milestone: ${_milestoneLabel(milestoneInfo.nextDays)}',
                                    style: AppTypography.titleRow(dc.ink),
                                  ),
                                ),
                                Text(
                                  '$daysToMilestone ${daysToMilestone == 1 ? 'day' : 'days'} to go',
                                  style: AppTypography.caption(dc.textSecondary),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TickProgressBar(
                              progress: milestoneProgress,
                              tickCount: 28,
                              height: 14,
                              filledColor: DayCountTokens.heroMint,
                              emptyColor: trackColor,
                            ),
                            const SizedBox(height: 14),
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Colors.white,
                                  Colors.white,
                                  Colors.transparent,
                                ],
                                stops: [0.0, 0.88, 1.0],
                              ).createShader(bounds),
                              blendMode: BlendMode.dstIn,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final m in _kMilestoneLadder.take(5)) ...[
                                      _MilestoneBadge(
                                        label: _shortBadgeLabel(m),
                                        earned: result.absDays >= m,
                                      ),
                                      const SizedBox(width: 6),
                                    ],
                                    const SizedBox(width: 16),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (result.progress != null)
                      RefCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Progress',
                                  style: AppTypography.titleRow(dc.ink),
                                ),
                                const Spacer(),
                                Text(
                                  '${(result.progress! * 100).round()}%',
                                  style: AppTypography.titleRow(dc.ink),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: SizedBox(
                                height: 6,
                                width: double.infinity,
                                child: Stack(
                                  children: [
                                    Container(color: trackColor),
                                    FractionallySizedBox(
                                      widthFactor:
                                          result.progress!.clamp(0.0, 1.0),
                                      child: Container(
                                        color: DayCountTokens.heroLavender,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16),

                    // 4. Stats (Since: only after at least one reset; quiet line otherwise)
                    if (isSince) ...[
                      if (logs.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Text(
                            'Your best streak and history will show here.',
                            style: AppTypography.caption(dc.textSecondary),
                          ),
                        )
                      else ...[
                        Row(
                          children: [
                            _StatTile(
                              label: 'Current',
                              value: '${sinceStats.currentStreakDays}',
                            ),
                            const SizedBox(width: 10),
                            _StatTile(
                              label: 'Best streak',
                              value: '$bestStreak',
                            ),
                            const SizedBox(width: 10),
                            _StatTile(
                              label: 'Resets',
                              value: '${logs.length}',
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // 5. History card (only when logs exist)
                        RefCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Text(
                                  'History',
                                  style: AppTypography.titleRow(dc.ink),
                                ),
                              ),
                              for (var i = 0; i < visibleLogs.length; i++) ...[
                                Container(height: 1, color: divColor),
                                _HistoryRow(log: visibleLogs[i]),
                              ],
                              if (logs.length > 5) ...[
                                Container(height: 1, color: divColor),
                                PressableScale(
                                  onTap: () => setState(
                                    () => _showAllHistory = !_showAllHistory,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    child: Center(
                                      child: Text(
                                        _showAllHistory
                                            ? 'Show less'
                                            : 'Show all (${logs.length})',
                                        style: AppTypography.caption(dc.ink)
                                            .copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                    ],

                    // 6. Single grouped Settings card
                    RefCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          if (isSince) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Milestone reminders',
                                          style: AppTypography.titleRow(dc.ink),
                                        ),
                                        Text(
                                          'Notify me when I hit a milestone',
                                          style: AppTypography.caption(
                                            dc.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  RefToggle(
                                    value: remindersEnabled,
                                    onChanged: (v) =>
                                        _toggleMilestoneReminder(event, v),
                                  ),
                                ],
                              ),
                            ),
                            Container(height: 1, color: divColor),
                          ] else ...[
                            _GroupedRow(
                              icon: LucideIcons.repeat,
                              label: 'Repeat',
                              value: event.repeatFrequency.label,
                              onTap: () => AddEditEventSheet.show(
                                context,
                                existingEvent: event,
                              ),
                            ),
                            Container(height: 1, color: divColor),
                            _GroupedRow(
                              icon: LucideIcons.bell,
                              label: 'Reminders',
                              value: reminderCount == 0
                                  ? 'Off'
                                  : '$reminderCount active',
                              onTap: () => AddEditEventSheet.show(
                                context,
                                existingEvent: event,
                              ),
                            ),
                            Container(height: 1, color: divColor),
                          ],
                          _GroupedRow(
                            icon: LucideIcons.layoutGrid,
                            label: 'Add to home screen',
                            value: '',
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => WidgetGalleryScreen(
                                  initialEventId: event.id,
                                ),
                              ),
                            ),
                          ),
                          if (event.notes.isNotEmpty) ...[
                            Container(height: 1, color: divColor),
                            _GroupedRow(
                              icon: LucideIcons.fileText,
                              label: 'Notes',
                              value: event.notes,
                              onTap: () => AddEditEventSheet.show(
                                context,
                                existingEvent: event,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    // 7. Quiet outlined Reset pill at the bottom (Since only)
                    if (isSince) ...[
                      const SizedBox(height: 24),
                      PressableScale(
                        haptic: true,
                        onTap: () => _handleReset(
                          event,
                          sinceStats.currentStreakDays,
                        ),
                        child: Container(
                          height: 48,
                          width: double.infinity,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: dc.ink.withValues(alpha: 0.15),
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                LucideIcons.rotateCcw,
                                size: 16,
                                color: dc.ink,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'I slipped, reset',
                                style: TextStyle(
                                  fontFamily: AppTypography.family,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: dc.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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

class _TodayCheckInCard extends StatelessWidget {
  const _TodayCheckInCard({
    required this.event,
    required this.today,
    required this.checkInByDate,
    required this.todayCheckIn,
    required this.streak,
    required this.reminderEnabled,
    required this.reminderTimeLabel,
    required this.onCheckInToday,
    required this.onUndoToday,
    required this.onToggleBackfill,
    required this.onToggleReminder,
    required this.onPickTime,
  });

  final DayEvent event;
  final LocalDate today;
  final Map<String, CheckIn> checkInByDate;
  final CheckIn? todayCheckIn;
  final int streak;
  final bool reminderEnabled;
  final String reminderTimeLabel;
  final VoidCallback onCheckInToday;
  final VoidCallback onUndoToday;
  final ValueChanged<LocalDate> onToggleBackfill;
  final ValueChanged<bool> onToggleReminder;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final todayDt = DateTime(today.year, today.month, today.day);
    final monday = today.addDays(-(todayDt.weekday - 1));
    final weekDays = List.generate(7, (i) => monday.addDays(i));
    const dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final divColor =
        dc.isDark ? const Color(0xFF2A2A2D) : const Color(0xFFEEEDF1);
    final missedFill =
        dc.isDark ? const Color(0xFF2A2A2D) : const Color(0xFFEEEDF1);

    final checkedInAtLabel = todayCheckIn == null
        ? ''
        : DateFormat('h:mm a').format(
            DateTime.fromMillisecondsSinceEpoch(todayCheckIn!.createdAt),
          );

    return RefCard(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "Today's check-in",
                style: TextStyle(
                  fontFamily: AppTypography.family,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: dc.ink,
                ),
              ),
              const Spacer(),
              if (streak > 0)
                Text(
                  '$streak-day streak',
                  style: AppTypography.caption(dc.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // 7-day Mon-Sun week strip
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                Builder(
                  builder: (_) {
                    final d = weekDays[i];
                    final isToday = d == today;
                    final isFuture = d > today;
                    final checked = checkInByDate.containsKey(d.toIsoString());
                    final daysAgo = d.daysUntil(today);
                    final canBackfill =
                        !isToday && !isFuture && daysAgo >= 1 && daysAgo <= 7;

                    return Column(
                      children: [
                        Text(
                          dayLetters[i],
                          style: TextStyle(
                            fontFamily: AppTypography.family,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: dc.textTertiary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        GestureDetector(
                          onTap: canBackfill ? () => onToggleBackfill(d) : null,
                          child: AnimatedScale(
                            scale: checked ? 1.0 : 0.96,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutBack,
                            child: Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: checked
                                    ? dc.black
                                    : (isToday || isFuture)
                                        ? Colors.transparent
                                        : missedFill,
                                border: checked
                                    ? null
                                    : isToday
                                        ? Border.all(
                                            color: dc.black,
                                            width: 1.5,
                                          )
                                        : isFuture
                                            ? Border.all(
                                                color: dc.ink.withValues(
                                                  alpha: 0.10,
                                                ),
                                                width: 1,
                                              )
                                            : null,
                              ),
                              child: checked
                                  ? Icon(
                                      LucideIcons.check,
                                      size: 16,
                                      color: dc.onBlack,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
          const SizedBox(height: 16),

          // Primary Check-in pill OR Checked-in mint success row
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: todayCheckIn == null
                ? PressableScale(
                    key: const ValueKey('btn-checkin'),
                    haptic: true,
                    onTap: onCheckInToday,
                    child: Container(
                      height: 52,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: dc.black,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.check,
                            size: 18,
                            color: dc.onBlack,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Check in for today',
                            style: TextStyle(
                              fontFamily: AppTypography.family,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: dc.onBlack,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : Container(
                    key: const ValueKey('row-checkedin'),
                    height: 52,
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: DayCountTokens.heroMint,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          LucideIcons.check,
                          size: 18,
                          color: DayCountTokens.heroInk,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Checked in at $checkedInAtLabel',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTypography.family,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: DayCountTokens.heroInk,
                            ),
                          ),
                        ),
                        PressableScale(
                          haptic: true,
                          onTap: onUndoToday,
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 8,
                            ),
                            child: Text(
                              'Undo',
                              style: TextStyle(
                                fontFamily: AppTypography.family,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: DayCountTokens.heroInk,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),

          const SizedBox(height: 14),
          Container(height: 1, color: divColor),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Icon(LucideIcons.bell, size: 17, color: dc.ink),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Remind me daily',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleRow(dc.ink).copyWith(fontSize: 14),
                  ),
                ),
                PressableScale(
                  haptic: true,
                  onTap: onPickTime,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: dc.cardMuted,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      reminderTimeLabel,
                      style: TextStyle(
                        fontFamily: AppTypography.family,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: dc.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                RefToggle(
                  value: reminderEnabled,
                  onChanged: onToggleReminder,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MilestoneBadge extends StatelessWidget {
  const _MilestoneBadge({required this.label, required this.earned});

  final String label;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: earned ? DayCountTokens.heroMint : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        border: earned
            ? null
            : Border.all(color: dc.hairline, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (earned) ...[
            const Icon(
              LucideIcons.check,
              size: 11,
              color: DayCountTokens.heroInk,
            ),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: earned ? DayCountTokens.heroInk : dc.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: dc.card,
          borderRadius: BorderRadius.circular(20),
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
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: AppTypography.family,
                fontSize: 28,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.8,
                color: dc.ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.log});

  final ResetLog log;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final endLocal = LocalDate.parse(log.resetLocalDate);
    final endDt = DateTime(endLocal.year, endLocal.month, endLocal.day);
    final startDt = endDt.subtract(Duration(days: log.previousStreakDays));
    final rangeStr =
        '${DateFormat('d MMM').format(startDt)} – ${DateFormat('d MMM y').format(endDt)}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${log.previousStreakDays} ${log.previousStreakDays == 1 ? 'day' : 'days'}',
                style: AppTypography.titleRow(dc.ink).copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const Spacer(),
              Text(
                rangeStr,
                style: AppTypography.caption(dc.textSecondary),
              ),
            ],
          ),
          if (log.note.isNotEmpty) ...[
            const SizedBox(height: 3),
            Text(
              log.note,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption(dc.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

class _GroupedRow extends StatelessWidget {
  const _GroupedRow({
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
    return PressableScale(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Icon(icon, size: 18, color: dc.ink),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleRow(dc.ink),
                ),
              ),
              if (value.isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption(dc.textSecondary),
                  ),
                ),
              ],
              const SizedBox(width: 6),
              Icon(
                LucideIcons.chevronRight,
                size: 16,
                color: dc.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
