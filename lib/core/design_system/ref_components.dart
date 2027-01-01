import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Ripple-free pressable container: scales to 0.97–0.98 in 120 ms.
class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.pressedScale = 0.97,
    this.haptic = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double pressedScale;
  final bool haptic;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null && widget.onLongPress == null
          ? null
          : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null && widget.onLongPress == null
          ? null
          : (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.selectionClick();
              widget.onTap!();
            },
      onLongPress: widget.onLongPress,
      child: AnimatedScale(
        scale: (_pressed && !reduce) ? widget.pressedScale : 1.0,
        duration: AppMotion.press,
        curve: AppMotion.easeOut,
        child: AnimatedOpacity(
          opacity: _pressed ? 0.85 : 1.0,
          duration: AppMotion.press,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Primary solid near-black pill button (height 60, radius 30).
class PrimaryPillButton extends StatelessWidget {
  const PrimaryPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final enabled = onPressed != null;
    final pill = PressableScale(
      onTap: onPressed,
      pressedScale: 0.98,
      child: Container(
        height: 60,
        width: expand ? double.infinity : null,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.xl,
        ),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? dc.black : dc.track,
          borderRadius: AppRadii.pillRadius,
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 20,
                color: enabled ? dc.onBlack : dc.textTertiary,
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.button(
                  enabled ? dc.onBlack : dc.textTertiary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return pill;
  }
}

/// 40 dp circular icon button, ripple-free.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.filled = false,
    this.size = 40,
    this.iconSize = 22,
    this.color,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool filled;
  final double size;
  final double iconSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final child = Semantics(
      button: true,
      label: tooltip,
      child: PressableScale(
        onTap: onTap,
        pressedScale: 0.92,
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: filled ? dc.card : const Color(0x00000000),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: iconSize, color: color ?? dc.ink),
        ),
      ),
    );
    return child;
  }
}

/// Custom top bar (no Material AppBar): left icon, centered titleBar, optional right widget.
class RefTopBar extends StatelessWidget {
  const RefTopBar({
    super.key,
    this.leading,
    this.title,
    this.trailing,
  });

  final Widget? leading;
  final String? title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md,
        MediaQuery.paddingOf(context).top + AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: SizedBox(
        height: 44,
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: leading ?? const SizedBox.shrink(),
              ),
            ),
            Expanded(
              child: title != null
                  ? Text(
                      title!,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleBar(dc.ink),
                    )
                  : const SizedBox.shrink(),
            ),
            SizedBox(
              width: 44,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: trailing ?? const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Flat white card with large radius and zero shadow.
class RefCard extends StatelessWidget {
  const RefCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.radius,
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final BorderRadius? radius;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final box = Container(
      padding: padding ?? const EdgeInsets.all(AppSpacing.screen),
      decoration: BoxDecoration(
        color: color ?? dc.card,
        borderRadius: radius ?? AppRadii.cardRadius,
      ),
      child: child,
    );
    if (onTap == null && onLongPress == null) return box;
    return PressableScale(
      onTap: onTap,
      onLongPress: onLongPress,
      child: box,
    );
  }
}

/// Subtle hairline divider (used sparingly inside sheets and lists).
class RefHairline extends StatelessWidget {
  const RefHairline({super.key, this.indent = 0});
  final double indent;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: EdgeInsetsDirectional.only(start: indent),
      color: context.dc.hairline,
    );
  }
}

