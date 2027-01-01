import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/app_settings.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';

const _kMilestones = {100, 365, 500, 1000};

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
  });

  final DayEvent event;
  final AppSettings settings;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isHero;
  final bool isCompactGrid;
  final DateTime? nowOverride;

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

    final isToday = result.signedDaysDelta == 0;
    final isMilestone = result.effectiveMode == EventMode.since &&
        _kMilestones.contains(result.absDays);
    final isAchieved = isToday || isMilestone;

    final dateShort = DateFormat('d MMM').format(
      DateTime(
        result.resolvedDate.year,
        result.resolvedDate.month,
        result.resolvedDate.day,
      ),
    );
    final dateFull = DateFormat('d MMM y').format(
      DateTime(
        result.resolvedDate.year,
        result.resolvedDate.month,
        result.resolvedDate.day,
      ),
    );

    final countStr = '${result.absDays}';
    final unitHeroStr = result.effectiveMode == EventMode.until
        ? (result.absDays == 1 ? 'day' : 'days')
        : (result.absDays == 1 ? 'day since' : 'days since');
    final unitGridStr =
        result.effectiveMode == EventMode.until ? 'days' : 'since';

    final iconBg = DayCountTokens.iconBgForKey(event.colorKey);
    final iconFg = DayCountTokens.iconFgForBg(iconBg);

    final semanticsLabel = isToday
        ? '${event.title}, Today, $dateFull.'
        : '${event.title}, $countStr $unitHeroStr, $dateFull.';

    // 5. Hero card (ALWAYS light pastel blobs on white, dark text, ~220dp tall)
    if (isHero) {
      String? progressLabel;
      if (result.effectiveMode == EventMode.until && start != null) {
        final total = start.daysUntil(result.resolvedDate);
        final elapsed = start.daysUntil(today).clamp(0, total);
        if (total > 0) progressLabel = '$elapsed of $total days';
      } else if (result.effectiveMode == EventMode.since &&
          event.usualGapDays != null &&
          event.usualGapDays! > 0) {
        progressLabel = '${result.absDays} of ${event.usualGapDays} days';
      }

      return Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: HeroMeshContainer(
          padding: const EdgeInsets.all(AppSpacing.screen),
          onTap: onTap,
          onLongPress: onLongPress,
          child: SizedBox(
            height: 180, // + 40dp padding = ~220dp total height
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
                        color: iconBg,
                        shape: BoxShape.circle,
                      ),
                      child: AppIcon(event.icon, size: 18, color: iconFg),
                    ),
                    const Spacer(),
                    Text(
                      isToday ? 'Today' : 'by $dateFull',
                      style: AppTypography.caption(DayCountTokens.heroSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  event.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.titleHero(DayCountTokens.heroInk),
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      isToday ? 'Today' : countStr,
                      style: AppTypography.heroCount(
                        DayCountTokens.heroInk,
                        sizeOverride: isToday ? 46 : 64,
                      ),
                    ),
                    if (!isToday) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        unitHeroStr,
                        style: AppTypography.unitHero(
                          DayCountTokens.heroSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    TickProgressBar(
                      progress: result.progress ?? 0.0,
                      tickCount: 24,
                      height: 14,
                    ),
                    const Spacer(),
                    if (progressLabel != null)
                      Flexible(
                        child: Text(
                          progressLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption(
                            DayCountTokens.heroSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }

    // 6. Achieved / Today / Milestone black card (white in dark mode)
    if (isAchieved && isCompactGrid) {
      return Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: RefCard(
          color: dc.black,
          padding: const EdgeInsets.all(AppSpacing.lg),
          radius: AppRadii.cardRadius,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: dc.onBlack,
                  shape: BoxShape.circle,
                ),
                child: Icon(LucideIcons.check, size: 15, color: dc.black),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                event.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleGrid(dc.onBlack),
              ),
              const Spacer(),
              Text(
                isToday ? 'Today' : 'Milestone reached',
                style: AppTypography.titleGrid(dc.onBlack)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }

    // 6. 2-column grid white card (20dp radius, 16dp pad, 1:1)
    if (isCompactGrid) {
      return Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: RefCard(
          padding: const EdgeInsets.all(AppSpacing.lg),
          radius: AppRadii.cardRadius,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (result.progress != null)
                RingProgress(
                  progress: result.progress!,
                  size: 28,
                  strokeWidth: 2.5,
                  trackColor: dc.hairline,
                  progressColor: dc.ink,
                )
              else
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                    border: event.colorKey == 'white'
                        ? Border.all(color: dc.hairline)
                        : null,
                  ),
                  child: AppIcon(event.icon, size: 16, color: iconFg),
                ),
              const SizedBox(height: AppSpacing.md),
              Text(
                event.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleGrid(dc.ink),
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(countStr, style: AppTypography.gridCount(dc.ink)),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      unitGridStr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.unitSmall(dc.textTertiary),
                    ),
                  ),
                  Text(
                    dateShort,
                    style: AppTypography.dateSmall(dc.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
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
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
                border: event.colorKey == 'white'
                    ? Border.all(color: dc.hairline)
                    : null,
              ),
              child: AppIcon(event.icon, size: 18, color: iconFg),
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
                    dateFull,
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
                  style: AppTypography.gridCount(dc.ink, sizeOverride: 28),
                ),
                if (!isToday) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    result.effectiveMode == EventMode.until ? 'd' : 's',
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
