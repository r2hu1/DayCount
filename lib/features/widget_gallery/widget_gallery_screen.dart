import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import '../../core/widgets_bridge/widget_sync_service.dart';
import '../event_editor/card_appearance_sheet.dart';

class WidgetGalleryScreen extends ConsumerStatefulWidget {
  const WidgetGalleryScreen({super.key, this.initialEventId});

  final String? initialEventId;

  @override
  ConsumerState<WidgetGalleryScreen> createState() =>
      _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends ConsumerState<WidgetGalleryScreen> {
  bool _pinSupported = false;
  bool _pinning = false;
  String? _selectedEventId;
  WidgetStyle _selectedStyle = WidgetStyle.minimal;

  @override
  void initState() {
    super.initState();
    _selectedEventId = widget.initialEventId;
    WidgetSyncService.isPinWidgetSupported().then((ok) {
      if (mounted) setState(() => _pinSupported = ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final events = (ref.watch(allEventsProvider).value ?? const <DayEvent>[])
        .where((e) => !e.isArchived)
        .toList();
    final settings = ref.watch(appSettingsProvider);

    DayEvent? selectedEvent;
    if (events.isNotEmpty) {
      selectedEvent = events.firstWhere(
        (e) => e.id == _selectedEventId,
        orElse: () => events.firstWhere(
          (e) => e.isPinned,
          orElse: () => events.first,
        ),
      );
    }

    var title = 'Japan trip';
    var primary = '14';
    var unit = 'days';
    var dateLabel = '21 Jan 2027';
    var colorKey = 'mint';
    var iconKey = 'plane';
    var mode = EventMode.until;
    var isToday = false;

    if (selectedEvent != null) {
      final res = DateMathEngine.evaluate(
        now: DateTime.now(),
        mode: selectedEvent.mode,
        sinceFlavor: selectedEvent.sinceFlavor,
        targetDate: LocalDate.parse(selectedEvent.targetDate),
        repeatFrequency: selectedEvent.repeatFrequency,
        customRepeatInterval: selectedEvent.customRepeatInterval,
        pastBehavior: selectedEvent.pastBehavior,
        feb29Rule: settings.feb29Rule,
      );
      title = selectedEvent.title;
      isToday = res.signedDaysDelta == 0;
      primary = isToday ? 'Today' : '${res.absDays}';
      unit = res.effectiveMode == EventMode.until ? 'days' : 'days since';
      dateLabel = selectedEvent.targetDate;
      colorKey = selectedEvent.colorKey;
      iconKey = selectedEvent.icon;
      mode = res.effectiveMode;
    }

    final isList = _selectedStyle == WidgetStyle.list;
    final appearances = ref.watch(allCardAppearancesProvider);
    final selectedAppearance = selectedEvent != null
        ? (appearances[selectedEvent.id] ?? const CardAppearance.none())
        : const CardAppearance.none();

    return Scaffold(
      body: Column(
        children: [
          RefTopBar(
            leading: CircleIconButton(
              icon: LucideIcons.chevronLeft,
              onTap: () => Navigator.of(context).pop(),
            ),
            title: 'Widgets',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.screen,
                AppSpacing.md,
                AppSpacing.screen,
                AppSpacing.xxxl,
              ),
              children: [
                Text(
                  'Pick a count and a style. Each widget updates automatically at midnight.',
                  style: AppTypography.body(dc.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Live preview stage
                Container(
                  height: 212,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: dc.cardMuted,
                    borderRadius: AppRadii.cardRadius,
                  ),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: _WidgetPreview(
                    style: _selectedStyle,
                    appearance: selectedAppearance,
                    title: title,
                    primary: primary,
                    unit: unit,
                    dateLabel: dateLabel,
                    colorKey: colorKey,
                    iconKey: iconKey,
                    mode: mode,
                    isToday: isToday,
                    events: events,
                    settings: settings,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Style selector
                Text(
                  'STYLE',
                  style: AppTypography.caption(dc.textSecondary),
                ),
                const SizedBox(height: AppSpacing.sm),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final style in WidgetStyle.values) ...[
                        _SelectPill(
                          label: style.label,
                          selected: _selectedStyle == style,
                          onTap: () => setState(() => _selectedStyle = style),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                    ],
                  ),
                ),

                if (!isList && events.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'COUNT',
                    style: AppTypography.caption(dc.textSecondary),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final ev in events) ...[
                          _SelectPill(
                            label: ev.title,
                            selected: selectedEvent?.id == ev.id,
                            onTap: () =>
                                setState(() => _selectedEventId = ev.id),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  RefCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.md,
                    ),
                    onTap: () async {
                      final ev = selectedEvent;
                      if (ev == null) return;
                      final picked = await CardAppearanceSheet.show(
                        context,
                        initial: selectedAppearance,
                        previewTitle: title,
                        previewIcon: iconKey,
                        previewCount: primary,
                        previewUnit: isToday ? '' : unit,
                        previewDate: dateLabel,
                      );
                      if (picked != null) {
                        await ref.read(dayCountActionsProvider).setSetting(
                              CardAppearance.settingKey(ev.id),
                              picked.toJsonString(),
                            );
                      }
                    },
                    child: Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: selectedAppearance.isNone
                                ? dc.cardMuted
                                : null,
                            gradient: selectedAppearance.toGradient(),
                            shape: BoxShape.circle,
                            border: Border.all(color: dc.hairline),
                          ),
                          child: selectedAppearance.isNone
                              ? Icon(
                                  LucideIcons.palette,
                                  size: 16,
                                  color: dc.ink,
                                )
                              : null,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Appearance',
                                style: AppTypography.titleRow(dc.ink),
                              ),
                              Text(
                                selectedAppearance.isNone
                                    ? 'Predefined & custom gradients'
                                    : selectedAppearance.isCustom
                                        ? 'Custom gradient'
                                        : selectedAppearance.presetKey,
                                style: AppTypography.caption(dc.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 18,
                          color: dc.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.xl),
                if (_pinSupported) ...[
                  PrimaryPillButton(
                    label: _pinning
                        ? 'Opening launcher…'
                        : isList
                            ? 'Add list widget'
                            : 'Add widget for $title',
                    onPressed: _pinning
                        ? null
                        : () async {
                            setState(() => _pinning = true);
                            await WidgetSyncService.syncSnapshot(
                              events: ref.read(allEventsProvider).value ??
                                  const [],
                              settings: settings,
                              appearances: appearances,
                            );
                            final ok = await WidgetSyncService.requestPinWidget(
                              eventId: isList ? null : selectedEvent?.id,
                              style: _selectedStyle,
                            );
                            if (!mounted) return;
                            setState(() => _pinning = false);
                            if (!ok && context.mounted) {
                              showRefSnackbar(
                                context,
                                'Could not pin automatically. Add it from your home screen widgets.',
                              );
                            }
                          },
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
                RefCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Or add from your home screen',
                        style: AppTypography.titleRow(dc.ink),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '1. Long-press an empty space on your home screen.',
                        style: AppTypography.body(dc.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '2. Tap Widgets and find DayCount (Minimal, Pastel, Bold, or List).',
                        style: AppTypography.body(dc.textSecondary),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '3. Drag it onto your screen and resize it anytime.',
                        style: AppTypography.body(dc.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectPill extends StatelessWidget {
  const _SelectPill({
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
    return PressableScale(
      haptic: true,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? dc.black : dc.card,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Geist',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: selected ? dc.onBlack : dc.ink,
          ),
        ),
      ),
    );
  }
}

class _WidgetPreview extends StatelessWidget {
  const _WidgetPreview({
    required this.style,
    required this.appearance,
    required this.title,
    required this.primary,
    required this.unit,
    required this.dateLabel,
    required this.colorKey,
    required this.iconKey,
    required this.mode,
    required this.isToday,
    required this.events,
    required this.settings,
  });

  final WidgetStyle style;
  final CardAppearance appearance;
  final String title;
  final String primary;
  final String unit;
  final String dateLabel;
  final String colorKey;
  final String iconKey;
  final EventMode mode;
  final bool isToday;
  final List<DayEvent> events;
  final dynamic settings;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;

    if (style == WidgetStyle.list) {
      final rows = events.take(3).toList();
      return Container(
        width: 260,
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: dc.card,
          borderRadius: AppRadii.widgetRadius,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('DayCount', style: AppTypography.caption(dc.textSecondary)),
            const SizedBox(height: AppSpacing.sm),
            if (rows.isEmpty) ...[
              const _PreviewRow(title: 'Japan trip', count: '14'),
              const RefHairline(),
              const _PreviewRow(title: 'Bike service', count: '42'),
              const RefHairline(),
              const _PreviewRow(title: 'Final exam', count: '30'),
            ] else
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const RefHairline(),
                _PreviewRow(
                  title: rows[i].title,
                  count: '${DateMathEngine.evaluate(
                    now: DateTime.now(),
                    mode: rows[i].mode,
                    sinceFlavor: rows[i].sinceFlavor,
                    targetDate: LocalDate.parse(rows[i].targetDate),
                    repeatFrequency: rows[i].repeatFrequency,
                    customRepeatInterval: rows[i].customRepeatInterval,
                    pastBehavior: rows[i].pastBehavior,
                    feb29Rule: settings.feb29Rule,
                  ).absDays}',
                ),
              ],
          ],
        ),
      );
    }

    final customGrad = !appearance.isNone ? appearance : null;
    final isPastel = style == WidgetStyle.pastel && customGrad == null;
    final isBold =
        customGrad == null && (style == WidgetStyle.bold || (!isPastel && isToday));
    final bg = isBold ? dc.black : dc.card;
    final fg = customGrad != null
        ? customGrad.primaryInk
        : (isPastel ? DayCountTokens.heroInk : (isBold ? dc.onBlack : dc.ink));
    final sub = customGrad != null
        ? customGrad.secondaryInk
        : (isPastel
            ? DayCountTokens.heroSecondary
            : (isBold ? dc.onBlack.withValues(alpha: 0.65) : dc.textSecondary));
    final unitColor = customGrad != null
        ? customGrad.secondaryInk
        : (isPastel
            ? DayCountTokens.heroSecondary
            : (isBold ? dc.onBlack.withValues(alpha: 0.55) : dc.textTertiary));

    if (style == WidgetStyle.compact) {
      final compactContent = Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: customGrad != null
                  ? customGrad.iconCircleBg
                  : (isPastel
                      ? Colors.white.withValues(alpha: 0.75)
                      : dc.cardMuted),
              shape: BoxShape.circle,
            ),
            child: AppIcon(
              iconKey,
              size: 16,
              color: customGrad != null
                  ? customGrad.iconCircleFg
                  : (isPastel ? DayCountTokens.heroInk : dc.ink),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleRow(fg),
                ),
                Text(
                  isToday ? 'Today' : dateLabel,
                  maxLines: 1,
                  style: AppTypography.caption(sub),
                ),
              ],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                isToday ? '0' : primary,
                style: AppTypography.gridCount(fg),
              ),
              const SizedBox(width: 2),
              Text(
                mode == EventMode.until ? 'd' : 's',
                style: AppTypography.unitSmall(unitColor),
              ),
            ],
          ),
        ],
      );
      return Container(
        width: 280,
        height: 76,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
          color: customGrad == null ? bg : null,
          gradient: customGrad?.toGradient(),
          borderRadius: BorderRadius.circular(22),
        ),
        child: compactContent,
      );
    }