/// Text tabs without underline (selected = ink w600, others = textSecondary w500).
class RefTextTabs extends StatelessWidget {
  const RefTextTabs({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.padding = AppSpacing.screenHorizontal,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.lg),
        itemBuilder: (_, idx) {
          final selected = idx == selectedIndex;
          return PressableScale(
            haptic: true,
            onTap: () => onSelected(idx),
            child: Center(
              child: Text(
                labels[idx],
                style: AppTypography.tab(
                  selected ? dc.ink : dc.textSecondary,
                  selected: selected,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Pill segmented filter (1W 1M 6M 1Y style).
class PillSegmentedFilter extends StatelessWidget {
  const PillSegmentedFilter({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: dc.cardMuted,
        borderRadius: AppRadii.pillRadius,
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: PressableScale(
                haptic: true,
                onTap: () => onSelected(i),
                child: AnimatedContainer(
                  duration: AppMotion.fast,
                  curve: AppMotion.easeOutCubic,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == selectedIndex ? dc.card : const Color(0x00000000),
                    borderRadius: AppRadii.pillRadius,
                  ),
                  child: Text(
                    labels[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.tab(
                      i == selectedIndex ? dc.ink : dc.textSecondary,
                      selected: i == selectedIndex,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Custom 48×28 toggle switch (no Material Switch).
class RefToggle extends StatelessWidget {
  const RefToggle({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return PressableScale(
      haptic: true,
      pressedScale: 0.94,
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: AppMotion.easeOutCubic,
        width: 48,
        height: 28,
        padding: const EdgeInsets.all(2),
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: value ? dc.black : dc.track,
          borderRadius: AppRadii.pillRadius,
        ),
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: value ? dc.onBlack : dc.card,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

/// Shared segmented tick progress bar used across Hero, compact cards, and Detail.
/// Ticks are 4dp wide, 14dp tall, fully rounded (2dp radius), with 3dp gaps.
/// Automatically fills the available width: count = floor((width + 3) / 7).
class ProgressTicks extends StatefulWidget {
  const ProgressTicks({
    super.key,
    required this.progress,
    this.height = 14,
    this.filledColor,
    this.emptyColor,
    this.allEmptyMuted = false,
    this.fixedTickCount,
  });

  final double progress;
  final double height;
  final Color? filledColor;
  final Color? emptyColor;
  final bool allEmptyMuted;
  final int? fixedTickCount;

  @override
  State<ProgressTicks> createState() => _ProgressTicksState();
}

class _ProgressTicksState extends State<ProgressTicks>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isDismissed) {
      final reduce = MediaQuery.disableAnimationsOf(context);
      if (reduce) {
        _controller.value = 1.0;
      } else {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final defaultFilled =
        dc.isDark ? const Color(0xFFF5F4F7) : const Color(0xFF141316);
    final fill = widget.filledColor ?? defaultFilled;
    final empty = widget.emptyColor ?? fill.withValues(alpha: 0.18);

    Widget buildRow(int tickCount, double animProgress) {
      final effectiveCount = tickCount.clamp(1, 80);
      final targetProgress = widget.progress.clamp(0.0, 1.0);
      var filledCount = widget.allEmptyMuted
          ? 0
          : (targetProgress * effectiveCount).round();
      if (!widget.allEmptyMuted && targetProgress > 0 && filledCount == 0) {
        filledCount = 1;
      }
      final animatedFilled = (filledCount * animProgress).round();

      return SizedBox(
        height: widget.height,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < effectiveCount; i++)
              Container(
                width: 4,
                height: widget.height,
                margin: EdgeInsetsDirectional.only(
                  end: i == effectiveCount - 1 ? 0 : 3,
                ),
                decoration: BoxDecoration(
                  color: i < animatedFilled ? fill : empty,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = Curves.easeOut.transform(_controller.value);
        if (widget.fixedTickCount != null) {
          return buildRow(widget.fixedTickCount!, t);
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : 120.0;
            final count = ((width + 3) / 7).floor();
            return buildRow(count, t);
          },
        );
      },
    );
  }
}

/// Kept as an alias delegating to the single shared [ProgressTicks] widget.
class TickProgressBar extends StatelessWidget {
  const TickProgressBar({
    super.key,
    required this.progress,
    this.tickCount = 24,
    this.height = 14,
    this.filledColor,
    this.emptyColor,
  });

  final double progress;
  final int tickCount;
  final double height;
  final Color? filledColor;
  final Color? emptyColor;

  @override
  Widget build(BuildContext context) {
    return ProgressTicks(
      progress: progress,
      fixedTickCount: tickCount,
      height: height,
      filledColor: filledColor,
      emptyColor: emptyColor,
    );
  }
}

/// Thin 3 dp circular progress ring (36–40 dp) starting at 12 o'clock.
class RingProgress extends StatelessWidget {
  const RingProgress({
    super.key,
    required this.progress,
    this.size = 38,
    this.strokeWidth = 3,
    this.trackColor,
    this.progressColor,
  });

  final double progress;
  final double size;
  final double strokeWidth;
  final Color? trackColor;
  final Color? progressColor;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress.clamp(0.0, 1.0),
          strokeWidth: strokeWidth,
          trackColor: trackColor ?? dc.track,
          progressColor: progressColor ?? dc.ink,
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - strokeWidth) / 2;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress > 0) {
      final arcPaint = Paint()
        ..color = progressColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}

/// Thin 4 dp rounded horizontal progress bar.
class ThinProgressBar extends StatelessWidget {
  const ThinProgressBar({super.key, required this.progress, this.height = 4});
  final double progress;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return ClipRRect(
      borderRadius: AppRadii.pillRadius,
      child: Container(
        height: height,
        width: double.infinity,
        color: dc.track,
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: progress.clamp(0.0, 1.0),
          child: Container(
            decoration: BoxDecoration(
              color: dc.ink,
              borderRadius: AppRadii.pillRadius,
            ),
          ),
        ),
      ),
    );
  }
}

/// Hero pastel mesh — ALWAYS light & pastel on white in both Light & Dark themes (§1).
class HeroMeshContainer extends StatelessWidget {
  const HeroMeshContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.screen),
    this.onTap,
    this.onLongPress,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final box = ClipRRect(
      borderRadius: AppRadii.heroRadius,
      child: CustomPaint(
        painter: const _HeroMeshPainter(
          mint: DayCountTokens.heroMint,
          lavender: DayCountTokens.heroLavender,
          yellow: DayCountTokens.heroYellow,
        ),
        child: Padding(padding: padding, child: child),
      ),
    );
    if (onTap == null && onLongPress == null) return box;
    return PressableScale(onTap: onTap, onLongPress: onLongPress, child: box);
  }
}

class _HeroMeshPainter extends CustomPainter {
  const _HeroMeshPainter({
    required this.mint,
    required this.lavender,
    required this.yellow,
  });

  final Color mint;
  final Color lavender;
  final Color yellow;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Pure white base so soft pastel blobs stay bright, airy, and never muddy
    canvas.drawRect(rect, Paint()..color = const Color(0xFFFFFFFF));

    // Soft mint blob top-left
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.85, -0.75),
          radius: 1.15,
          colors: [mint, mint.withValues(alpha: 0)],
        ).createShader(rect),
    );
    // Soft lavender blob top-right
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.9, -0.65),
          radius: 1.1,
          colors: [lavender, lavender.withValues(alpha: 0)],
        ).createShader(rect),
    );
    // Soft pale yellow blob bottom
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.15, 0.95),
          radius: 1.1,
          colors: [yellow, yellow.withValues(alpha: 0)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _HeroMeshPainter oldDelegate) =>
      oldDelegate.mint != mint ||
      oldDelegate.lavender != lavender ||
      oldDelegate.yellow != yellow;
}

/// 56 dp pastel circle avatar with optional black check badge (§5.10).
class PastelAvatar extends StatelessWidget {
  const PastelAvatar({
    super.key,
    required this.color,
    required this.child,
    this.selected = false,
    this.size = 56,
  });

  final Color color;
  final Widget child;
  final bool selected;
  final double size;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: child,
          ),
          if (selected)
            PositionedDirectional(
              end: -1,
              bottom: -1,
              child: Container(
                width: 18,
                height: 18,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: dc.black,
                  shape: BoxShape.circle,
                  border: Border.all(color: dc.canvas, width: 1.5),
                ),
                child: Icon(LucideIcons.check, size: 11, color: dc.onBlack),
              ),
            ),
        ],
      ),
    );
  }
}

