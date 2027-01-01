import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/daycount_theme.dart';
import '../../core/design_system/tear_off_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/app_settings.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';

/// Tear-off event presentation:
/// - Unpinned list item: flat hairline-separated row (no card box), right-aligned Fraunces count.
/// - Pinned hero: flat surfaceAlt "day sheet" (radius 20, zero shadow), heroCount left, unit right.
/// - Grid tile: flat surfaceAlt tile (radius 20), gridCount bottom.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.settings,
    required this.onTap,
    this.onLongPress,
    this.isHero = false,
    this.isCompactGrid = false,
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

    final formatted = DateMathEngine.formatCount(result, event.displayUnit);
    final isToday = result.signedDaysDelta == 0 &&
        event.displayUnit == DisplayUnit.days;
    final isTomorrow = result.signedDaysDelta == 1 &&
        result.effectiveMode == EventMode.until &&
        event.displayUnit == DisplayUnit.days;
    final isYesterday = result.signedDaysDelta == -1 &&
        result.effectiveMode == EventMode.since &&
        event.displayUnit == DisplayUnit.days;

    final displayPrimary = isToday
        ? 'Today'
        : isTomorrow
            ? 'Tomorrow'
            : isYesterday
                ? 'Yesterday'
                : formatted.primary;
    final displayUnitLabel = isToday
        ? (result.effectiveMode == EventMode.until
            ? "IT'S THE DAY"
            : 'DAYS SINCE')
        : (isTomorrow || isYesterday)
            ? (result.effectiveMode == EventMode.until
                ? 'DAYS LEFT'
                : 'DAYS SINCE')
            : formatted.unitLabel;

    final accent = paletteForKey(event.colorKey).resolve(dc.isDark);
    final dateText = DateFormat('d MMM y').format(
      DateTime(
        result.resolvedDate.year,
        result.resolvedDate.month,
        result.resolvedDate.day,
      ),
    );
    final isMaintenance = result.effectiveMode == EventMode.since &&
        event.sinceFlavor == SinceFlavor.maintenance &&
        event.usualGapDays != null;
    final maintenanceDotColor =
        isMaintenance ? maintenanceAccentColor(dc, result.progress) : null;

    final semanticsLabel =
        '${event.title}, $displayPrimary ${displayUnitLabel.toLowerCase()}, $dateText. Double tap for details.';

    if (isHero) {
      return Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: Material(
          color: dc.surfaceAlt,
          borderRadius: AppRadii.heroRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AppIcon(event.icon, size: 20, color: accent),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleMedium(dc.ink),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        LucideIcons.pin,
                        size: 16,
                        color: dc.inkSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          displayPrimary,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.heroCount(dc.ink).copyWith(
                            fontSize: (isTomorrow || isYesterday) ? 36 : 56,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                        child: DirectionUnitLabel(
                          mode: result.effectiveMode,
                          label: displayUnitLabel,
                          isToday:
                              isToday && result.effectiveMode == EventMode.until,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const HairlineDivider(),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      if (maintenanceDotColor != null) ...[
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: maintenanceDotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                      ],
                      Text(dateText, style: AppTypography.bodyMedium(dc.inkSecondary)),
                      if (event.repeatFrequency != RepeatFrequency.none) ...[
                        const SizedBox(width: AppSpacing.sm),
                        Icon(
                          LucideIcons.repeat,
                          size: 14,
                          color: dc.inkSecondary,
                        ),
                      ],
                    ],
                  ),
                  if (result.progress != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadii.mark),
                      child: LinearProgressIndicator(
                        value: result.progress!.clamp(0.0, 1.0),
                        minHeight: 4,
                        backgroundColor: dc.hairline,
                        valueColor: AlwaysStoppedAnimation<Color>(accent),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (isCompactGrid) {
      return Semantics(
        button: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: Material(
          color: dc.surfaceAlt,
          borderRadius: AppRadii.heroRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppIcon(event.icon, size: 22, color: accent),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.titleMedium(dc.ink),
                  ),
                  const Spacer(),
                  Text(
                    displayPrimary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.gridCount(dc.ink).copyWith(
                      fontSize: (isTomorrow || isYesterday) ? 28 : 44,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  DirectionUnitLabel(
                    mode: result.effectiveMode,
                    label: displayUnitLabel,
                    isToday: isToday && result.effectiveMode == EventMode.until,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Default flat list row (no card box, inset hairline below).
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final stackForAccessibility = textScale >= 1.5;

    return Semantics(
      button: true,
      label: semanticsLabel,
      excludeSemantics: true,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        onLongPress: onLongPress,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.screen,
                vertical: AppSpacing.lg,
              ),
              child: stackForAccessibility
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            AppIcon(event.icon, size: 24, color: accent),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                event.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleMedium(dc.ink),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          displayPrimary,
                          style: AppTypography.rowCount(dc.ink),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        DirectionUnitLabel(
                          mode: result.effectiveMode,
                          label: displayUnitLabel,
                          isToday:
                              isToday && result.effectiveMode == EventMode.until,
                        ),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 28,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: AppIcon(event.icon, size: 24, color: accent),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                event.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleMedium(dc.ink),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (maintenanceDotColor != null) ...[
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: maintenanceDotColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm),
                                  ],
                                  Flexible(
                                    child: Text(
                                      dateText,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTypography.bodyMedium(
                                        dc.inkSecondary,
                                      ),
                                    ),
                                  ),
                                  if (event.repeatFrequency !=
                                      RepeatFrequency.none) ...[
                                    const SizedBox(width: AppSpacing.sm),
                                    Icon(
                                      LucideIcons.repeat,
                                      size: 14,
                                      color: dc.inkSecondary,
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              displayPrimary,
                              style: AppTypography.rowCount(
                                dc.ink,
                                sizeOverride: (isTomorrow || isYesterday)
                                    ? 22
                                    : (isToday ? 28 : 36),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            DirectionUnitLabel(
                              mode: result.effectiveMode,
                              label: displayUnitLabel,
                              isToday: isToday &&
                                  result.effectiveMode == EventMode.until,
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
            const HairlineDivider(indent: 60, endIndent: AppSpacing.screen),
          ],
        ),
      ),
    );
  }
}
