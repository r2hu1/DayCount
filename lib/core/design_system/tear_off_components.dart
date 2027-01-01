import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/enums.dart';
import 'tokens.dart';

/// 1 dp hairline rule in the theme's hairline token.
class HairlineDivider extends StatelessWidget {
  const HairlineDivider({super.key, this.indent = 0, this.endIndent = 0});
  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      indent: indent,
      endIndent: endIndent,
      color: context.dc.hairline,
    );
  }
}

/// Signature Tear-off perforated dotted edge drawn at the top of day sheets.
class PerforatedEdge extends StatelessWidget {
  const PerforatedEdge({super.key, this.color, this.height = 10});
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _PerforatedPainter(color ?? context.dc.hairline),
      ),
    );
  }
}

class _PerforatedPainter extends CustomPainter {
  const _PerforatedPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const dotRadius = 1.6;
    const spacing = 10.0;
    final y = size.height / 2;
    for (var x = dotRadius + 2; x < size.width - dotRadius; x += spacing) {
      canvas.drawCircle(Offset(x, y), dotRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _PerforatedPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Tracked uppercase unit label with directional arrow (down = Until, up = Since).
class DirectionUnitLabel extends StatelessWidget {
  const DirectionUnitLabel({
    super.key,
    required this.mode,
    required this.label,
    this.isToday = false,
  });

  final EventMode mode;
  final String label;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final color = isToday
        ? dc.accent
        : (mode == EventMode.until ? dc.untilTone : dc.sinceTone);
    final iconData = isToday
        ? LucideIcons.circleDot
        : (mode == EventMode.until
            ? LucideIcons.arrowDown
            : LucideIcons.arrowUp);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(iconData, size: 12, color: color),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelCaps(color),
          ),
        ),
      ],
    );
  }
}

/// Subtle mechanical vertical digit roll for count changes (respects reduce motion).
class RollingCountText extends StatelessWidget {
  const RollingCountText({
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
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduceMotion ? AppMotion.fast : AppMotion.numberRoll,
      switchInCurve: AppMotion.emphasizedCurve,
      switchOutCurve: AppMotion.easeOut,
      transitionBuilder: (child, animation) {
        if (reduceMotion) {
          return FadeTransition(opacity: animation, child: child);
        }
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.16),
              end: Offset.zero,
            ).animate(animation),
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

/// Start-aligned primary filled-ink button (radius 12, height 52).
class PrimaryInkButton extends StatelessWidget {
  const PrimaryInkButton({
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
    final button = SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: dc.ink,
          foregroundColor: dc.background,
          disabledBackgroundColor: dc.surfaceAlt,
          disabledForegroundColor: dc.inkTertiary,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: AppRadii.buttonRadius),
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.xl,
          ),
          textStyle: AppTypography.labelLarge(dc.background),
        ),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18),
              const SizedBox(width: AppSpacing.sm),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

/// Outlined day-sheet illustration drawn with CustomPainter for Home empty state.
class DaySheetEmptyArt extends StatelessWidget {
  const DaySheetEmptyArt({super.key});

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return SizedBox(
      width: 120,
      height: 136,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _DaySheetOutlinePainter(
                borderColor: dc.hairline,
                fillColor: dc.surface,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.lg),
            child: Text(
              '0',
              style: AppTypography.displayCount(
                dc.hairline,
                scale: 72,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DaySheetOutlinePainter extends CustomPainter {
  const _DaySheetOutlinePainter({
    required this.borderColor,
    required this.fillColor,
  });

  final Color borderColor;
  final Color fillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      Offset.zero & size,
      const Radius.circular(AppRadii.hero),
    );
    canvas.drawRRect(rect, Paint()..color = fillColor);
    canvas.drawRRect(
      rect,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    // Perforated dots across top
    final dotPaint = Paint()..color = borderColor;
    for (var x = 14.0; x < size.width - 10; x += 10) {
      canvas.drawCircle(Offset(x, 18), 1.6, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _DaySheetOutlinePainter oldDelegate) =>
      oldDelegate.borderColor != borderColor ||
      oldDelegate.fillColor != fillColor;
}
