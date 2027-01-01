import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/tokens.dart';

/// Custom-built photorealistic phone mockup showing DayCount widgets in context.
/// Zero images, zero Material widgets, zero ripples. All numbers use Geist tabular.
class WidgetPreviewMockup extends StatefulWidget {
  const WidgetPreviewMockup({super.key});

  @override
  State<WidgetPreviewMockup> createState() => _WidgetPreviewMockupState();
}

class _WidgetPreviewMockupState extends State<WidgetPreviewMockup>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else if (_controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _interval(double begin, double end, [Curve curve = Curves.easeOutCubic]) {
    return curve.transform(
      ((_controller.value - begin) / (end - begin)).clamp(0.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final isDark = dc.isDark;

    return MediaQuery.withNoTextScaling(
      child: AnimatedBuilder(
      animation: _controller,
      builder: (_, _) {
        final phoneT = _interval(0.0, 0.29); // 0..420ms
        final w1T = _interval(0.20, 0.39); // Japan trip
        final w2T = _interval(0.28, 0.47); // Bike service
        final w3T = _interval(0.36, 0.55); // Exam
        final numT = _interval(0.32, 0.80); // 0 -> target over 700ms
        final tickT = _interval(0.50, 0.85); // left-to-right 500ms

        final daysLeft = (14 * numT).round();
        final daysSince = (42 * numT).round();

        return Opacity(
          opacity: phoneT,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - phoneT)),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: ClipRect(
                child: SizedBox(
                  width: 268,
                  height: 368,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: 0,
                        left: 14,
                        right: 14,
                        height: 506,
                        child: Container(
                          width: 240,
                          height: 506,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF141316),
                            borderRadius: BorderRadius.circular(40),
                            border: isDark
                                ? Border.all(
                                    color: const Color(0xFF2A2A2D),
                                    width: 1,
                                  )
                                : null,
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x18000000),
                                blurRadius: 24,
                                offset: Offset(0, 12),
                              ),
                            ],
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(34),
                            child: CustomPaint(
                              painter: _WallpaperPainter(isDark: isDark),
                              child: Stack(
                                children: [
                        // Punch-hole camera centered 12dp from top
                        Positioned(
                          top: 12,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xFF000000),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ),

                        // Home screen content
                        Column(
                          children: [
                            // Status bar (24dp tall, 14dp h-pad)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(14, 7, 14, 0),
                              child: SizedBox(
                                height: 24,
                                child: Row(
                                  children: [
                                    Text(
                                      '9:41',
                                      style: TextStyle(
                                        fontFamily: AppTypography.family,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: isDark
                                            ? const Color(0xFFF5F5F7)
                                            : const Color(0xFF0A0A0A),
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    SizedBox(
                                      width: 34,
                                      height: 12,
                                      child: CustomPaint(
                                        painter: _StatusGlyphsPainter(
                                          color: isDark
                                              ? const Color(0xFFF5F5F7)
                                              : const Color(0xFF0A0A0A),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // 4-col grid area (14dp side padding)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              child: Column(
                                children: [
                                  // Row 1: Wide 4×2 hero widget ("Japan trip")
                                  Opacity(
                                    opacity: w1T,
                                    child: Transform.scale(
                                      scale: 0.94 + 0.06 * w1T,
                                      child: _JapanTripWidget(
                                        days: daysLeft,
                                        tickProgress: tickT * 0.65,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),

                                  // Row 2: Small 2×2 Since + Small 2×2 Milestone
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Opacity(
                                          opacity: w2T,
                                          child: Transform.scale(
                                            scale: 0.94 + 0.06 * w2T,
                                            child: _BikeServiceWidget(
                                              days: daysSince,
                                              ringProgress: tickT * 0.47,
                                              isDark: isDark,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Opacity(
                                          opacity: w3T,
                                          child: Transform.scale(
                                            scale: 0.94 + 0.06 * w3T,
                                            child: _ExamMilestoneWidget(
                                              isDark: isDark,
                                              textOpacity: numT,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),

                                  // Row 3: 4 app-icon placeholders (45dp, 14dp radius)
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      for (var i = 0; i < 4; i++)
                                        Container(
                                          width: 45,
                                          height: 45,
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? const Color(0xB318181A)
                                                : const Color(0xB3FFFFFF),
                                            borderRadius:
                                                BorderRadius.circular(14),
                                          ),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            const Spacer(),

                            // Dock: 52dp pill, 18dp radius, 4 placeholders (34dp)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              child: Container(
                                height: 52,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 12),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0x9918181A)
                                      : const Color(0x99FFFFFF),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    for (var i = 0; i < 4; i++)
                                      Container(
                                        width: 34,
                                        height: 34,
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? const Color(0xFF2A2A2D)
                                              : const Color(0xFFEAEAEC),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Navigation handle (60dp × 4dp, 8dp from bottom)
                            Container(
                              width: 60,
                              height: 4,
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0x40FFFFFF)
                                    : const Color(0x400A0A0A),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 52,
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  dc.canvas.withValues(alpha: 0.0),
                                  dc.canvas,
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
    );
  }
}

class _WallpaperPainter extends CustomPainter {
  const _WallpaperPainter({required this.isDark});
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final base = isDark ? const Color(0xFF0B0B0C) : const Color(0xFFF5F4F7);
    final blobAlpha = isDark ? 0.18 : 0.35;
    canvas.drawRect(rect, Paint()..color = base);

    final mint = const Color(0xFFC3E9DE).withValues(alpha: blobAlpha);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.85, -0.7),
          radius: 1.0,
          colors: [mint, mint.withValues(alpha: 0)],
        ).createShader(rect),
    );

    final lavender = const Color(0xFFD3DFF9).withValues(alpha: blobAlpha);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(0.85, 0.8),
          radius: 1.0,
          colors: [lavender, lavender.withValues(alpha: 0)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _WallpaperPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

class _StatusGlyphsPainter extends CustomPainter {
  const _StatusGlyphsPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    // Signal bars
    canvas.drawLine(const Offset(1, 9), const Offset(1, 7), stroke);
    canvas.drawLine(const Offset(4.5, 9), const Offset(4.5, 5), stroke);
    canvas.drawLine(const Offset(8, 9), const Offset(8, 3), stroke);

    // Battery outline + fill
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(14, 2.5, 16, 7.5),
      const Radius.circular(2),
    );
    canvas.drawRRect(body, stroke);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(16, 4.5, 9.5, 3.5),
        const Radius.circular(0.8),
      ),
      Paint()..color = color,
    );
    canvas.drawLine(const Offset(32, 4.8), const Offset(32, 7.7), stroke);
  }

  @override
  bool shouldRepaint(covariant _StatusGlyphsPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _JapanTripWidget extends StatelessWidget {
  const _JapanTripWidget({required this.days, required this.tickProgress});
  final int days;
  final double tickProgress;

  @override
  Widget build(BuildContext context) {
    final filledTicks = (tickProgress.clamp(0.0, 1.0) * 20).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: CustomPaint(
        painter: const _HeroBlobPainter(),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFFFFF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      LucideIcons.plane,
                      size: 13,
                      color: Color(0xFF0A0A0A),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Japan trip',
                    style: TextStyle(
                      fontFamily: AppTypography.family,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF0A0A0A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$days',
                    style: const TextStyle(
                      fontFamily: AppTypography.family,
                      fontSize: 36,
                      fontWeight: FontWeight.w600,
                      height: 1.0,
                      letterSpacing: -1.4,
                      color: Color(0xFF0A0A0A),
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'days',
                    style: TextStyle(
                      fontFamily: AppTypography.family,
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Color(0xFF7A7A7C),
                    ),
                  ),
                  const Spacer(),
                  const Flexible(
                    child: Text(
                      '21 Jan',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTypography.family,
                        fontSize: 11,
                        color: Color(0xFF7A7A7C),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < 20; i++)
                    Container(
                      width: 3,
                      height: 10,
                      margin: EdgeInsets.only(right: i == 19 ? 0 : 2),
                      decoration: BoxDecoration(
                        color: i < filledTicks
                            ? const Color(0xFF141316)
                            : const Color(0x26141316),
                        borderRadius: BorderRadius.circular(1.5),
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
}

class _HeroBlobPainter extends CustomPainter {
  const _HeroBlobPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = const Color(0xFFFFFFFF));
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.85, -0.75),
          radius: 1.15,
          colors: [Color(0xFFC3E9DE), Color(0x00C3E9DE)],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.9, -0.65),
          radius: 1.1,
          colors: [Color(0xFFD3DFF9), Color(0x00D3DFF9)],
        ).createShader(rect),
    );
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.15, 0.95),
          radius: 1.1,
          colors: [Color(0xFFF2EDBC), Color(0x00F2EDBC)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _HeroBlobPainter oldDelegate) => false;
}

class _BikeServiceWidget extends StatelessWidget {
  const _BikeServiceWidget({
    required this.days,
    required this.ringProgress,
    required this.isDark,
  });

  final int days;
  final double ringProgress;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF18181A) : const Color(0xFFFFFFFF);
    final ink = isDark ? const Color(0xFFF5F5F7) : const Color(0xFF0A0A0A);
    final track = isDark ? const Color(0xFF2A2A2D) : const Color(0xFFEAEAEC);

    return Container(
      height: 126,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(22, 22),
                  painter: _MiniRingPainter(
                    progress: ringProgress,
                    track: track,
                    stroke: ink,
                  ),
                ),
                Icon(LucideIcons.bike, size: 11, color: ink),
              ],
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Bike service',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 10.5,
              color: Color(0xFF7A7A7C),
            ),
          ),
          const Spacer(),
          Text(
            '$days',
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 32,
              fontWeight: FontWeight.w600,
              height: 0.95,
              letterSpacing: -1.0,
              color: ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const Text(
            'days since',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 10.5,
              color: Color(0xFFAEB0B4),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniRingPainter extends CustomPainter {
  const _MiniRingPainter({
    required this.progress,
    required this.track,
    required this.stroke,
  });

  final double progress;
  final Color track;
  final Color stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide - 2) / 2;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MiniRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _ExamMilestoneWidget extends StatelessWidget {
  const _ExamMilestoneWidget({
    required this.isDark,
    required this.textOpacity,
  });

  final bool isDark;
  final double textOpacity;

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFFF5F5F7) : const Color(0xFF141316);
    final fg = isDark ? const Color(0xFF0B0B0C) : const Color(0xFFFFFFFF);
    final sub = fg.withValues(alpha: 0.6);

    return Container(
      height: 126,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
                child: Icon(LucideIcons.check, size: 12, color: bg),
              ),
              const Spacer(),
              Icon(LucideIcons.graduationCap, size: 12, color: fg),
            ],
          ),
          const Spacer(),
          Text(
            'Exam',
            style: TextStyle(
              fontFamily: AppTypography.family,
              fontSize: 11,
              color: sub,
            ),
          ),
          Opacity(
            opacity: textOpacity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                'Today',
                style: TextStyle(
                  fontFamily: AppTypography.family,
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
