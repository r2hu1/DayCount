import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/app_icons.dart';
import '../../core/design_system/card_appearance.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';

class CardAppearanceSheet extends StatefulWidget {
  const CardAppearanceSheet({
    super.key,
    required this.initial,
    required this.previewTitle,
    required this.previewIcon,
    required this.previewCount,
    required this.previewUnit,
    required this.previewDate,
  });

  final CardAppearance initial;
  final String previewTitle;
  final String previewIcon;
  final String previewCount;
  final String previewUnit;
  final String previewDate;

  static Future<CardAppearance?> show(
    BuildContext context, {
    required CardAppearance initial,
    required String previewTitle,
    required String previewIcon,
    required String previewCount,
    required String previewUnit,
    required String previewDate,
  }) {
    return showModalBottomSheet<CardAppearance>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: context.dc.canvas,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.88,
        child: CardAppearanceSheet(
          initial: initial,
          previewTitle: previewTitle,
          previewIcon: previewIcon,
          previewCount: previewCount,
          previewUnit: previewUnit,
          previewDate: previewDate,
        ),
      ),
    );
  }

  @override
  State<CardAppearanceSheet> createState() => _CardAppearanceSheetState();
}

class _CardAppearanceSheetState extends State<CardAppearanceSheet> {
  late CardAppearance _current;
  int _activeStop = 0;

  @override
  void initState() {
    super.initState();
    _current = widget.initial;
  }

  void _selectPreset(CardGradientPreset p) {
    HapticFeedback.selectionClick();
    setState(() {
      _current = CardAppearance.preset(p);
    });
  }

  void _selectDefault() {
    HapticFeedback.selectionClick();
    setState(() {
      _current = const CardAppearance.none();
    });
  }

  void _setCustomColor(Color c) {
    HapticFeedback.selectionClick();
    final cols = List<Color>.from(
      _current.customColors.length >= 2
          ? _current.customColors
          : const [Color(0xFFC3E9DE), Color(0xFFD3DFF9)],
    );
    final idx = _activeStop.clamp(0, cols.length - 1);
    cols[idx] = c;
    setState(() {
      _current = _current.copyWith(presetKey: 'custom', customColors: cols);
    });
  }

  void _toggleThirdStop() {
    HapticFeedback.selectionClick();
    final cols = List<Color>.from(_current.customColors);
    if (cols.length >= 3) {
      cols.removeAt(2);
      if (_activeStop > 1) _activeStop = 1;
    } else {
      cols.add(const Color(0xFFF2EDBC));
      _activeStop = 2;
    }
    setState(() {
      _current = _current.copyWith(presetKey: 'custom', customColors: cols);
    });
  }