/// Minimalist sparkline chart for Since reset history (end dot + subtle fade under line).
class SparklineChart extends StatelessWidget {
  const SparklineChart({
    super.key,
    required this.values,
    this.height = 100,
  });

  final List<double> values;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparklinePainter(
          values: values.isEmpty ? const [0, 0] : values,
          lineColor: dc.ink,
          ringColor: dc.card,
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  const _SparklinePainter({
    required this.values,
    required this.lineColor,
    required this.ringColor,
  });

  final List<double> values;
  final Color lineColor;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = values.fold<double>(1, (a, b) => math.max(a, b));
    final pts = <Offset>[];
    final stepX = values.length == 1 ? size.width : size.width / (values.length - 1);
    for (var i = 0; i < values.length; i++) {
      final x = values.length == 1 ? size.width / 2 : i * stepX;
      final norm = (values[i] / maxVal).clamp(0.0, 1.0);
      final y = size.height - 10 - (norm * (size.height - 22));
      pts.add(Offset(x, y));
    }

    final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      linePath.lineTo(pts[i].dx, pts[i].dy);
    }

    // Subtle fade under sparkline (allowed only inside charts per §5.10)
    final fillPath = Path.from(linePath)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            lineColor.withValues(alpha: 0.08),
            lineColor.withValues(alpha: 0.0),
          ],
        ).createShader(Offset.zero & size),
    );

    canvas.drawPath(
      linePath,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // End dot with light ring
    final last = pts.last;
    canvas.drawCircle(last, 6, Paint()..color = ringColor);
    canvas.drawCircle(last, 4, Paint()..color = lineColor);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.lineColor != lineColor;
}

