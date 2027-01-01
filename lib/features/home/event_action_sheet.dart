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
import '../../core/models/app_settings.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';
import '../event_detail/reset_sheet.dart';
import '../event_detail/share_card_sheet.dart';
import '../event_editor/add_edit_event_sheet.dart';
import '../event_editor/card_appearance_sheet.dart';
import '../widget_gallery/widget_gallery_screen.dart';

class EventActionSheet extends ConsumerStatefulWidget {
  const EventActionSheet({
    super.key,
    required this.event,
    required this.settings,
  });

  final DayEvent event;
  final AppSettings settings;

  static Future<void> show(
    BuildContext context, {
    required DayEvent event,
    required AppSettings settings,
  }) {
    HapticFeedback.lightImpact();
    return showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: const Color(0x59000000), // 35% black scrim
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (ctx, _, _) => Align(
        alignment: Alignment.bottomCenter,
        child: EventActionSheet(event: event, settings: settings),
      ),
      transitionBuilder: (ctx, anim, _, child) {
        final reduce = MediaQuery.disableAnimationsOf(ctx);
        final isClosing = anim.status == AnimationStatus.reverse;
        final curved = CurvedAnimation(
          parent: anim,
          curve: isClosing ? Curves.easeIn : Curves.easeOutCubic,
        );
        if (reduce) {
          return FadeTransition(opacity: curved, child: child);
        }
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.08),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  ConsumerState<EventActionSheet> createState() => _EventActionSheetState();
}

class _EventActionSheetState extends ConsumerState<EventActionSheet> {
  bool _confirmingDelete = false;
  double _dragOffset = 0;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final e = widget.event;
    final actions = ref.read(dayCountActionsProvider);
    final isDark = dc.isDark;
    final danger = isDark ? const Color(0xFFFF6B5E) : const Color(0xFFD92D20);
    final handleColor =
        isDark ? const Color(0xFF3A3A3D) : const Color(0xFFD9D9DD);
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);

    final target = LocalDate.parse(e.targetDate);
    final start = e.startDate != null ? LocalDate.parse(e.startDate!) : null;
    final result = DateMathEngine.evaluate(
      now: DateTime.now(),
      mode: e.mode,
      sinceFlavor: e.sinceFlavor,
      targetDate: target,
      startDate: start,
      usualGapDays: e.usualGapDays,
      repeatFrequency: e.repeatFrequency,
      customRepeatInterval: e.customRepeatInterval,
      pastBehavior: e.pastBehavior,
      feb29Rule: widget.settings.feb29Rule,
      weekendWeekdays: widget.settings.weekendPreset.weekdays,
      includesTime: e.includesTime,
      targetMinutes: e.targetMinutes,
    );

    final isToday = result.signedDaysDelta == 0;
    final dateShort = DateFormat('d MMM y').format(
      DateTime(
        result.resolvedDate.year,
        result.resolvedDate.month,
        result.resolvedDate.day,
      ),
    );
    final dateLong = DateFormat('d MMMM y').format(
      DateTime(
        result.resolvedDate.year,
        result.resolvedDate.month,
        result.resolvedDate.day,
      ),
    );
    final repeatSuffix = e.repeatFrequency == RepeatFrequency.none
        ? ''
        : ' · repeats ${e.repeatFrequency.label.toLowerCase()}';
    final offsets = AppDatabase.parseReminderOffsets(e.reminderOffsets);
    final reminderText = offsets.isEmpty
        ? 'Off'
        : offsets.first == 0
            ? 'On the day'
            : offsets.first == 1
                ? '1 day before'
                : '${offsets.first.abs()} days before';

    final iconBg = DayCountTokens.iconBgForKey(e.colorKey);
    final iconFg = DayCountTokens.iconFgForBg(iconBg);
    final headerSemantics = result.effectiveMode == EventMode.until
        ? '${e.title}, ${isToday ? "today" : "${result.absDays} days until"} $dateLong'
        : '${e.title}, ${isToday ? "today" : "${result.absDays} days since"} $dateLong';