  void _randomizeCustom() {
    HapticFeedback.lightImpact();
    final rng = math.Random();
    final pool = List<Color>.from(kCustomGradientSwatches)..shuffle(rng);
    final count = _current.customColors.length >= 3 ? 3 : 2;
    setState(() {
      _current = CardAppearance(
        presetKey: 'custom',
        customColors: pool.take(count).toList(),
        angleDeg: (rng.nextInt(8) * 45).toDouble(),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final gradient = _current.toGradient();
    final previewInk = _current.isNone ? dc.ink : _current.primaryInk;
    final previewSub = _current.isNone ? dc.textSecondary : _current.secondaryInk;
    final iconBg = _current.isNone ? dc.cardMuted : _current.iconCircleBg;
    final iconFg = _current.isNone ? dc.ink : _current.iconCircleFg;
    final customStops = _current.customColors.length >= 2
        ? _current.customColors
        : const [Color(0xFFC3E9DE), Color(0xFFD3DFF9)];

    return Column(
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
          child: Row(
            children: [
              Text('Appearance', style: AppTypography.titleBar(dc.ink)),
              const Spacer(),
              PressableScale(
                haptic: true,
                onTap: _randomizeCustom,
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: dc.card,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(LucideIcons.shuffle, size: 14, color: dc.ink),
                      const SizedBox(width: 6),
                      Text(
                        'Surprise',
                        style: AppTypography.caption(dc.ink).copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.sm,
              AppSpacing.screen,
              AppSpacing.xl,
            ),
            children: [
              // Live preview card
              AnimatedContainer(
                duration: AppMotion.fast,
                curve: AppMotion.easeOut,
                height: 156,
                padding: const EdgeInsets.all(AppSpacing.screen),
                decoration: BoxDecoration(
                  color: _current.isNone ? dc.card : null,
                  gradient: gradient,
                  borderRadius: AppRadii.heroRadius,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: iconBg,
                            shape: BoxShape.circle,
                          ),
                          child: AppIcon(
                            widget.previewIcon,
                            size: 16,
                            color: iconFg,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          widget.previewDate,
                          style: AppTypography.caption(previewSub),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      widget.previewTitle.isEmpty
                          ? 'Your event'
                          : widget.previewTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleHero(previewInk),
                    ),
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          widget.previewCount,
                          style: AppTypography.gridCount(
                            previewInk,
                            sizeOverride: 38,
                          ),
                        ),
                        if (widget.previewUnit.isNotEmpty) ...[
                          const SizedBox(width: AppSpacing.xs),
                          Text(
                            widget.previewUnit,
                            style: AppTypography.unitSmall(previewSub),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Predefined Gradients
              Text('GRADIENTS', style: AppTypography.caption(dc.textSecondary)),
              const SizedBox(height: AppSpacing.sm),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.35,
                ),
                itemCount: kCardGradientPresets.length + 1,
                itemBuilder: (_, idx) {
                  if (idx == 0) {
                    final selected = _current.isNone;
                    return PressableScale(
                      haptic: true,
                      onTap: _selectDefault,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: dc.card,
                          borderRadius: BorderRadius.circular(16),
                          border: selected
                              ? Border.all(color: dc.ink, width: 2)
                              : Border.all(color: dc.hairline),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            if (selected)
                              Icon(LucideIcons.check, size: 15, color: dc.ink)
                            else
                              const SizedBox(height: 15),
                            Text(
                              'Default',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: AppTypography.family,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: dc.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  final preset = kCardGradientPresets[idx - 1];
                  final selected = _current.presetKey == preset.key;
                  final presetApp = CardAppearance.preset(preset);
                  return PressableScale(
                    haptic: true,
                    onTap: () => _selectPreset(preset),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: presetApp.toGradient(),
                        borderRadius: BorderRadius.circular(16),
                        border: selected
                            ? Border.all(color: dc.ink, width: 2)
                            : null,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (selected)
                            Icon(
                              LucideIcons.check,
                              size: 15,
                              color: presetApp.primaryInk,
                            )
                          else
                            const SizedBox(height: 15),
                          Text(
                            preset.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTypography.family,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: presetApp.primaryInk,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),

              // Custom Gradient Maker
              Row(
                children: [
                  Text(
                    'CUSTOM GRADIENT',
                    style: AppTypography.caption(dc.textSecondary),
                  ),
                  const Spacer(),
                  PressableScale(
                    haptic: true,
                    onTap: _toggleThirdStop,
                    child: Text(
                      customStops.length >= 3 ? 'Remove 3rd stop' : '+ Add 3rd stop',
                      style: AppTypography.caption(dc.ink).copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              RefCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stop chips
                    Row(
                      children: [
                        for (var i = 0; i < customStops.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          Expanded(
                            child: PressableScale(
                              haptic: true,
                              onTap: () => setState(() => _activeStop = i),
                              child: Container(
                                height: 40,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                decoration: BoxDecoration(
                                  color: dc.cardMuted,
                                  borderRadius: BorderRadius.circular(12),
                                  border: _activeStop == i
                                      ? Border.all(color: dc.ink, width: 1.5)
                                      : null,
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 18,
                                      height: 18,
                                      decoration: BoxDecoration(
                                        color: customStops[i],
                                        shape: BoxShape.circle,
                                        border: Border.all(color: dc.hairline),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Color ${i + 1}',
                                      style: TextStyle(
                                        fontFamily: AppTypography.family,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: dc.ink,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Swatch grid for active stop
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in kCustomGradientSwatches)
                          PressableScale(
                            haptic: true,
                            pressedScale: 0.9,
                            onTap: () => _setCustomColor(c),
                            child: Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(
                                color: c,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: customStops[_activeStop.clamp(
                                            0,
                                            customStops.length - 1,
                                          )]
                                              .toARGB32() ==
                                          c.toARGB32()
                                      ? dc.ink
                                      : dc.hairline,
                                  width: customStops[_activeStop.clamp(
                                            0,
                                            customStops.length - 1,
                                          )]
                                              .toARGB32() ==
                                          c.toARGB32()
                                      ? 2.2
                                      : 1,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Angle selector
                    Row(
                      children: [
                        Text(
                          'Angle',
                          style: AppTypography.caption(dc.textSecondary),
                        ),
                        const Spacer(),
                        Text(
                          '${_current.angleDeg.round()}°',
                          style: AppTypography.caption(dc.ink).copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        for (final a in const [0.0, 45.0, 90.0, 135.0, 180.0]) ...[
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: PressableScale(
                                haptic: true,
                                onTap: () => setState(() {
                                  _current = _current.copyWith(
                                    presetKey: 'custom',
                                    angleDeg: a,
                                  );
                                }),
                                child: Container(
                                  height: 32,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _current.angleDeg.round() == a.round()
                                        ? dc.black
                                        : dc.cardMuted,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    '${a.round()}°',
                                    style: TextStyle(
                                      fontFamily: AppTypography.family,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color:
                                          _current.angleDeg.round() == a.round()
                                              ? dc.onBlack
                                              : dc.ink,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Slider(
                      value: _current.angleDeg.clamp(0, 360),
                      min: 0,
                      max: 360,
                      activeColor: dc.ink,
                      inactiveColor: dc.hairline,
                      onChanged: (v) => setState(() {
                        _current = _current.copyWith(
                          presetKey: 'custom',
                          angleDeg: v,
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screen,
              AppSpacing.sm,
              AppSpacing.screen,
              AppSpacing.lg,
            ),
            child: PrimaryPillButton(
              label: 'Done',
              onPressed: () => Navigator.of(context).pop(_current),
            ),
          ),
        ),
      ],
    );
  }
}
