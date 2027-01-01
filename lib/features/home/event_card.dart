import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/card_appearance.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/app_settings.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';

const _kMilestoneLadder = [1, 3, 7, 14, 30, 60, 90, 180, 365];

String _fallbackIconForEvent(DayEvent event) {
  final raw = event.icon.trim();
  if (raw.isNotEmpty) return raw;
  final cat = (event.categoryId ?? '').toLowerCase();
  final title = event.title.toLowerCase();
  final text = '$cat $title';
  if (text.contains('exam') || text.contains('study')) return 'graduation_cap';
  if (text.contains('trip') || text.contains('flight') || text.contains('travel')) {
    return 'plane';
  }
  if (text.contains('birth')) return 'cake';
  if (text.contains('anniv') || text.contains('love') || text.contains('wedding')) {
    return 'heart';
  }
  if (text.contains('work') || text.contains('job')) return 'briefcase';
  if (text.contains('habit') || text.contains('quit')) return 'sprout';
  if (text.contains('health') || text.contains('gym')) return 'heart_pulse';
  return 'calendar';
}

double _sinceMilestoneProgress(int absDays) {
  var prev = 0;
  for (final m in _kMilestoneLadder) {
    if (absDays < m) {
      final span = (m - prev).clamp(1, 999999);
      return ((absDays - prev) / span).clamp(0.0, 1.0);
    }
    prev = m;
  }
  final nextYear = ((absDays ~/ 365) + 1) * 365;
  final prevYear = (absDays ~/ 365) * 365;
  final span = (nextYear - prevYear).clamp(1, 999999);
  return ((absDays - prevYear) / span).clamp(0.0, 1.0);
}

