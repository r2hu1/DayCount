import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/daycount_theme.dart';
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
    final unitStr = result.effectiveMode == EventMode.until
        ? (result.absDays == 1 ? 'day' : 'days')
        : (result.absDays == 1 ? 'day since' : 'days since');

    final progress = result.progress ??
        (result.effectiveMode == EventMode.until ? 0.0 : 0.0);

    final semanticsLabel = isToday
        ? '${event.title}, Today, $dateFull.'
        : '${event.title}, $countStr $unitStr, $dateFull.';

    // Home Hero Card (ONLY gradient allowed in app: pastel mesh!)
    if (isHero) {
      return Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: HeroMeshContainer(
          onTap: onTap,
          onLongPress: onLongPress,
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
                      color: dc.card,
                      shape: BoxShape.circle,
                    ),
                    child: AppIcon(event.icon, size: 20, color: dc.ink),
                  ),
                  const Spacer(),
                  Text(
                    isToday ? 'Today' : 'by $dateFull',
                    style: AppTypography.caption(dc.heroUnitText),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                event.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleCard(dc.ink),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    isToday ? 'Today' : countStr,
                    style: AppTypography.displayM(
                      dc.ink,
                      sizeOverride: isToday ? 44 : 56,
                    ),
                  ),
                  if (!isToday) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      unitStr,
                      style: AppTypography.unitLarge(dc.heroUnitText),
                    ),
                  ],
                  const Spacer(),
                  Text(
                    result.effectiveMode == EventMode.until
                        ? 'left'
                        : 'elapsed',
                    style: AppTypography.caption(dc.heroUnitText),
                  ),
                ],
              ),
              if (result.progress != null) ...[
                const SizedBox(height: AppSpacing.lg),
                TickProgressBar(progress: progress),
              ],
            ],
          ),
        ),
      );
    }

    // Achieved / Today / Milestone black card (§6.1 "Holiday" card)
    if (isAchieved && isCompactGrid) {
      return Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: RefCard(
          color: dc.black,
          onTap: onTap,
          onLongPress: onLongPress,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: dc.onBlack,
                  shape: BoxShape.circle,
                ),
                child: Icon(LucideIcons.check, size: 18, color: dc.black),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                event.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleRow(dc.onBlack),
              ),
              const Spacer(),
              Text(
                isToday ? 'Today' : '${result.absDays} days since',
                style: AppTypography.titleRow(dc.onBlack)
                    .copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }

    // 2-column grid white card (with thin RingProgress top-left)
    if (isCompactGrid) {
      return Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: RefCard(
          onTap: onTap,
          onLongPress: onLongPress,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RingProgress(progress: progress),
              const SizedBox(height: AppSpacing.md),
              Text(
                event.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.titleRow(dc.ink),
              ),
              const Spacer(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    countStr,
                    style: AppTypography.numberL(dc.ink),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      result.effectiveMode == EventMode.until
                          ? 'd'
                          : 'since',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.unitSmall(dc.textTertiary),
                    ),
                  ),
                  Text(
                    dateShort,
                    style: AppTypography.caption(dc.textSecondary),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    // White row card (optional list layout)
    final pastel = paletteForKey(event.colorKey).resolve(dc.isDark);
    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: RefCard(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: pastel, shape: BoxShape.circle),
              child: AppIcon(event.icon, size: 20, color: dc.ink),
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
                    style: AppTypography.caption(dc.textSecondary),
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
                  style: AppTypography.numberM(dc.ink),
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