    final squareContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: customGrad != null
                ? customGrad.iconCircleBg
                : (isPastel
                    ? Colors.white.withValues(alpha: 0.85)
                    : (isBold
                        ? dc.onBlack.withValues(alpha: 0.14)
                        : dc.cardMuted)),
            shape: BoxShape.circle,
          ),
          child: AppIcon(
            iconKey,
            size: 15,
            color: customGrad?.iconCircleFg ?? fg,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.titleRow(fg),
        ),
        const Spacer(),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              primary,
              style: AppTypography.gridCount(fg),
            ),
            if (!isToday) ...[
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  unit,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.unitSmall(unitColor),
                ),
              ),
            ],
          ],
        ),
      ],
    );

    if (isPastel) {
      return SizedBox(
        width: 172,
        height: 172,
        child: HeroMeshContainer(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: squareContent,
        ),
      );
    }

    return Container(
      width: 172,
      height: 172,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: customGrad == null ? bg : null,
        gradient: customGrad?.toGradient(),
        borderRadius: AppRadii.widgetRadius,
      ),
      child: squareContent,
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.title, required this.count});
  final String title;
  final String count;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.body(dc.ink),
            ),
          ),
          Text(count, style: AppTypography.titleRow(dc.ink)),
        ],
      ),
    );
  }
}
