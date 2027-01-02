import 'dart:math' as math;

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
  final text = '${event.categoryId ?? ''} ${event.title}'.toLowerCase();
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
  if (absDays <= 0) return 0.0;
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
    this.nowOverride,
    this.appearance,
  });

  final DayEvent event;
  final AppSettings settings;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isHero;
  final bool isCompactGrid;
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
    final isUntilReached = !isSince && result.signedDaysDelta <= 0;

    final resolvedDt = DateTime(
      result.resolvedDate.year,
      result.resolvedDate.month,
      result.resolvedDate.day,
    );
    final dateShort = DateFormat('d MMM').format(resolvedDt);
    final dateFull = DateFormat('d MMM y').format(resolvedDt);

    final countStr = NumberFormat.decimalPattern().format(result.absDays);
    final unitWord = isPassedUntil
        ? (result.absDays == 1 ? 'day ago' : 'days ago')
        : (result.absDays == 1 ? 'day' : 'days');
    final unitHeroStr = isSince
        ? (result.absDays == 1 ? 'day since' : 'days since')
        : unitWord;

    final iconKey = _fallbackIconForEvent(event);

    final captionShort = isSince
        ? 'since $dateShort'
        : isPassedUntil
            ? dateShort
            : 'until $dateShort';
    final captionFull = isSince
        ? 'since $dateFull'
        : isPassedUntil
            ? dateFull
            : 'until $dateFull';

    final semanticsLabel = isToday
        ? '${event.title}, Today, $captionFull.'
        : '${event.title}, $countStr $unitWord, $captionFull.';

    // Progress (0.0 hides tick bar cleanly)
    double progressValue = 0.0;
    if (isSince) {
      progressValue = _sinceMilestoneProgress(result.absDays);
    } else if (!isPassedUntil && !isToday) {
      if (start != null) {
        final total = start.daysUntil(result.resolvedDate);
        final elapsed = start.daysUntil(today).clamp(0, total);
        if (total > 0) progressValue = (elapsed / total).clamp(0.0, 1.0);
      } else if (result.progress != null) {
        progressValue = result.progress!.clamp(0.0, 1.0);
      }
    }

    final customApp =
        (appearance != null && !appearance!.isNone) ? appearance : null;

    // HERO CARD (top, full width, keeps pastel mesh)
    if (isHero) {
      final heroInk = customApp?.primaryInk ?? DayCountTokens.heroInk;
      final heroSub = customApp?.secondaryInk ?? DayCountTokens.heroSecondary;
      final heroCircleBg =
          customApp?.iconCircleBg ?? Colors.white.withValues(alpha: 0.85);
      final heroCircleFg = customApp?.iconCircleFg ?? DayCountTokens.heroInk;

      final heroProgressText = isSince
          ? 'Next: ${_nextMilestoneDays(result.absDays)} days'
          : isPassedUntil
              ? 'Ended'
              : '$countStr $unitWord to go';

      final heroBody = SizedBox(
        height: 180,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: heroCircleBg,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: isUntilReached
                      ? Icon(LucideIcons.check, size: 18, color: heroCircleFg)
                      : AppIcon(iconKey, size: 18, color: heroCircleFg),
                ),
                const Spacer(),
                Text(
                  captionFull,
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
                    heroInk,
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
            if (!isToday) ...[
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: _CalmTickBar(
                      progress: progressValue,
                      tickWidth: 4,
                      tickHeight: 16,
                      gap: 3,
                      radius: 2,
                      baseColor: heroInk,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    heroProgressText,
                    maxLines: 1,
                    style: AppTypography.caption(heroSub),
                  ),
                ],
              ),
            ],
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

    // COMPACT CARD (calm, simplified, honors custom Appearance gradient if set)
    if (isCompactGrid) {
      final hasGrad = customApp != null;
      final gridInk = hasGrad ? customApp.primaryInk : dc.ink;
      final gridSub = hasGrad ? customApp.secondaryInk : dc.textSecondary;
      final gridUnit = hasGrad ? customApp.secondaryInk : dc.textTertiary;
      final ringTrack = hasGrad
          ? customApp.primaryInk.withValues(alpha: 0.22)
          : (dc.isDark ? const Color(0xFF2C2C30) : const Color(0xFFEAEAEF));
      final ringStroke = hasGrad
          ? customApp.primaryInk
          : (dc.isDark ? const Color(0xFFF5F4F7) : const Color(0xFF141316));
      final numeralColor =
          isPassedUntil ? (hasGrad ? gridSub : dc.textTertiary) : gridInk;

      final compactContent = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Circular progress ring with centered event icon + optional pin
          Row(
            children: [
              _ProgressRingIcon(
                iconKey: iconKey,
                overrideIcon: isUntilReached ? LucideIcons.check : null,
                progress: isUntilReached
                    ? 1.0
                    : (isToday ? 0.0 : progressValue),
                size: 40,
                iconSize: 18,
                strokeWidth: 3,
                trackColor: ringTrack,
                strokeColor: ringStroke,
                iconColor: ringStroke,
              ),
              const Spacer(),
              if (event.isPinned)
                Icon(
                  LucideIcons.pin,
                  size: 13,
                  color: gridUnit,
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
              color: gridInk,
            ),
          ),
          const SizedBox(height: 2),
          // Caption directly under title
          Text(
            captionShort,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: gridSub,
            ),
          ),
          const Spacer(),
          // Hero row bottom-left: numeral 36sp + unit 14sp on shared baseline
          FittedBox(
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
                    fontSize: 36,
                    fontWeight: FontWeight.w600,
                    height: 1.0,
                    letterSpacing: -1.1,
                    color: numeralColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (!isToday) ...[
                  const SizedBox(width: 4),
                  Text(
                    unitWord,
                    style: TextStyle(
                      fontFamily: AppTypography.family,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: gridUnit,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );

      if (hasGrad) {
        return Semantics(
          button: true,
          label: semanticsLabel,
          excludeSemantics: true,
          child: PressableScale(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: customApp.toGradient(),
                borderRadius: BorderRadius.circular(24),
              ),
              child: compactContent,
            ),
          ),
        );
      }

      return Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: RefCard(
          padding: const EdgeInsets.all(16),
          radius: BorderRadius.circular(24),
          onTap: onTap,
          onLongPress: onLongPress,
          child: compactContent,
        ),
      );
    }

    // List row card (honors custom Appearance gradient if set)
    final hasListGrad = customApp != null;
    final listInk = hasListGrad ? customApp.primaryInk : dc.ink;
    final listSub = hasListGrad ? customApp.secondaryInk : dc.textSecondary;
    final listUnit = hasListGrad ? customApp.secondaryInk : dc.textTertiary;
    final listRingTrack = hasListGrad
        ? customApp.primaryInk.withValues(alpha: 0.22)
        : (dc.isDark ? const Color(0xFF2C2C30) : const Color(0xFFEAEAEF));
    final listRingStroke = hasListGrad
        ? customApp.primaryInk
        : (dc.isDark ? const Color(0xFFF5F4F7) : const Color(0xFF141316));
    final listContent = Row(
      children: [
        _ProgressRingIcon(
          iconKey: iconKey,
          overrideIcon: isUntilReached ? LucideIcons.check : null,
          progress: isUntilReached ? 1.0 : (isToday ? 0.0 : progressValue),
          size: 40,
          iconSize: 18,
          strokeWidth: 3,
          trackColor: listRingTrack,
          strokeColor: listRingStroke,
          iconColor: listRingStroke,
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
                style: AppTypography.titleRow(listInk),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                captionFull,
                style: AppTypography.dateSmall(listSub),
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
                isPassedUntil ? listUnit : listInk,
                sizeOverride: 28,
              ),
            ),
            if (!isToday) ...[
              const SizedBox(width: AppSpacing.xs),
              Text(
                unitWord,
                style: AppTypography.unitSmall(listUnit),
              ),
            ],
          ],
        ),
      ],
    );

    if (hasListGrad) {
      return Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: PressableScale(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            decoration: BoxDecoration(
              gradient: customApp.toGradient(),
              borderRadius: AppRadii.cardRadius,
            ),
            child: listContent,
          ),
        ),
      );
    }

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
        child: listContent,
      ),
    );
  }
}

