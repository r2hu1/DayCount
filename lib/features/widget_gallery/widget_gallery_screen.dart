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
import '../../core/models/app_settings.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';
import '../../core/widgets_bridge/widget_sync_service.dart';

class WidgetGalleryScreen extends ConsumerStatefulWidget {
  const WidgetGalleryScreen({super.key, this.initialEventId});

  final String? initialEventId;

  static Future<void> show(
    BuildContext context, {
    String? initialEventId,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: context.dc.canvas,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.92,
        child: WidgetGalleryScreen(initialEventId: initialEventId),
      ),
    );
  }

  @override
  ConsumerState<WidgetGalleryScreen> createState() =>
      _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends ConsumerState<WidgetGalleryScreen> {
  bool _pinSupported = false;
  bool _pinning = false;
  String? _selectedEventId;
  WidgetSize _selectedSize = WidgetSize.small;
  WidgetStyle _selectedStyle = WidgetStyle.minimal;
  WidgetAccent _selectedAccent = WidgetAccent.auto;
  bool? _previewDarkOverride;

  @override
  void initState() {
    super.initState();
    _selectedEventId = widget.initialEventId;
    WidgetSyncService.isPinWidgetSupported().then((ok) {
      if (mounted) setState(() => _pinSupported = ok);
    });
  }

  _DisplayCount _formatDisplay(DayEvent ev, AppSettings settings) {
    final now = DateTime.now();
    final target = LocalDate.parse(ev.targetDate);
    final start = ev.startDate != null ? LocalDate.parse(ev.startDate!) : null;
    final res = DateMathEngine.evaluate(
      now: now,
      mode: ev.mode,
      sinceFlavor: ev.sinceFlavor,
      targetDate: target,
      startDate: start,
      usualGapDays: ev.usualGapDays,
      repeatFrequency: ev.repeatFrequency,
      customRepeatInterval: ev.customRepeatInterval,
      pastBehavior: ev.pastBehavior,
      feb29Rule: settings.feb29Rule,
    );
    final isUntil = ev.mode == EventMode.until;
    final isPassedUntil = isUntil && res.signedDaysDelta < 0;
    final isToday = res.signedDaysDelta == 0;
    final tag = isUntil ? 'Until' : 'Since';
    final d = res.resolvedDate;
    final dt = DateTime(d.year, d.month, d.day);
    final dateText = isUntil
        ? 'until ${DateFormat('EEE, d MMM').format(dt)}'
        : 'since ${DateFormat('d MMM y').format(dt)}';

    if (isToday) {
      return _DisplayCount(
        numeral: 'Today',
        unit: '',
        caption: isUntil ? 'happening today' : 'started today',
        subtitle: 'Today',
        tag: tag,
        isUntil: isUntil,
        progress: res.progress,
        absDays: 0,
        icon: ev.icon,
        title: ev.title,
        colorKey: ev.colorKey,
      );
    }

    if (isPassedUntil) {
      final ago = NumberFormat.decimalPattern().format(res.absDays);
      final agoUnit = res.absDays == 1 ? 'day ago' : 'days ago';
      return _DisplayCount(
        numeral: 'Done',
        unit: '',
        caption: '$ago $agoUnit',
        subtitle: 'Done · $ago $agoUnit',
        tag: 'Until',
        isUntil: true,
        progress: 1.0,
        absDays: res.absDays,
        icon: ev.icon,
        title: ev.title,
        colorKey: ev.colorKey,
      );
    }

    if (res.absDays > 9999) {
      final years = res.absDays ~/ 365;
      final months = (res.absDays % 365) ~/ 30;
      return _DisplayCount(
        numeral: '${years}y ${months}m',
        unit: '',
        caption: dateText,
        subtitle: '${years}y ${months}m ${isUntil ? 'until' : 'since'}',
        tag: tag,
        isUntil: isUntil,
        progress: res.progress,
        absDays: res.absDays,
        icon: ev.icon,
        title: ev.title,
        colorKey: ev.colorKey,
      );
    }

    final numStr = NumberFormat.decimalPattern().format(res.absDays);
    final unitStr = res.absDays == 1 ? 'day' : 'days';
    return _DisplayCount(
      numeral: numStr,
      unit: unitStr,
      caption: dateText,
      subtitle: '$numStr $unitStr ${isUntil ? 'until' : 'since'}',
      tag: tag,
      isUntil: isUntil,
      progress: res.progress,
      absDays: res.absDays,
      icon: ev.icon,
      title: ev.title,
      colorKey: ev.colorKey,
    );
  }

  Color _accentColorFor(
    WidgetAccent accent,
    bool isUntil,
    String colorKey,
  ) {
    return switch (accent) {
      WidgetAccent.mint => DayCountTokens.heroMint,
      WidgetAccent.lavender => DayCountTokens.heroLavender,
      WidgetAccent.yellow => DayCountTokens.heroYellow,
      WidgetAccent.peach => const Color(0xFFFFD8C8),
      WidgetAccent.rose => const Color(0xFFF6D5D0),
      WidgetAccent.lilac => const Color(0xFFE3D7F7),
      WidgetAccent.sage => const Color(0xFFD9ECD2),
      WidgetAccent.sky => const Color(0xFFCFE6F0),
      WidgetAccent.mono => const Color(0xFFEEEDF1),
      WidgetAccent.auto => switch (colorKey.toLowerCase()) {
          'mint' || 'emerald' || 'teal' => DayCountTokens.heroMint,
          'lavender' || 'indigo' || 'ocean' || 'sky' =>
            DayCountTokens.heroLavender,
          'yellow' || 'amber' => DayCountTokens.heroYellow,
          'blush' || 'rose' || 'coral' || 'terracotta' =>
            const Color(0xFFF6D5D0),
          'lilac' || 'violet' => const Color(0xFFE3D7F7),
          'sage' => const Color(0xFFD9ECD2),
          _ => isUntil ? DayCountTokens.heroLavender : DayCountTokens.heroMint,
        },
    };
  }

  Future<void> _openEventPicker(
    List<DayEvent> events,
    AppSettings settings,
    String? selectedId,
  ) async {
    final dc = context.dc;
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: dc.canvas,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
      builder: (ctx) => FractionallySizedBox(
        heightFactor: 0.65,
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
                child: Text('Choose a count', style: AppTypography.titleBar(dc.ink)),
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.screen,
                  AppSpacing.sm,
                  AppSpacing.screen,
                  AppSpacing.xl,
                ),
                itemCount: events.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (_, idx) {
                  final ev = events[idx];
                  final disp = _formatDisplay(ev, settings);
                  final accent = _accentColorFor(
                    WidgetAccent.auto,
                    disp.isUntil,
                    ev.colorKey,
                  );
                  final selected = ev.id == selectedId;
                  return RefCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    onTap: () => Navigator.of(ctx).pop(ev.id),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: AppIcon(
                            ev.icon,
                            size: 18,
                            color: const Color(0xFF141316),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ev.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleRow(dc.ink),
                              ),
                              Text(
                                disp.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.caption(dc.textSecondary),
                              ),
                            ],
                          ),
                        ),
                        if (selected)
                          Icon(LucideIcons.check, size: 18, color: dc.ink),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) {
      setState(() => _selectedEventId = picked);
    }
  }

  Future<void> _showManualStepsSheet() async {
    final dc = context.dc;
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: dc.card,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.screen,
          AppSpacing.sm,
          AppSpacing.screen,
          MediaQuery.paddingOf(ctx).bottom + AppSpacing.xl,
        ),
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
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('How to add a widget', style: AppTypography.titleBar(dc.ink)),
            const SizedBox(height: AppSpacing.md),
            _StepRow(
              step: '1',
              text: 'Long-press an empty space on your home screen.',
            ),
            const SizedBox(height: AppSpacing.sm),
            _StepRow(
              step: '2',
              text:
                  'Tap Widgets and find DayCount (Minimal, Pastel, Bold, or List).',
            ),
            const SizedBox(height: AppSpacing.sm),
            _StepRow(
              step: '3',
              text:
                  'Drag it onto your screen. Long-press the widget and tap Reconfigure to change it anytime.',
            ),
            const SizedBox(height: AppSpacing.xl),
            PrimaryPillButton(
              label: 'Got it',
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final events = (ref.watch(allEventsProvider).value ?? const <DayEvent>[])
        .where((e) => !e.isArchived)
        .toList();
    final settings = ref.watch(appSettingsProvider);
    final previewDark = _previewDarkOverride ?? dc.isDark;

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

    final display = selectedEvent != null
        ? _formatDisplay(selectedEvent, settings)
        : const _DisplayCount(
            numeral: '30',
            unit: 'days',
            caption: 'since 2 Dec 2026',
            subtitle: '30 days since',
            tag: 'Since',
            isUntil: false,
            progress: null,
            absDays: 30,
            icon: 'briefcase',
            title: 'Started New Job',
            colorKey: 'mint',
          );

    final listRows = events.isNotEmpty
        ? events.map((e) => _formatDisplay(e, settings)).toList()
        : [
            display,
            const _DisplayCount(
              numeral: '14',
              unit: 'days',
              caption: 'until Sat, 31 Jan',
              subtitle: '14 days until',
              tag: 'Until',
              isUntil: true,
              progress: 0.65,
              absDays: 14,
              icon: 'plane',
              title: 'Japan trip',
              colorKey: 'lavender',
            ),
            const _DisplayCount(
              numeral: '1,204',
              unit: 'days',
              caption: 'since 15 Sep 2023',
              subtitle: '1,204 days since',
              tag: 'Since',
              isUntil: false,
              progress: null,
              absDays: 1204,
              icon: 'heart',
              title: 'Anniversary',
              colorKey: 'mint',
            ),
          ];

    final isList = _selectedSize == WidgetSize.list;
    final effectiveStyle = isList ? WidgetStyle.list : _selectedStyle;
    final showAccent = !isList;
    final accentColor = _accentColorFor(
      _selectedAccent,
      display.isUntil,
      display.colorKey,
    );

    final bottomPad = MediaQuery.paddingOf(context).bottom;

    return Material(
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
              AppSpacing.screen - 6,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Text('Widgets', style: AppTypography.titleBar(dc.ink)),
                const Spacer(),
                CircleIconButton(
                  icon: LucideIcons.x,
                  size: 36,
                  iconSize: 18,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 120),
              children: [
                // 2. Live 300dp preview stage with wallpaper + Light/Dark toggle
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
                  child: ClipRRect(
                    borderRadius: AppRadii.heroRadius,
                    child: Container(
                      height: 300,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: previewDark
                              ? const [
                                  Color(0xFF283044),
                                  Color(0xFF232530),
                                  Color(0xFF223632),
                                ]
                              : const [
                                  Color(0xFFE7F4EF),
                                  Color(0xFFEDF0FA),
                                  Color(0xFFF6F4E5),
                                ],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            top: 14,
                            right: 14,
                            child: PressableScale(
                              haptic: true,
                              onTap: () => setState(() {
                                _previewDarkOverride = !previewDark;
                              }),
                              child: Container(
                                height: 30,
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  color: previewDark
                                      ? const Color(0xFF18181A)
                                      : const Color(0xCCFFFFFF),
                                  borderRadius: BorderRadius.circular(15),
                                  border: previewDark
                                      ? Border.all(
                                          color: const Color(0x2EFFFFFF),
                                        )
                                      : null,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      previewDark
                                          ? LucideIcons.moon
                                          : LucideIcons.sun,
                                      size: 13,
                                      color: previewDark
                                          ? const Color(0xFFF5F5F7)
                                          : const Color(0xFF141316),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      previewDark ? 'Dark' : 'Light',
                                      style: TextStyle(
                                        fontFamily: AppTypography.family,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: previewDark
                                            ? const Color(0xFFF5F5F7)
                                            : const Color(0xFF141316),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Center(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              switchInCurve: Curves.easeOut,
                              switchOutCurve: Curves.easeIn,
                              child: _WidgetReplica(
                                key: ValueKey(
                                  '${_selectedSize.name}|${effectiveStyle.name}|${_selectedAccent.name}|$previewDark|${selectedEvent?.id}',
                                ),
                                size: _selectedSize,
                                style: effectiveStyle,
                                accentColor: accentColor,
                                display: display,
                                listRows: listRows,
                                isDark: previewDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 3. Count selector row card
                if (!isList) ...[
                  const SizedBox(height: 24),
                  _SectionLabel('Count'),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                    ),
                    child: RefCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      onTap: events.isEmpty
                          ? null
                          : () => _openEventPicker(
                                events,
                                settings,
                                selectedEvent?.id,
                              ),
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: accentColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: AppIcon(
                              display.icon,
                              size: 18,
                              color: const Color(0xFF141316),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  display.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.titleRow(dc.ink),
                                ),
                                Text(
                                  display.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.caption(dc.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          if (events.isNotEmpty)
                            Icon(
                              LucideIcons.chevronRight,
                              size: 18,
                              color: dc.textSecondary,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],

                // 4. Size segmented control
                const SizedBox(height: 24),
                _SectionLabel('Size'),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: dc.card,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Row(
                      children: [
                        for (final s in WidgetSize.values)
                          Expanded(
                            child: PressableScale(
                              haptic: true,
                              onTap: () {
                                HapticFeedback.selectionClick();
                                setState(() => _selectedSize = s);
                              },
                              child: AnimatedContainer(
                                duration: AppMotion.fast,
                                curve: AppMotion.easeOut,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _selectedSize == s
                                      ? dc.black
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Text(
                                  s.label,
                                  style: TextStyle(
                                    fontFamily: AppTypography.family,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: _selectedSize == s
                                        ? dc.onBlack
                                        : dc.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // 5. Style thumbnail carousel (disabled for List)
                const SizedBox(height: 24),
                _SectionLabel('Style'),
                const SizedBox(height: 8),
                Opacity(
                  opacity: isList ? 0.4 : 1.0,
                  child: IgnorePointer(
                    ignoring: isList,
                    child: ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.white,
                          Colors.white,
                          Colors.transparent,
                        ],
                        stops: [0.0, 0.9, 1.0],
                      ).createShader(bounds),
                      blendMode: BlendMode.dstIn,
                      child: SizedBox(
                        height: 118,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.only(
                            left: AppSpacing.screen,
                            right: 36,
                          ),
                          children: [
                            for (final st in const [
                              WidgetStyle.minimal,
                              WidgetStyle.pastel,
                              WidgetStyle.bold,
                            ]) ...[
                              _StyleThumbnail(
                                style: st,
                                selected: _selectedStyle == st && !isList,
                                accentColor: accentColor,
                                numeral: display.numeral,
                                isDark: dc.isDark,
                                onTap: () {
                                  HapticFeedback.selectionClick();
                                  setState(() => _selectedStyle = st);
                                },
                              ),
                              const SizedBox(width: 12),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // 6. Accent swatches (Pastel and Bold only)
                if (showAccent) ...[
                  const SizedBox(height: 24),
                  _SectionLabel('Accent'),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.screen,
                    ),
                    child: GridView.builder(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 5,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 8,
                        mainAxisExtent: 58,
                      ),
                      itemCount: WidgetAccent.values.length,
                      itemBuilder: (_, idx) {
                        final acc = WidgetAccent.values[idx];
                        return _AccentSwatch(
                          accent: acc,
                          color: _accentColorFor(
                            acc,
                            display.isUntil,
                            display.colorKey,
                          ),
                          selected: _selectedAccent == acc,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedAccent = acc);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),

          // 7. Sticky bottom bar with "Can't add it?" link + 56dp pill button
          Container(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.screen,
              10,
              AppSpacing.screen,
              bottomPad + 12,
            ),
            decoration: BoxDecoration(
              color: dc.canvas,
              border: Border(top: BorderSide(color: dc.hairline)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_pinSupported)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: PressableScale(
                      onTap: _showManualStepsSheet,
                      child: Text(
                        "Can't add it?",
                        style: AppTypography.caption(dc.textSecondary).copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                PressableScale(
                  haptic: true,
                  onTap: _pinning
                      ? null
                      : () async {
                          if (!_pinSupported) {
                            await _showManualStepsSheet();
                            return;
                          }
                          setState(() => _pinning = true);
                          await WidgetSyncService.syncSnapshot(
                            events: ref.read(allEventsProvider).value ?? const [],
                            settings: settings,
                          );
                          final ok = await WidgetSyncService.requestPinWidget(
                            eventId: isList ? null : selectedEvent?.id,
                            style: effectiveStyle,
                            size: _selectedSize,
                            accent: _selectedAccent,
                          );
                          if (!mounted) return;
                          setState(() => _pinning = false);
                          if (!ok && context.mounted) {
                            await _showManualStepsSheet();
                          }
                        },
                  child: Container(
                    height: 56,
                    width: double.infinity,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: dc.black,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Text(
                      _pinning
                          ? 'Opening launcher…'
                          : _pinSupported
                              ? 'Add to home screen'
                              : 'How to add it',
                      style: AppTypography.button(dc.onBlack),
                    ),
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

class _DisplayCount {
  const _DisplayCount({
    required this.numeral,
    required this.unit,
    required this.caption,
    required this.subtitle,
    required this.tag,
    required this.isUntil,
    required this.progress,
    required this.absDays,
    required this.icon,
    required this.title,
    required this.colorKey,
  });

  final String numeral;
  final String unit;
  final String caption;
  final String subtitle;
  final String tag;
  final bool isUntil;
  final double? progress;
  final int absDays;
  final String icon;
  final String title;
  final String colorKey;
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screen),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: AppTypography.family,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: context.dc.textSecondary,
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.text});
  final String step;
  final String text;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: dc.cardMuted,
            shape: BoxShape.circle,
          ),
          child: Text(
            step,
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: dc.ink,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: AppTypography.body(dc.ink))),
      ],
    );
  }
}

class _StyleThumbnail extends StatelessWidget {
  const _StyleThumbnail({
    required this.style,
    required this.selected,
    required this.accentColor,
    required this.numeral,
    required this.isDark,
    required this.onTap,
  });

  final WidgetStyle style;
  final bool selected;
  final Color accentColor;
  final String numeral;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final cardBg = isDark ? const Color(0xFF18181A) : const Color(0xFFFFFFFF);
    final isBold = style == WidgetStyle.bold;
    final isPastel = style == WidgetStyle.pastel;
    final ink = isBold
        ? const Color(0xFF141316)
        : (isDark ? const Color(0xFFF5F5F7) : const Color(0xFF141316));

    return PressableScale(
      haptic: true,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 88,
            height: 88,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isBold ? accentColor : cardBg,
              gradient: isPastel
                  ? RadialGradient(
                      center: const Alignment(0.85, -0.85),
                      radius: 1.25,
                      colors: [
                        accentColor.withValues(alpha: isDark ? 0.25 : 0.45),
                        cardBg,
                      ],
                    )
                  : null,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? dc.ink : dc.hairline,
                width: selected ? 2.0 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: isBold
                        ? Colors.white.withValues(alpha: 0.75)
                        : accentColor,
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
                const Spacer(),
                Text(
                  numeral,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTypography.family,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            style.label,
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? dc.ink : dc.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.accent,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final WidgetAccent accent;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return PressableScale(
      haptic: true,
      pressedScale: 0.9,
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? dc.ink : dc.hairline,
                width: selected ? 2.2 : 1.0,
              ),
            ),
            child: selected
                ? const Icon(
                    LucideIcons.check,
                    size: 14,
                    color: Color(0xFF141316),
                  )
                : null,
          ),
          const SizedBox(height: 4),
          Text(
            accent.label,
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 11,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: selected ? dc.ink : dc.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _WidgetReplica extends StatelessWidget {
  const _WidgetReplica({
    super.key,
    required this.size,
    required this.style,
    required this.accentColor,
    required this.display,
    required this.listRows,
    required this.isDark,
  });

  final WidgetSize size;
  final WidgetStyle style;
  final Color accentColor;
  final _DisplayCount display;
  final List<_DisplayCount> listRows;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF18181A) : const Color(0xFFFFFFFF);
    final divColor = isDark ? const Color(0xFF2A2A2D) : const Color(0xFFEEEDF1);
    final baseInk = isDark ? const Color(0xFFF5F5F7) : const Color(0xFF141316);
    final baseSec = isDark ? const Color(0xFF8E8E93) : const Color(0xFF7A7A7C);
    final baseFaded =
        isDark ? const Color(0xFF5A5A5F) : const Color(0xFFAEB0B4);

    if (size == WidgetSize.list) {
      final rows = listRows.take(3).toList();
      return Container(
        width: 280,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(24),
          border: isDark
              ? Border.all(color: const Color(0x1FFFFFFF))
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DayCount',
              style: TextStyle(
                fontFamily: AppTypography.family,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: baseSec,
              ),
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) Container(height: 1, color: divColor),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: rows[i].isUntil
                            ? DayCountTokens.heroLavender
                            : DayCountTokens.heroMint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: AppIcon(
                        rows[i].icon,
                        size: 15,
                        color: const Color(0xFF141316),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rows[i].title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTypography.family,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: baseInk,
                            ),
                          ),
                          Text(
                            rows[i].caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTypography.family,
                              fontSize: 11,
                              color: baseSec,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          rows[i].numeral,
                          style: TextStyle(
                            fontFamily: AppTypography.family,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: baseInk,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        if (rows[i].unit.isNotEmpty) ...[
                          const SizedBox(width: 2),
                          Text(
                            rows[i].unit[0],
                            style: TextStyle(
                              fontFamily: AppTypography.family,
                              fontSize: 10,
                              color: baseFaded,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    }

    final isBold = style == WidgetStyle.bold;
    final isPastel = style == WidgetStyle.pastel;
    final ink = isBold ? const Color(0xFF141316) : baseInk;
    final sec = isBold ? const Color(0xFF4A4F52) : baseSec;
    final faded = isBold ? const Color(0xFF4A4F52) : baseFaded;
    final chipBg = isBold ? Colors.white.withValues(alpha: 0.78) : accentColor;

    final decoration = BoxDecoration(
      color: isBold ? accentColor : cardBg,
      gradient: isPastel
          ? RadialGradient(
              center: const Alignment(0.85, -0.85),
              radius: 1.25,
              colors: [
                accentColor.withValues(alpha: isDark ? 0.15 : 0.35),
                cardBg,
              ],
            )
          : null,
      borderRadius: BorderRadius.circular(24),
      border: (isDark && !isBold)
          ? Border.all(color: const Color(0x1FFFFFFF))
          : null,
    );

    if (size == WidgetSize.wide) {
      return Container(
        width: 296,
        padding: const EdgeInsets.all(16),
        decoration: decoration,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: chipBg,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: AppIcon(
                          display.icon,
                          size: 18,
                          color: const Color(0xFF141316),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        display.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTypography.family,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        display.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: AppTypography.family,
                          fontSize: 12,
                          color: sec,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      display.numeral,
                      style: TextStyle(
                        fontFamily: AppTypography.family,
                        fontSize: display.numeral.length > 5 ? 30 : 40,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -1.5,
                        color: ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    if (display.unit.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      Text(
                        display.unit,
                        style: TextStyle(
                          fontFamily: AppTypography.family,
                          fontSize: 14,
                          color: faded,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            if (display.isUntil && display.progress != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: SizedBox(
                  height: 4,
                  width: double.infinity,
                  child: Stack(
                    children: [
                      Container(
                        color: isBold ? const Color(0x26141316) : divColor,
                      ),
                      FractionallySizedBox(
                        widthFactor: display.progress!.clamp(0.0, 1.0),
                        child: Container(
                          color: isBold
                              ? const Color(0xFF141316)
                              : accentColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    // Small (2×2) replica
    return Container(
      width: 168,
      constraints: const BoxConstraints(minHeight: 168),
      padding: const EdgeInsets.all(16),
      decoration: decoration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: chipBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: AppIcon(
              display.icon,
              size: 18,
              color: const Color(0xFF141316),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            display.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 14,
              fontWeight: FontWeight.w500,
              height: 1.2,
              color: ink,
            ),
          ),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.bottomLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  display.numeral,
                  style: TextStyle(
                    fontFamily: AppTypography.family,
                    fontSize: 34,
                    fontWeight: FontWeight.w600,
                    height: 1.0,
                    letterSpacing: -1.0,
                    color: ink,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (display.unit.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  Text(
                    display.unit,
                    style: TextStyle(
                      fontFamily: AppTypography.family,
                      fontSize: 12,
                      color: faded,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            display.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 11,
              color: sec,
            ),
          ),
          if (display.isUntil && display.progress != null) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: SizedBox(
                height: 4,
                width: double.infinity,
                child: Stack(
                  children: [
                    Container(
                      color: isBold ? const Color(0x26141316) : divColor,
                    ),
                    FractionallySizedBox(
                      widthFactor: display.progress!.clamp(0.0, 1.0),
                      child: Container(
                        color: isBold
                            ? const Color(0xFF141316)
                            : accentColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
