import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';

class CustomTimePickerSheet extends StatefulWidget {
  const CustomTimePickerSheet({
    super.key,
    required this.initialTime,
    this.title = 'Daily reminder',
  });

  final TimeOfDay initialTime;
  final String title;

  static Future<TimeOfDay?> show(
    BuildContext context, {
    required TimeOfDay initialTime,
    String title = 'Daily reminder',
  }) {
    return showModalBottomSheet<TimeOfDay>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: context.dc.canvas,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
      builder: (_) => CustomTimePickerSheet(
        initialTime: initialTime,
        title: title,
      ),
    );
  }

  @override
  State<CustomTimePickerSheet> createState() => _CustomTimePickerSheetState();
}

class _CustomTimePickerSheetState extends State<CustomTimePickerSheet> {
  late int _hour12; // 1..12
  late int _minute; // 0..59
  late bool _isPm;
  late final FixedExtentScrollController _hourCtrl;
  late final FixedExtentScrollController _minCtrl;

  @override
  void initState() {
    super.initState();
    final h24 = widget.initialTime.hour;
    _isPm = h24 >= 12;
    _hour12 = h24 % 12 == 0 ? 12 : h24 % 12;
    _minute = widget.initialTime.minute;
    _hourCtrl = FixedExtentScrollController(initialItem: _hour12 - 1);
    _minCtrl = FixedExtentScrollController(initialItem: _minute);
  }

  @override
  void dispose() {
    _hourCtrl.dispose();
    _minCtrl.dispose();
    super.dispose();
  }

  TimeOfDay _buildResult() {
    var h24 = _hour12 % 12;
    if (_isPm) h24 += 12;
    return TimeOfDay(hour: h24, minute: _minute);
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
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
              // AM / PM segmented pill
              Container(
                height: 36,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: dc.card,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final entry in const [(false, 'AM'), (true, 'PM')])
                      PressableScale(
                        haptic: true,
                        onTap: () {
                          HapticFeedback.selectionClick();
                          setState(() => _isPm = entry.$1);
                        },
                        child: AnimatedContainer(
                          duration: AppMotion.fast,
                          curve: AppMotion.easeOut,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _isPm == entry.$1
                                ? dc.black
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Text(
                            entry.$2,
                            style: TextStyle(
                              fontFamily: AppTypography.family,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _isPm == entry.$1
                                  ? dc.onBlack
                                  : dc.textSecondary,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),

          // Hour / Minute wheels in a clean card
          RefCard(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: SizedBox(
              height: 176,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 44,
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: dc.cardMuted,
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 84,
                        child: ListWheelScrollView.useDelegate(
                          controller: _hourCtrl,
                          itemExtent: 44,
                          perspective: 0.002,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (idx) {
                            HapticFeedback.selectionClick();
                            setState(() => _hour12 = idx + 1);
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: 12,
                            builder: (_, idx) {
                              final h = idx + 1;
                              final active = h == _hour12;
                              return Center(
                                child: Text(
                                  '$h',
                                  style: TextStyle(
                                    fontFamily: AppTypography.family,
                                    fontSize: active ? 26 : 19,
                                    fontWeight: active
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: active ? dc.ink : dc.textTertiary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Text(
                        ':',
                        style: TextStyle(
                          fontFamily: AppTypography.family,
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          color: dc.ink,
                        ),
                      ),
                      SizedBox(
                        width: 84,
                        child: ListWheelScrollView.useDelegate(
                          controller: _minCtrl,
                          itemExtent: 44,
                          perspective: 0.002,
                          physics: const FixedExtentScrollPhysics(),
                          onSelectedItemChanged: (idx) {
                            HapticFeedback.selectionClick();
                            setState(() => _minute = idx);
                          },
                          childDelegate: ListWheelChildBuilderDelegate(
                            childCount: 60,
                            builder: (_, idx) {
                              final active = idx == _minute;
                              return Center(
                                child: Text(
                                  idx.toString().padLeft(2, '0'),
                                  style: TextStyle(
                                    fontFamily: AppTypography.family,
                                    fontSize: active ? 26 : 19,
                                    fontWeight: active
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: active ? dc.ink : dc.textTertiary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryPillButton(
            label: 'Save',
            onPressed: () => Navigator.of(context).pop(_buildResult()),
          ),
        ],
      ),
    );
  }
}