int _nextMilestoneDays(int absDays) {
  for (final m in _kMilestoneLadder) {
    if (absDays < m) return m;
  }
  return ((absDays ~/ 365) + 1) * 365;
}

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.settings,
    required this.onTap,
    this.onLongPress,
    this.isHero = false,
    this.isCompactGrid = true,
    this.isSelected = false,
    this.nowOverride,
    this.appearance,
  });

  final DayEvent event;
  final AppSettings settings;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isHero;
  final bool isCompactGrid;
  final bool isSelected;
  final DateTime? nowOverride;
  final CardAppearance? appearance;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final now = nowOverride ?? DateTime.now();
    final today = LocalDate.fromDateTime(now);
    final target = LocalDate.parse(event.targetDate);
    final start =
        event.startDate != null ? LocalDate.parse(event.startDate!) : null;
    final result = DateMathEngine.evaluate(
      now: now,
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
    final isPassedUntil = !isSince && result.signedDaysDelta < 0;
    final isMilestone =
        isSince && _kMilestoneLadder.contains(result.absDays);
    final shouldPulse = isToday || isMilestone;

    final resolvedDt = DateTime(
      result.resolvedDate.year,
      result.resolvedDate.month,
      result.resolvedDate.day,
    );
    final dateShort = DateFormat('d MMM').format(resolvedDt);
    final dateFull = DateFormat('d MMM y').format(resolvedDt);

    final countStr = NumberFormat.decimalPattern().format(result.absDays);
    final unitWord = result.absDays == 1 ? 'day' : 'days';
    final unitHeroStr = isSince
        ? (result.absDays == 1 ? 'day since' : 'days since')
        : unitWord;

    final iconKey = _fallbackIconForEvent(event);
    final rawBg = DayCountTokens.iconBgForKey(event.colorKey);
    final chipBg = rawBg.toARGB32() == 0xFFFFFFFF
        ? (isSince ? DayCountTokens.heroMint : DayCountTokens.heroLavender)
        : rawBg;
    final chipFg = DayCountTokens.iconFgForBg(chipBg);

    final tagLabel = isSince ? 'Since' : 'Until';
    final tagTint =
        isSince ? DayCountTokens.heroMint : DayCountTokens.heroLavender;

    final captionText = isPassedUntil
        ? 'ago · $dateShort'
        : isSince
            ? 'since $dateShort'
            : (isToday ? dateShort : 'until $dateShort');

    final semanticsLabel = isToday
        ? '${event.title}, Today, $captionText.'
        : '${event.title}, $countStr $unitWord, $captionText.';

    // Compute progress for both Hero and Compact cards
    double progressValue;
    if (isToday) {
      progressValue = 1.0;
    } else if (isPassedUntil) {
      progressValue = 0.0;
    } else if (isSince) {
      progressValue = _sinceMilestoneProgress(result.absDays);
    } else if (start != null) {
      final total = start.daysUntil(result.resolvedDate);
      final elapsed = start.daysUntil(today).clamp(0, total);
      progressValue =
          total > 0 ? (elapsed / total).clamp(0.0, 1.0) : (result.progress ?? 0.0);
    } else {
      final createdLocal = LocalDate.fromDateTime(
        DateTime.fromMillisecondsSinceEpoch(event.createdAt),
      );
      final total = createdLocal.daysUntil(result.resolvedDate);
      final elapsed = createdLocal.daysUntil(today).clamp(0, total);
      progressValue =
          total > 0 ? (elapsed / total).clamp(0.0, 1.0) : (result.progress ?? 0.0);
    }

    final customApp =
        (appearance != null && !appearance!.isNone) ? appearance : null;

    // Hero card
    if (isHero) {
      String? progressLabel;
      if (!isSince && start != null) {
        final total = start.daysUntil(result.resolvedDate);
        final elapsed = start.daysUntil(today).clamp(0, total);
        if (total > 0) progressLabel = '$elapsed of $total days';
      } else if (isSince &&
          event.usualGapDays != null &&
          event.usualGapDays! > 0) {
        progressLabel = '${result.absDays} of ${event.usualGapDays} days';
      } else if (isSince && !isToday) {
        final next = _nextMilestoneDays(result.absDays);
        progressLabel = 'Next: $next days';
      }

      final datePrefix = isSince ? 'since' : 'by';
      final heroInk = customApp?.primaryInk ?? DayCountTokens.heroInk;
      final heroSub = customApp?.secondaryInk ?? DayCountTokens.heroSecondary;
      final heroCircleBg = customApp?.iconCircleBg ?? chipBg;
      final heroCircleFg = customApp?.iconCircleFg ?? chipFg;

      final heroBody = SizedBox(
        height: 180,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _PulseIconChip(
                  pulse: shouldPulse,
                  size: 40,
                  radius: 12,
                  bg: heroCircleBg,
                  fg: heroCircleFg,
                  iconKey: iconKey,
                  iconSize: 20,
                ),
                const Spacer(),
                Text(
                  isToday ? dateFull : '$datePrefix $dateFull',
                  style: AppTypography.caption(heroSub),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              event.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.titleHero(heroInk),
            ),
            const Spacer(),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  isToday ? 'Today' : countStr,
                  style: AppTypography.heroCount(
                    isPassedUntil ? heroSub : heroInk,
                    sizeOverride: isToday ? 46 : 64,
                  ),
                ),
                if (!isToday) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    unitHeroStr,
                    style: AppTypography.unitHero(heroSub),
                  ),
                ],
              ],
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ProgressTicks(
                    progress: progressValue,
                    allEmptyMuted: isPassedUntil,
                    height: 14,
                    filledColor: heroInk,
                    emptyColor: heroInk.withValues(alpha: 0.18),
                  ),
                ),
                if (progressLabel != null) ...[
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    progressLabel,
                    maxLines: 1,
                    style: AppTypography.caption(heroSub),
                  ),
                ],
              ],
            ),
          ],
        ),
      );

      if (customApp != null) {
        return Semantics(
          button: true,
          label: semanticsLabel,
          excludeSemantics: true,
          child: PressableScale(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.screen),
              decoration: BoxDecoration(
                gradient: customApp.toGradient(),
                borderRadius: AppRadii.heroRadius,
              ),
              child: heroBody,
            ),
          ),
        );
      }

      return Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: HeroMeshContainer(
          padding: const EdgeInsets.all(AppSpacing.screen),
          onTap: onTap,
          onLongPress: onLongPress,
          child: heroBody,
        ),
      );
    }

    // Unified Compact Grid Card (ONE structure for every state, always dc.card white / #18181A dark)
    if (isCompactGrid) {
      final numeralColor = isPassedUntil ? dc.textTertiary : dc.ink;

      final cardWidget = Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: PressableScale(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: dc.card,
              borderRadius: BorderRadius.circular(24),
              border: isSelected
                  ? Border.all(color: dc.ink, width: 2.0)
                  : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: 40dp rounded-square icon chip + optional pin + Until/Since pill
                Row(
                  children: [
                    _PulseIconChip(
                      pulse: shouldPulse,
                      size: 40,
                      radius: 12,
                      bg: chipBg,
                      fg: chipFg,
                      iconKey: iconKey,
                      iconSize: 20,
                    ),
                    const Spacer(),
                    if (event.isPinned) ...[
                      Icon(
                        LucideIcons.pin,
                        size: 12,
                        color: dc.textTertiary,
                      ),
                      const SizedBox(width: 4),
                    ],
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: tagTint,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        tagLabel,
                        style: const TextStyle(
                          fontFamily: AppTypography.family,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF141316),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Title (15sp Medium, max 2 lines)
                Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTypography.family,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    height: 1.2,
                    color: dc.ink,
                  ),
                ),
                const Spacer(),
                // Hero row: numeral + unit on baseline, right-aligned caption
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.bottomLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              isToday ? 'Today' : countStr,
                              style: TextStyle(
                                fontFamily: AppTypography.family,
                                fontSize: isToday ? 30 : 38,
                                fontWeight: FontWeight.w600,
                                height: 1.0,
                                letterSpacing: -1.2,
                                color: numeralColor,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                            if (!isToday) ...[
                              const SizedBox(width: 3),
                              Text(
                                unitWord,
                                style: TextStyle(
                                  fontFamily: AppTypography.family,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: dc.textTertiary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      captionText,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: AppTypography.family,
                        fontSize: 11,
                        fontWeight: FontWeight.w400,
                        color: dc.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Segmented tick progress bar at the bottom
                ProgressTicks(
                  progress: progressValue,
                  allEmptyMuted: isPassedUntil,
                  height: 14,
                ),
              ],
            ),
          ),
        ),
      );

      if (!isSelected) return cardWidget;

      return Stack(
        clipBehavior: Clip.none,
        children: [
          cardWidget,
          Positioned(
            top: -6,
            right: -6,
            child: Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: dc.black,
                shape: BoxShape.circle,
                border: Border.all(color: dc.canvas, width: 2),
              ),
              child: Icon(
                LucideIcons.check,
                size: 12,
                color: dc.onBlack,
              ),
            ),
          ),
        ],
      );
    }

    // List row card
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: RefCard(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        radius: AppRadii.cardRadius,
        onTap: onTap,
        onLongPress: onLongPress,
        child: Row(
          children: [
            _PulseIconChip(
              pulse: shouldPulse,
              size: 40,
              radius: 12,
              bg: chipBg,
              fg: chipFg,
              iconKey: iconKey,
              iconSize: 20,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleRow(dc.ink),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    captionText,
                    style: AppTypography.dateSmall(dc.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  isToday ? 'Today' : countStr,
                  style: AppTypography.gridCount(
                    isPassedUntil ? dc.textTertiary : dc.ink,
                    sizeOverride: 28,
                  ),
                ),
                if (!isToday) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    unitWord,
                    style: AppTypography.unitSmall(dc.textTertiary),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PulseIconChip extends StatefulWidget {
  const _PulseIconChip({
    required this.pulse,
    required this.size,
    required this.radius,
    required this.bg,
    required this.fg,
    required this.iconKey,
    required this.iconSize,
  });

  final bool pulse;
  final double size;
  final double radius;
  final Color bg;
  final Color fg;
  final String iconKey;
  final double iconSize;

  @override
  State<_PulseIconChip> createState() => _PulseIconChipState();
}

class _PulseIconChipState extends State<_PulseIconChip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _scale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.12)
            .chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.12, end: 1.0)
            .chain(CurveTween(curve: Curves.easeInOut)),
        weight: 55,
      ),
    ]).animate(_controller);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.pulse &&
        _controller.isDismissed &&
        !MediaQuery.disableAnimationsOf(context)) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final chip = Container(
      width: widget.size,
      height: widget.size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: widget.bg,
        borderRadius: BorderRadius.circular(widget.radius),
      ),
      child: AppIcon(
        widget.iconKey,
        size: widget.iconSize,
        color: widget.fg,
      ),
    );
    if (!widget.pulse) return chip;
    return ScaleTransition(scale: _scale, child: chip);
  }
}