/// Animated number swapper for smooth unit/value changes (400 ms, tabular width).
class RefRollingNumber extends StatelessWidget {
  const RefRollingNumber({
    super.key,
    required this.text,
    required this.style,
    this.textAlign = TextAlign.start,
  });

  final String text;
  final TextStyle style;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduce ? AppMotion.press : AppMotion.number,
      switchInCurve: AppMotion.emphasized,
      switchOutCurve: AppMotion.easeOut,
      transitionBuilder: (child, anim) {
        if (reduce) return FadeTransition(opacity: anim, child: child);
        return FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.14),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        );
      },
      child: Text(
        text,
        key: ValueKey(text),
        textAlign: textAlign,
        maxLines: 1,
        style: style,
      ),
    );
  }
}

/// Horizontally scrollable segmented filter pills (§4):
/// height 34dp, h-padding 14dp, radius 17dp, 14sp w500, 8dp gap, 180ms easeOut, no ripple.
class FilterPillRow extends StatelessWidget {
  const FilterPillRow({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.padding = AppSpacing.screenHorizontal,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: padding,
        itemCount: labels.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (_, idx) {
          final selected = idx == selectedIndex;
          return PressableScale(
            haptic: true,
            pressedScale: 0.96,
            onTap: () => onSelected(idx),
            child: AnimatedContainer(
              duration: AppMotion.fast,
              curve: AppMotion.easeOut,
              height: 34,
              alignment: Alignment.center,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: selected ? dc.black : dc.card,
                borderRadius: AppRadii.filterPillRadius,
              ),
              child: Text(
                labels[idx],
                maxLines: 1,
                style: AppTypography.filterPill(
                  selected ? dc.onBlack : dc.ink,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Shows a reference-style black pill snackbar with optional Undo.
void showRefSnackbar(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(seconds: 5),
      content: Text(message),
      action: (actionLabel != null && onAction != null)
          ? SnackBarAction(label: actionLabel, onPressed: onAction)
          : null,
    ),
  );
}
