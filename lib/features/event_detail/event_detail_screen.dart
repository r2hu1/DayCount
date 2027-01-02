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
import '../../core/design_system/card_appearance.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';
import '../event_editor/add_edit_event_sheet.dart';
import '../home/event_action_sheet.dart';
import '../widget_gallery/widget_gallery_screen.dart';
import 'custom_date_picker_sheet.dart';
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

String _formatReminderSummary(List<int> offsets) {
  if (offsets.isEmpty) return 'Off';
  final sorted = [...offsets]..sort();
  String label(int d) => switch (d) {
        0 => 'On the day',
        1 => '1 day before',
        3 => '3 days before',
        7 => '1 week before',
        30 => '1 month before',
        _ => '$d days before',
      };
  return sorted.map(label).join(', ');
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

  Future<void> _handleReset(DayEvent event, int currentCountDays) async {
    final res = await ResetSheet.show(
      context,
      title: event.title,
      currentStreakDays: currentCountDays,
    );
    if (res == null || !mounted) return;

    final db = ref.read(databaseProvider);
    final actions = ref.read(dayCountActionsProvider);
    final oldTargetDate = event.targetDate;
    final oldUpdatedAt = event.updatedAt;
    final prevStart = LocalDate.parse(oldTargetDate);
    final prevDays = prevStart.daysUntil(res.resetDate).clamp(0, 999999);
    final logId = kUuid.v4();
    final nowMs = DateTime.now().millisecondsSinceEpoch;

    await db.upsertResetLog(
      ResetLogsCompanion.insert(
        id: logId,
        eventId: event.id,
        resetAt: nowMs,
        resetLocalDate: res.resetDate.toIsoString(),
        previousStreakDays: prevDays,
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

  Future<void> _toggleMilestoneAlerts(DayEvent event, bool enabled) async {
    HapticFeedback.selectionClick();
    final actions = ref.read(dayCountActionsProvider);
    final nextOffsets = enabled ? [7, 30, 100, 365] : <int>[];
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

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final eventAsync = ref.watch(eventByIdProvider(widget.eventId));
    final settings = ref.watch(appSettingsProvider);
    final logsAsync = ref.watch(resetLogsForEventProvider(widget.eventId));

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
        final isToday = result.signedDaysDelta == 0;
        final isCompletedUntil = !isSince && result.signedDaysDelta < 0;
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

        final logs = logsAsync.value ?? const <ResetLog>[];
        final resolvedDt = DateTime(
          result.resolvedDate.year,
          result.resolvedDate.month,
          result.resolvedDate.day,
        );
        final dateShortLabel = DateFormat('EEE, d MMM y').format(resolvedDt);
        final dateLineText = isCompletedUntil
            ? 'Ended $dateShortLabel'
            : isSince
                ? 'Since $dateShortLabel'
                : 'On $dateShortLabel';

        final pillLabel = isCompletedUntil
            ? 'Done'
            : isSince
                ? 'Since'
                : 'Until';
        final pillIcon = isCompletedUntil
            ? LucideIcons.circleCheck
            : isSince
                ? LucideIcons.arrowUpRight
                : LucideIcons.arrowDownRight;

        final reminderOffsets =
            AppDatabase.parseReminderOffsets(event.reminderOffsets);
        final milestoneAlertsEnabled = reminderOffsets.isNotEmpty;
        final reminderSummary = _formatReminderSummary(reminderOffsets);

        final customApp = ref.watch(allCardAppearancesProvider)[event.id];
        final hasCustomGrad = customApp != null && !customApp.isNone;
        // Keep text legible against the untouched background surface:
        // dark custom gradients use light ink/translucent dark-mode tokens;
        // default HeroMeshContainer is currently a light pastel surface.
        final useDarkSurfaceTokens = hasCustomGrad && customApp.isDarkGradient;
        final heroInk = useDarkSurfaceTokens
            ? const Color(0xFFF5F4F7)
            : const Color(0xFF141316);
        final heroSub = useDarkSurfaceTokens
            ? const Color(0xFF9A9A9E)
            : (hasCustomGrad
                ? customApp.secondaryInk
                : const Color(0xFF7A7A7C));
        final chipBg = useDarkSurfaceTokens
            ? Colors.white.withValues(alpha: 0.10)
            : Colors.white.withValues(alpha: 0.80);
        final chipFg = heroInk;
        final pillBg = useDarkSurfaceTokens
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.white.withValues(alpha: 0.70);
        final selectorTrackBg = useDarkSurfaceTokens
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.60);
        final selectorThumbBg = useDarkSurfaceTokens
            ? const Color(0xFFFFFFFF)
            : const Color(0xFF141316);
        final selectorThumbFg = useDarkSurfaceTokens
            ? const Color(0xFF141316)
            : const Color(0xFFFFFFFF);
        final selectorInactiveFg = heroInk.withValues(alpha: 0.70);

        final milestoneInfo = _computeNextMilestone(result.absDays);
        final milestoneProgress =
            (result.absDays / milestoneInfo.nextDays.clamp(1, 999999))
                .clamp(0.0, 1.0);
        final daysToMilestone =
            (milestoneInfo.nextDays - result.absDays).clamp(0, 999999);
        final visibleMilestones = <int>[];
        if (result.absDays >= 365) {
          final nextYear = ((result.absDays ~/ 365) + 1) * 365;
          final startYear = (nextYear - 365 * 2).clamp(365, nextYear);
          for (var y = startYear; visibleMilestones.length < 5; y += 365) {
            visibleMilestones.add(y);
          }
        } else {
          final nextIdx = _kMilestoneLadder.indexOf(milestoneInfo.nextDays);
          final safeNext = nextIdx == -1 ? _kMilestoneLadder.length - 1 : nextIdx;
          final startIdx = (safeNext - 2).clamp(0, _kMilestoneLadder.length - 5);
          for (var i = startIdx; i < startIdx + 5; i++) {
            visibleMilestones.add(_kMilestoneLadder[i]);
          }
        }

        final visibleLogs = _showAllHistory ? logs : logs.take(5).toList();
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
              // Top bar: back chevron left, 3 × 40dp icon buttons right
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
                    // Hero card (background/gradient untouched; inner content redesigned)
                    Builder(
                      builder: (_) {
                        final activeTabIndex = unitTabs
                            .indexWhere((t) => t.unit == unit)
                            .clamp(0, unitTabs.length - 1);
                        final screenWidth = MediaQuery.sizeOf(context).width;
                        final compactTabs =
                            unitTabs.length >= 6 && screenWidth < 460;

                        final heroContent = Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header row: 56px icon tile left, 28px direction pill right
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 56,
                                  height: 56,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: chipBg,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: AppIcon(
                                    event.icon,
                                    size: 24,
                                    color: chipFg,
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  height: 28,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: pillBg,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(pillIcon, size: 13, color: heroInk),
                                      const SizedBox(width: 5),
                                      Text(
                                        pillLabel,
                                        style: TextStyle(
                                          fontFamily: AppTypography.family,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                          color: heroInk,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Title (24px SemiBold, max 2 lines with ellipsis)
                            Text(
                              event.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTypography.family,
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.4,
                                height: 1.18,
                                color: heroInk,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Smoothly animates card height per unit format
                            AnimatedSize(
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutCubic,
                              alignment: Alignment.centerLeft,
                              child: SizedBox(
                                width: double.infinity,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 150),
                                  switchInCurve: Curves.easeOut,
                                  switchOutCurve: Curves.easeOut,
                                  layoutBuilder: (currentChild, previousChildren) =>
                                      Stack(
                                    alignment: Alignment.centerLeft,
                                    children: [
                                      ...previousChildren,
                                      ?currentChild,
                                    ],
                                  ),
                                  child: KeyedSubtree(
                                    key: ValueKey(unit.name),
                                    child: _HeroBigCounter(
                                      unit: unit,
                                      result: result,
                                      liveDelta: liveDelta,
                                      isToday: isToday,
                                      isCompletedUntil: isCompletedUntil,
                                      ink: heroInk,
                                      sub: heroSub,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Date line (15px Regular, calendar icon inline)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  LucideIcons.calendar,
                                  size: 14,
                                  color: heroSub,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    dateLineText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: AppTypography.family,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w400,
                                      color: heroSub,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Sliding equal-width segmented control
                            _SlidingUnitSelector(
                              labels: [
                                for (final t in unitTabs)
                                  compactTabs
                                      ? _shortTabLabel(t.unit)
                                      : t.label,
                              ],
                              selectedIndex: activeTabIndex,
                              trackColor: selectorTrackBg,
                              thumbColor: selectorThumbBg,
                              activeTextColor: selectorThumbFg,
                              inactiveTextColor: selectorInactiveFg,
                              onSelected: (idx) {
                                HapticFeedback.selectionClick();
                                _selectUnit(event, unitTabs[idx].unit);
                              },
                            ),
                          ],
                        );
                        if (hasCustomGrad) {
                          return Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              gradient: customApp.toGradient(),
                              borderRadius: AppRadii.heroRadius,
                            ),
                            child: heroContent,
                          );
                        }
                        return HeroMeshContainer(
                          padding: const EdgeInsets.all(24),
                          child: heroContent,
                        );
                      },
                    ),
                    const SizedBox(height: 16),

                    // Next milestone card (Since) OR Progress bar card (Until)
                    if (isSince) ...[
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
                            LayoutBuilder(
                              builder: (_, constraints) {
                                final count =
                                    ((constraints.maxWidth + 3) / 7).floor().clamp(1, 80);
                                return TickProgressBar(
                                  progress: milestoneProgress,
                                  tickCount: count,
                                  height: 14,
                                  filledColor: DayCountTokens.heroMint,
                                  emptyColor: trackColor,
                                );
                              },
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                for (var i = 0; i < visibleMilestones.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 6),
                                  Expanded(
                                    child: _MilestoneBadge(
                                      label: _shortBadgeLabel(
                                        visibleMilestones[i],
                                      ),
                                      earned:
                                          result.absDays >= visibleMilestones[i],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ] else if (result.progress != null) ...[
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
                            LayoutBuilder(
                              builder: (_, constraints) {
                                final count =
                                    ((constraints.maxWidth + 3) / 7).floor().clamp(1, 80);
                                return TickProgressBar(
                                  progress: result.progress!.clamp(0.0, 1.0),
                                  tickCount: count,
                                  height: 14,
                                  filledColor: DayCountTokens.heroLavender,
                                  emptyColor: trackColor,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Standalone date card (above Repeat / Reminders)
                    RefCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _GroupedRow(
                        icon: LucideIcons.calendar,
                        label: isSince ? 'Since date' : 'Until date',
                        value: dateShortLabel,
                        onTap: () => _pickStartDate(event, target),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Reminders card (date/milestone based, NOT daily habits)
                    RefCard(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          if (isSince) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                children: [
                                  Icon(
                                    LucideIcons.bell,
                                    size: 18,
                                    color: dc.ink,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Milestone alerts',
                                          style: AppTypography.titleRow(dc.ink),
                                        ),
                                        Text(
                                          '7, 30, 100, 365 days & yearly',
                                          style: AppTypography.caption(
                                            dc.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  RefToggle(
                                    value: milestoneAlertsEnabled,
                                    onChanged: (v) =>
                                        _toggleMilestoneAlerts(event, v),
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
                              value: reminderSummary,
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

                    // Past counts list (Since only, shown only when >= 1 reset exists)
                    if (isSince && logs.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      RefCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                'Past counts',
                                style: AppTypography.titleRow(dc.ink),
                              ),
                            ),
                            for (var i = 0; i < visibleLogs.length; i++) ...[
                              Container(height: 1, color: divColor),
                              _PastCountRow(log: visibleLogs[i]),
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

                    // Quiet outlined Reset pill at the bottom (Since only)
                    if (isSince) ...[
                      const SizedBox(height: 24),
                      PressableScale(
                        haptic: true,
                        onTap: () => _handleReset(event, result.absDays),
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
        border: earned ? null : Border.all(color: dc.hairline, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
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

class _PastCountRow extends StatelessWidget {
  const _PastCountRow({required this.log});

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
                const SizedBox(width: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: Text(
                    value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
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

String _shortTabLabel(DisplayUnit unit) {
  return switch (unit) {
    DisplayUnit.days => 'Days',
    DisplayUnit.weeksAndDays => 'Wks',
    DisplayUnit.monthsAndDays => 'Mos',
    DisplayUnit.businessDays => 'Work',
    DisplayUnit.yearsMonthsDays => 'Full',
    DisplayUnit.liveHMS => 'Live',
    DisplayUnit.percentage => '%',
  };
}

class _HeroBigCounter extends StatelessWidget {
  const _HeroBigCounter({
    required this.unit,
    required this.result,
    required this.liveDelta,
    required this.isToday,
    required this.isCompletedUntil,
    required this.ink,
    required this.sub,
  });

  final DisplayUnit unit;
  final EventCountResult result;
  final Duration? liveDelta;
  final bool isToday;
  final bool isCompletedUntil;
  final Color ink;
  final Color sub;

  @override
  Widget build(BuildContext context) {
    final nf = NumberFormat.decimalPattern();
    final agoText = isCompletedUntil ? ' ago' : '';

    if (isToday && unit != DisplayUnit.liveHMS) {
      return Text(
        'Today',
        style: TextStyle(
          fontFamily: AppTypography.family,
          fontSize: 72,
          fontWeight: FontWeight.w600,
          height: 1.0,
          letterSpacing: -1.44,
          color: ink,
        ),
      );
    }

    final bd = result.breakdown;

    Widget spanPair(
      int value,
      String singular,
      String plural, {
      double numSize = 72,
      double unitSize = 24,
      String trailing = '',
    }) {
      final word = value == 1 ? singular : plural;
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: nf.format(value),
              style: TextStyle(
                fontFamily: AppTypography.family,
                fontSize: numSize,
                fontWeight: FontWeight.w600,
                height: 1.0,
                letterSpacing: -numSize * 0.02,
                color: ink,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            TextSpan(
              text: ' $word$trailing',
              style: TextStyle(
                fontFamily: AppTypography.family,
                fontSize: unitSize,
                fontWeight: FontWeight.w500,
                height: 1.0,
                color: sub,
              ),
            ),
          ],
        ),
      );
    }

    switch (unit) {
      case DisplayUnit.days:
      case DisplayUnit.percentage:
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: spanPair(result.absDays, 'day', 'days', trailing: agoText),
        );

      case DisplayUnit.businessDays:
        return FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: spanPair(
            result.businessDays,
            'workday',
            'workdays',
            trailing: agoText,
          ),
        );

      case DisplayUnit.weeksAndDays:
        final parts = <Widget>[
          spanPair(
            bd.weeks,
            'week',
            'weeks',
            numSize: 56,
            unitSize: 22,
            trailing: bd.daysAfterWeeks == 0 ? agoText : '',
          ),
          if (bd.daysAfterWeeks > 0)
            spanPair(
              bd.daysAfterWeeks,
              'day',
              'days',
              numSize: 56,
              unitSize: 22,
              trailing: agoText,
            ),
        ];
        return Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: parts,
        );

      case DisplayUnit.monthsAndDays:
        final parts = <Widget>[
          spanPair(
            bd.monthsTotal,
            'month',
            'months',
            numSize: 56,
            unitSize: 22,
            trailing: bd.daysAfterTotalMonths == 0 ? agoText : '',
          ),
          if (bd.daysAfterTotalMonths > 0)
            spanPair(
              bd.daysAfterTotalMonths,
              'day',
              'days',
              numSize: 56,
              unitSize: 22,
              trailing: agoText,
            ),
        ];
        return Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: parts,
        );

      case DisplayUnit.yearsMonthsDays:
        final items = <(int, String, String)>[
          if (bd.years > 0) (bd.years, 'year', 'years'),
          if (bd.months > 0) (bd.months, 'month', 'months'),
          if (bd.daysAfterMonths > 0 || (bd.years == 0 && bd.months == 0))
            (bd.daysAfterMonths, 'day', 'days'),
        ];
        return Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            for (var i = 0; i < items.length; i++)
              spanPair(
                items[i].$1,
                items[i].$2,
                items[i].$3,
                numSize: 48,
                unitSize: 20,
                trailing: i == items.length - 1 ? agoText : '',
              ),
          ],
        );

      case DisplayUnit.liveHMS:
        final d = liveDelta ?? Duration.zero;
        final absSec = d.inSeconds.abs();
        final hh = ((absSec % 86400) ~/ 3600).toString().padLeft(2, '0');
        final mm = ((absSec % 3600) ~/ 60).toString().padLeft(2, '0');
        final ss = (absSec % 60).toString().padLeft(2, '0');
        final numStyle = TextStyle(
          fontFamily: AppTypography.family,
          fontSize: 28,
          fontWeight: FontWeight.w500,
          height: 1.0,
          color: ink,
          fontFeatures: const [FontFeature.tabularFigures()],
        );
        final unitStyle = TextStyle(
          fontFamily: AppTypography.family,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.0,
          color: sub,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: spanPair(
                result.absDays,
                'day',
                'days',
                numSize: 60,
                unitSize: 22,
                trailing: agoText,
              ),
            ),
            const SizedBox(height: 8),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: hh, style: numStyle),
                  TextSpan(text: 'h  ', style: unitStyle),
                  TextSpan(text: mm, style: numStyle),
                  TextSpan(text: 'm  ', style: unitStyle),
                  TextSpan(text: ss, style: numStyle),
                  TextSpan(text: 's', style: unitStyle),
                ],
              ),
            ),
          ],
        );
    }
  }
}

class _SlidingUnitSelector extends StatelessWidget {
  const _SlidingUnitSelector({
    required this.labels,
    required this.selectedIndex,
    required this.trackColor,
    required this.thumbColor,
    required this.activeTextColor,
    required this.inactiveTextColor,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final Color trackColor;
  final Color thumbColor;
  final Color activeTextColor;
  final Color inactiveTextColor;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final count = labels.length;
    final safeIdx = selectedIndex.clamp(0, count - 1);

    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: LayoutBuilder(
        builder: (_, constraints) {
          final segWidth = constraints.maxWidth / count;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                left: safeIdx * segWidth,
                top: 0,
                bottom: 0,
                width: segWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: thumbColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < count; i++)
                    Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onSelected(i),
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOut,
                                style: TextStyle(
                                  fontFamily: AppTypography.family,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: i == safeIdx
                                      ? activeTextColor
                                      : inactiveTextColor,
                                ),
                                child: Text(
                                  labels[i],
                                  maxLines: 1,
                                  softWrap: false,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
