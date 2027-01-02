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
    this.defaultIsMesh = false,
  });

  final CardAppearance initial;
  final String previewTitle;
  final String previewIcon;
  final String previewCount;
  final String previewUnit;
  final String previewDate;
  final bool defaultIsMesh;

  static Future<CardAppearance?> show(
    BuildContext context, {
    required CardAppearance initial,
    required String previewTitle,
    required String previewIcon,
    required String previewCount,
    required String previewUnit,
    required String previewDate,
    bool defaultIsMesh = false,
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
          defaultIsMesh: defaultIsMesh,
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

  void _swapStops() {
    HapticFeedback.selectionClick();
    final cols = List<Color>.from(_current.customColors.reversed);
    setState(() {
      _current = _current.copyWith(presetKey: 'custom', customColors: cols);
    });
  }

  void _randomizeCustom() {
    HapticFeedback.lightImpact();
    final rng = math.Random();
    // Pick from the same luminance band (light pastels OR rich darks) so
    // contrast stays sharp and legible across the entire card.
    final wantDark = rng.nextBool();
    final band = kCustomGradientSwatches
        .where((c) => wantDark ? c.computeLuminance() < 0.25 : c.computeLuminance() >= 0.45)
        .toList();
    final pool = (band.length >= 3 ? band : List<Color>.from(kCustomGradientSwatches))
      ..shuffle(rng);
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
    final useMeshDefault = _current.isNone && widget.defaultIsMesh;
    final previewInk = useMeshDefault
        ? DayCountTokens.heroInk
        : (_current.isNone ? dc.ink : _current.primaryInk);
    final previewSub = useMeshDefault
        ? DayCountTokens.heroSecondary
        : (_current.isNone ? dc.textSecondary : _current.secondaryInk);
    final iconBg = useMeshDefault
        ? Colors.white.withValues(alpha: 0.85)
        : (_current.isNone ? dc.cardMuted : _current.iconCircleBg);
    final iconFg = useMeshDefault
        ? DayCountTokens.heroInk
        : (_current.isNone ? dc.ink : _current.iconCircleFg);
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
              Builder(
                builder: (_) {
                  final previewBody = SizedBox(
                    height: 156 - (AppSpacing.screen * 2),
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
                  );

                  if (useMeshDefault) {
                    return HeroMeshContainer(
                      padding: const EdgeInsets.all(AppSpacing.screen),
                      child: previewBody,
                    );
                  }

                  return AnimatedContainer(
                    duration: AppMotion.fast,
                    curve: AppMotion.easeOut,
                    padding: const EdgeInsets.all(AppSpacing.screen),
                    decoration: BoxDecoration(
                      color: _current.isNone ? dc.card : null,
                      gradient: gradient,
                      borderRadius: AppRadii.heroRadius,
                    ),
                    child: previewBody,
                  );
                },
              ),
              const SizedBox(height: AppSpacing.xl),

              // Predefined Gradients
              Text('GRADIENTS', style: AppTypography.caption(dc.textSecondary)),
              const SizedBox(height: AppSpacing.sm),
              GridView.builder(
                padding: EdgeInsets.zero,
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
                    final tileInk = widget.defaultIsMesh
                        ? DayCountTokens.heroInk
                        : dc.ink;
                    final tileContent = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (selected)
                          Icon(LucideIcons.check, size: 15, color: tileInk)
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
                            color: tileInk,
                          ),
                        ),
                      ],
                    );

                    return PressableScale(
                      haptic: true,
                      onTap: _selectDefault,
                      child: widget.defaultIsMesh
                          ? Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: selected
                                    ? Border.all(color: dc.ink, width: 2)
                                    : null,
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  selected ? 14 : 16,
                                ),
                                child: HeroMeshContainer(
                                  padding: const EdgeInsets.all(10),
                                  child: tileContent,
                                ),
                              ),
                            )
                          : Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: dc.card,
                                borderRadius: BorderRadius.circular(16),
                                border: selected
                                    ? Border.all(color: dc.ink, width: 2)
                                    : Border.all(color: dc.hairline),
                              ),
                              child: tileContent,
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
                    onTap: _swapStops,
                    child: Container(
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: dc.card,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            LucideIcons.arrowLeftRight,
                            size: 13,
                            color: dc.ink,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Swap',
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
                  const SizedBox(width: 6),
                  PressableScale(
                    haptic: true,
                    onTap: _toggleThirdStop,
                    child: Container(
                      height: 28,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: dc.card,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            customStops.length >= 3
                                ? LucideIcons.minus
                                : LucideIcons.plus,
                            size: 13,
                            color: dc.ink,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            customStops.length >= 3 ? '3rd' : 'Stop',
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
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              RefCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Interactive gradient bar with tappable stop knobs
                    Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: customStops,
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(
                          color: dc.hairline.withValues(alpha: 0.7),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (var i = 0; i < customStops.length; i++)
                            PressableScale(
                              haptic: true,
                              pressedScale: 0.9,
                              onTap: () => setState(() => _activeStop = i),
                              child: AnimatedContainer(
                                duration: AppMotion.fast,
                                curve: AppMotion.easeOut,
                                width: _activeStop == i ? 36 : 28,
                                height: _activeStop == i ? 36 : 28,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: customStops[i],
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: _activeStop == i ? 3.0 : 2.0,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: _activeStop == i ? 0.22 : 0.10,
                                      ),
                                      blurRadius: _activeStop == i ? 8 : 4,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    fontFamily: AppTypography.family,
                                    fontSize: _activeStop == i ? 12 : 10,
                                    fontWeight: FontWeight.w700,
                                    color:
                                        CardAppearance.inkForColor(
                                          customStops[i],
                                        ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Balanced 3×6 swatch grid (18 colors, zero orphans)
                    Builder(
                      builder: (_) {
                        final palette =
                            kCustomGradientSwatches.take(18).toList();
                        final activeColor = customStops[
                            _activeStop.clamp(0, customStops.length - 1)];
                        return GridView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 6,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.0,
                          ),
                          itemCount: palette.length,
                          itemBuilder: (_, idx) {
                            final c = palette[idx];
                            final selected =
                                activeColor.toARGB32() == c.toARGB32();
                            final checkColor = CardAppearance.inkForColor(c);
                            return PressableScale(
                              haptic: true,
                              pressedScale: 0.9,
                              onTap: () => _setCustomColor(c),
                              child: AnimatedContainer(
                                duration: AppMotion.fast,
                                curve: AppMotion.easeOut,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selected ? dc.ink : dc.hairline,
                                    width: selected ? 2.2 : 1,
                                  ),
                                ),
                                child: selected
                                    ? Icon(
                                        LucideIcons.check,
                                        size: 16,
                                        color: checkColor,
                                      )
                                    : null,
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Direction row (sleek segmented capsule + minimal angle readout)
                    Row(
                      children: [
                        Text(
                          'Direction',
                          style: AppTypography.caption(dc.textSecondary),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: dc.cardMuted,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${_current.angleDeg.round()}°',
                            style: TextStyle(
                              fontFamily: AppTypography.family,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: dc.ink,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      height: 40,
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: dc.cardMuted,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          for (final d in const [
                            (angle: 0.0, icon: LucideIcons.arrowRight),
                            (angle: 45.0, icon: LucideIcons.arrowDownRight),
                            (angle: 90.0, icon: LucideIcons.arrowDown),
                            (angle: 135.0, icon: LucideIcons.arrowDownLeft),
                            (angle: 225.0, icon: LucideIcons.arrowUpLeft),
                            (angle: 315.0, icon: LucideIcons.arrowUpRight),
                          ])
                            Expanded(
                              child: PressableScale(
                                haptic: true,
                                onTap: () => setState(() {
                                  _current = _current.copyWith(
                                    presetKey: 'custom',
                                    angleDeg: d.angle,
                                  );
                                }),
                                child: AnimatedContainer(
                                  duration: AppMotion.fast,
                                  curve: AppMotion.easeOut,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _current.angleDeg.round() ==
                                            d.angle.round()
                                        ? dc.card
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    d.icon,
                                    size: 16,
                                    color: _current.angleDeg.round() ==
                                            d.angle.round()
                                        ? dc.ink
                                        : dc.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 4,
                        activeTrackColor: dc.ink,
                        inactiveTrackColor: dc.cardMuted,
                        thumbColor: dc.ink,
                        overlayShape: SliderComponentShape.noOverlay,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 7,
                        ),
                      ),
                      child: Slider(
                        value: _current.angleDeg.clamp(0, 360),
                        min: 0,
                        max: 360,
                        onChanged: (v) => setState(() {
                          _current = _current.copyWith(
                            presetKey: 'custom',
                            angleDeg: v,
                          );
                        }),
                      ),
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