    return Material(
      type: MaterialType.transparency,
      child: GestureDetector(
        onVerticalDragUpdate: (d) {
          setState(() {
            _dragOffset = (_dragOffset + d.delta.dy).clamp(0.0, double.infinity);
          });
        },
        onVerticalDragCancel: () {
          setState(() => _dragOffset = 0);
        },
        onVerticalDragEnd: (d) {
          final velocity = d.primaryVelocity ?? 0;
          final draggedUp = velocity < -150;
          final shouldDismiss =
              !draggedUp && (_dragOffset > 120 || velocity > 700);
          if (shouldDismiss) {
            Navigator.of(context).pop();
          } else {
            setState(() => _dragOffset = 0);
          }
        },
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: _dragOffset),
          duration: _dragOffset == 0
              ? const Duration(milliseconds: 180)
              : Duration.zero,
          curve: Curves.easeOutCubic,
          builder: (_, offset, child) => Transform.translate(
            offset: Offset(0, offset),
            child: child,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              8,
              0,
              8,
              bottomInset + 8,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: maxHeight),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                decoration: BoxDecoration(
                  color: dc.card,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: SingleChildScrollView(
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Grab handle 36×4dp with 8dp above and below
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Container(
                            width: 36,
                            height: 4,
                            decoration: BoxDecoration(
                              color: handleColor,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),

                        if (_confirmingDelete)
                          _DeleteConfirmation(
                            title: e.title,
                            danger: danger,
                            onCancel: () {
                              HapticFeedback.lightImpact();
                              setState(() => _confirmingDelete = false);
                            },
                            onConfirm: () async {
                              HapticFeedback.mediumImpact();
                              final rootNav = Navigator.of(context);
                              final messenger = ScaffoldMessenger.of(context);
                              rootNav.pop();
                              await actions.softDeleteEvent(e.id);
                              messenger.hideCurrentSnackBar();
                              messenger.showSnackBar(
                                SnackBar(
                                  duration: const Duration(seconds: 5),
                                  behavior: SnackBarBehavior.floating,
                                  margin: const EdgeInsets.all(16),
                                  backgroundColor: dc.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  content: Text(
                                    '${e.title} deleted',
                                    style: AppTypography.body(dc.onBlack),
                                  ),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    textColor: dc.onBlack,
                                    onPressed: () => actions.restoreEvent(e.id),
                                  ),
                                ),
                              );
                            },
                          )
                        else ...[
                          // 1. Header
                          Semantics(
                            label: headerSemantics,
                            excludeSemantics: true,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: iconBg.toARGB32() ==
                                              dc.card.toARGB32()
                                          ? dc.cardMuted
                                          : iconBg,
                                      shape: BoxShape.circle,
                                    ),
                                    child: AppIcon(
                                      e.icon,
                                      size: 22,
                                      color: iconFg,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          e.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontFamily: AppTypography.family,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w600,
                                            color: dc.ink,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '$dateShort$repeatSuffix',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTypography.caption(
                                            dc.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  if (isToday)
                                    Text(
                                      'Today',
                                      style: TextStyle(
                                        fontFamily: AppTypography.family,
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        color: dc.ink,
                                      ),
                                    )
                                  else
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        Text(
                                          '${result.absDays}',
                                          style: TextStyle(
                                            fontFamily: AppTypography.family,
                                            fontSize: 28,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: -1.0,
                                            color: dc.ink,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          result.effectiveMode ==
                                                  EventMode.until
                                              ? 'days'
                                              : 'days since',
                                          style: TextStyle(
                                            fontFamily: AppTypography.family,
                                            fontSize: 13,
                                            color: dc.textTertiary,
                                          ),
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ),

                          // 2. Quick actions (4 equal tiles, or 2×2 at >= 200% font scale)
                          _buildQuickActions(
                            context,
                            e,
                            result,
                            actions,
                            dc,
                            wrap2x2: textScale >= 1.8,
                          ),
                          const SizedBox(height: 12),

                          // 3. More rows directly on sheet
                          Column(
                            children: [
                                if (result.effectiveMode ==
                                    EventMode.since) ...[
                                  _MoreRow(
                                    icon: LucideIcons.rotateCcw,
                                    label: 'Reset counter',
                                    onTap: () async {
                                      HapticFeedback.lightImpact();
                                      final rootCtx = context;
                                      Navigator.of(context).pop();
                                      final res = await ResetSheet.show(
                                        rootCtx,
                                        title: e.title,
                                      );
                                      if (res == null) return;
                                      final nowMs = DateTime.now()
                                          .millisecondsSinceEpoch;
                                      final prevStart =
                                          LocalDate.parse(e.targetDate);
                                      final prevStreak = prevStart
                                          .daysUntil(res.resetDate)
                                          .clamp(0, 999999);
                                      await ref
                                          .read(databaseProvider)
                                          .upsertResetLog(
                                            ResetLogsCompanion.insert(
                                              id: kUuid.v4(),
                                              eventId: e.id,
                                              resetAt: nowMs,
                                              resetLocalDate:
                                                  res.resetDate.toIsoString(),
                                              previousStreakDays: prevStreak,
                                              note: Value(res.note),
                                            ),
                                          );
                                      await actions.updateEventFields(
                                        e.id,
                                        DayEventsCompanion(
                                          targetDate: Value(
                                            res.resetDate.toIsoString(),
                                          ),
                                          updatedAt: Value(nowMs),
                                        ),
                                      );
                                    },
                                  ),
                                  _insetDivider(dc),
                                ],
                                _MoreRow(
                                  icon: LucideIcons.palette,
                                  label: 'Appearance',
                                  onTap: () async {
                                    HapticFeedback.lightImpact();
                                    final navCtx = Navigator.of(context).context;
                                    final current = ref.read(
                                          allCardAppearancesProvider,
                                        )[e.id] ??
                                        const CardAppearance.none();
                                    Navigator.of(context).pop();
                                    final picked =
                                        await CardAppearanceSheet.show(
                                      navCtx,
                                      initial: current,
                                      previewTitle: e.title,
                                      previewIcon: e.icon,
                                      previewCount: isToday
                                          ? 'Today'
                                          : '${result.absDays}',
                                      previewUnit: isToday
                                          ? ''
                                          : (result.effectiveMode ==
                                                  EventMode.until
                                              ? 'days'
                                              : 'days since'),
                                      previewDate: dateShort,
                                      defaultIsMesh: e.isPinned,
                                    );
                                    if (picked != null) {
                                      await actions.setSetting(
                                        CardAppearance.settingKey(e.id),
                                        picked.toJsonString(),
                                      );
                                    }
                                  },
                                ),
                                _insetDivider(dc),
                                _MoreRow(
                                  icon: LucideIcons.bell,
                                  label: 'Set reminder',
                                  trailing: reminderText,
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    final navCtx = Navigator.of(context).context;
                                    Navigator.of(context).pop();
                                    AddEditEventSheet.show(
                                      navCtx,
                                      existingEvent: e,
                                    );
                                  },
                                ),
                                _insetDivider(dc),
                                _MoreRow(
                                  icon: LucideIcons.layoutGrid,
                                  label: 'Add to widget',
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    final nav = Navigator.of(context);
                                    nav.pop();
                                    nav.push(
                                      MaterialPageRoute(
                                        builder: (_) => WidgetGalleryScreen(
                                          initialEventId: e.id,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                _insetDivider(dc),
                                _MoreRow(
                                  icon: LucideIcons.archive,
                                  label: e.isArchived ? 'Unarchive' : 'Archive',
                                  onTap: () async {
                                    HapticFeedback.lightImpact();
                                    Navigator.of(context).pop();
                                    await actions.updateEventFields(
                                      e.id,
                                      DayEventsCompanion(
                                        isArchived: Value(!e.isArchived),
                                        updatedAt: Value(
                                          DateTime.now().millisecondsSinceEpoch,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                Container(height: 1, color: dc.hairline),
                                _MoreRow(
                                  icon: LucideIcons.trash2,
                                  label: 'Delete event',
                                  tint: danger,
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    setState(() => _confirmingDelete = true);
                                  },
                                ),
                              ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _insetDivider(DayCountTokens dc) => Container(
        height: 1,
        color: dc.hairline,
      );

  Widget _buildQuickActions(
    BuildContext context,
    DayEvent e,
    EventCountResult result,
    DayCountActions actions,
    DayCountTokens dc, {
    required bool wrap2x2,
  }) {
    final tiles = [
      _QuickTile(
        icon: e.isPinned ? LucideIcons.pinOff : LucideIcons.pin,
        label: e.isPinned ? 'Unpin' : 'Pin',
        active: e.isPinned,
        onTap: () async {
          HapticFeedback.lightImpact();
          Navigator.of(context).pop();
          await actions.setPinnedEvent(e.id, !e.isPinned);
        },
      ),
      _QuickTile(
        icon: LucideIcons.pencil,
        label: 'Edit',
        onTap: () {
          HapticFeedback.lightImpact();
          final navCtx = Navigator.of(context).context;
          Navigator.of(context).pop();
          AddEditEventSheet.show(navCtx, existingEvent: e);
        },
      ),
      _QuickTile(
        icon: LucideIcons.share2,
        label: 'Share',
        onTap: () {
          HapticFeedback.lightImpact();
          final navCtx = Navigator.of(context).context;
          Navigator.of(context).pop();
          ShareCardSheet.show(navCtx, event: e, result: result);
        },
      ),
      _QuickTile(
        icon: LucideIcons.copy,
        label: 'Duplicate',
        onTap: () async {
          HapticFeedback.lightImpact();
          final navCtx = Navigator.of(context).context;
          final nowMs = DateTime.now().millisecondsSinceEpoch;
          final copyId = kUuid.v4();
          await actions.upsertEvent(
            DayEventsCompanion.insert(
              id: copyId,
              title: '${e.title} copy',
              mode: e.mode,
              sinceFlavor: Value(e.sinceFlavor),
              targetDate: e.targetDate,
              targetMinutes: Value(e.targetMinutes),
              includesTime: Value(e.includesTime),
              pinnedTimeZoneId: Value(e.pinnedTimeZoneId),
              startDate: Value(e.startDate),
              usualGapDays: Value(e.usualGapDays),
              repeatFrequency: Value(e.repeatFrequency),
              customRepeatInterval: Value(e.customRepeatInterval),
              pastBehavior: Value(e.pastBehavior),
              displayUnit: Value(e.displayUnit),
              icon: e.icon,
              colorKey: e.colorKey,
              notes: Value(e.notes),
              isPinned: const Value(false),
              reminderOffsets: Value(e.reminderOffsets),
              reminderHour: Value(e.reminderHour),
              reminderMinute: Value(e.reminderMinute),
              categoryId: Value(e.categoryId),
              createdAt: nowMs,
              updatedAt: nowMs,
            ),
          );
          final saved = await ref.read(databaseProvider).getEventById(copyId);
          if (context.mounted) Navigator.of(context).pop();
          if (saved != null && navCtx.mounted) {
            AddEditEventSheet.show(navCtx, existingEvent: saved);
          }
        },
      ),
    ];

    if (wrap2x2) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(child: tiles[0]),
              const SizedBox(width: 8),
              Expanded(child: tiles[1]),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: tiles[2]),
              const SizedBox(width: 8),
              Expanded(child: tiles[3]),
            ],
          ),
        ],
      );
    }

    return Row(
      children: [
        for (var i = 0; i < tiles.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: tiles[i]),
        ],
      ],
    );
  }
}

class _QuickTile extends StatefulWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  @override
  State<_QuickTile> createState() => _QuickTileState();
}

class _QuickTileState extends State<_QuickTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final pressedBg =
        dc.isDark ? const Color(0xFF222225) : const Color(0xFFF0F0F2);
    final bg = widget.active
        ? dc.black
        : (_pressed ? pressedBg : dc.cardMuted);
    final fg = widget.active ? dc.onBlack : dc.ink;

    return Semantics(
      button: true,
      label: widget.label,
      selected: widget.active,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1.0,
          duration: const Duration(milliseconds: 120),
          child: Container(
            constraints: const BoxConstraints(minHeight: 72),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, size: 20, color: fg),
                const SizedBox(height: 6),
                Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTypography.family,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MoreRow extends StatefulWidget {
  const _MoreRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.tint,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailing;
  final Color? tint;

  @override
  State<_MoreRow> createState() => _MoreRowState();
}

class _MoreRowState extends State<_MoreRow> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final fg = widget.tint ?? dc.ink;
    final pressedBg =
        dc.isDark ? const Color(0xFF222225) : const Color(0xFFF0F0F2);

    return Semantics(
      button: true,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: 52),
          color: _pressed ? pressedBg : dc.card,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(widget.icon, size: 20, color: fg),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  widget.label,
                  style: TextStyle(
                    fontFamily: AppTypography.family,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: fg,
                  ),
                ),
              ),
              if (widget.trailing != null)
                Text(
                  widget.trailing!,
                  style: TextStyle(
                    fontFamily: AppTypography.family,
                    fontSize: 13,
                    color: dc.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeleteConfirmation extends StatelessWidget {
  const _DeleteConfirmation({
    required this.title,
    required this.danger,
    required this.onCancel,
    required this.onConfirm,
  });

  final String title;
  final Color danger;
  final VoidCallback onCancel;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Delete $title?',
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: dc.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'It moves to Recently deleted for 30 days.',
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 14,
              color: dc.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: PressableScale(
                  pressedScale: 0.97,
                  onTap: onCancel,
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: dc.cardMuted,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        fontFamily: AppTypography.family,
                        fontSize: 15,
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
                  pressedScale: 0.97,
                  onTap: onConfirm,
                  child: Container(
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: danger,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Text(
                      'Delete',
                      style: TextStyle(
                        fontFamily: AppTypography.family,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFFFFFFF),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
