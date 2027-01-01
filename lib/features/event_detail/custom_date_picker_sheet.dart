import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/local_date.dart';

class CustomDatePickerSheet extends StatefulWidget {
  const CustomDatePickerSheet({
    super.key,
    required this.initialDate,
    this.title = 'Start date',
    this.maxDate,
  });

  final LocalDate initialDate;
  final String title;
  final LocalDate? maxDate;

  static Future<LocalDate?> show(
    BuildContext context, {
    required LocalDate initialDate,
    String title = 'Start date',
    LocalDate? maxDate,
  }) {
    return showModalBottomSheet<LocalDate>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: context.dc.canvas,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
      builder: (_) => CustomDatePickerSheet(
        initialDate: initialDate,
        title: title,
        maxDate: maxDate,
      ),
    );
  }

  @override
  State<CustomDatePickerSheet> createState() => _CustomDatePickerSheetState();
}

class _CustomDatePickerSheetState extends State<CustomDatePickerSheet> {
  late LocalDate _selected;
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    _selected = widget.initialDate;
    _visibleMonth = DateTime(_selected.year, _selected.month, 1);
  }

  void _shiftMonth(int delta) {
    HapticFeedback.selectionClick();
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final monthTitle = DateFormat('MMMM y').format(_visibleMonth);
    final firstWeekday = _visibleMonth.weekday; // 1=Mon..7=Sun
    final leadingBlanks = firstWeekday - 1;
    final daysInMonth =
        DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final totalCells = leadingBlanks + daysInMonth;
    final maxD = widget.maxDate;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        MediaQuery.paddingOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: dc.track,
              borderRadius: AppRadii.pillRadius,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              Text(widget.title, style: AppTypography.titleBar(dc.ink)),
              const Spacer(),
              Text(
                DateFormat('d MMM y').format(
                  DateTime(_selected.year, _selected.month, _selected.day),
                ),
                style: AppTypography.caption(dc.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          RefCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleIconButton(
                      icon: LucideIcons.chevronLeft,
                      size: 36,
                      iconSize: 18,
                      onTap: () => _shiftMonth(-1),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          monthTitle,
                          style: AppTypography.titleRow(dc.ink),
                        ),
                      ),
                    ),
                    CircleIconButton(
                      icon: LucideIcons.chevronRight,
                      size: 36,
                      iconSize: 18,
                      onTap: () => _shiftMonth(1),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                      Expanded(
                        child: Center(
                          child: Text(
                            d,
                            style: TextStyle(
                              fontFamily: AppTypography.family,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: dc.textTertiary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                GridView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: totalCells,
                  itemBuilder: (_, idx) {
                    if (idx < leadingBlanks) return const SizedBox.shrink();
                    final day = idx - leadingBlanks + 1;
                    final candidate = LocalDate(
                      _visibleMonth.year,
                      _visibleMonth.month,
                      day,
                    );
                    final isSelected = candidate == _selected;
                    final disabled = maxD != null && candidate > maxD;
                    return PressableScale(
                      haptic: !disabled,
                      onTap: disabled
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              setState(() => _selected = candidate);
                            },
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? dc.black : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$day',
                          style: TextStyle(
                            fontFamily: AppTypography.family,
                            fontSize: 14,
                            fontWeight:
                                isSelected ? FontWeight.w600 : FontWeight.w400,
                            color: disabled
                                ? dc.textTertiary.withValues(alpha: 0.4)
                                : (isSelected ? dc.onBlack : dc.ink),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryPillButton(
            label: 'Save',
            onPressed: () => Navigator.of(context).pop(_selected),
          ),
        ],
      ),
    );
  }
}