class _CalmTickBar extends StatelessWidget {
  const _CalmTickBar({
    required this.progress,
    required this.tickWidth,
    required this.tickHeight,
    required this.gap,
    required this.radius,
    required this.baseColor,
  });

  final double progress;
  final double tickWidth;
  final double tickHeight;
  final double gap;
  final double radius;
  final Color baseColor;

  @override
  Widget build(BuildContext context) {
    final filledColor = baseColor.withValues(alpha: 0.80);
    final emptyColor = baseColor.withValues(alpha: 0.10);

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite ? constraints.maxWidth : 120.0;
        final stride = tickWidth + gap;
        final count = ((w + gap) / stride).floor().clamp(1, 80);
        var filled = (progress.clamp(0.0, 1.0) * count).round();
        if (progress > 0 && filled == 0) filled = 1;

        return SizedBox(
          height: tickHeight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < count; i++)
                Container(
                  width: tickWidth,
                  height: tickHeight,
                  margin: EdgeInsetsDirectional.only(
                    end: i == count - 1 ? 0 : gap,
                  ),
                  decoration: BoxDecoration(
                    color: i < filled ? filledColor : emptyColor,
                    borderRadius: BorderRadius.circular(radius),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Circular progress ring wrapping the centered event icon.
class _ProgressRingIcon extends StatelessWidget {
  const _ProgressRingIcon({
    required this.iconKey,
    this.overrideIcon,
    required this.progress,
    required this.size,
    required this.iconSize,
    required this.strokeWidth,
    required this.trackColor,
    required this.strokeColor,
    required this.iconColor,
  });

  final String iconKey;
  final IconData? overrideIcon;
  final double progress;
  final double size;
  final double iconSize;
  final double strokeWidth;
  final Color trackColor;
  final Color strokeColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ProgressRingPainter(
          progress: progress,
          strokeWidth: strokeWidth,
          trackColor: trackColor,
          strokeColor: strokeColor,
        ),
        child: Center(
          child: overrideIcon != null
              ? Icon(overrideIcon, size: iconSize, color: iconColor)
              : AppIcon(iconKey, size: iconSize, color: iconColor),
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.strokeColor,
  });

  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color strokeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    final clamped = progress.clamp(0.0, 1.0);
    if (clamped > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * clamped,
        false,
        Paint()
          ..color = strokeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.strokeColor != strokeColor;
}
