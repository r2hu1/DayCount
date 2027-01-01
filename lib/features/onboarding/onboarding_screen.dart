import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/tear_off_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../../core/models/presets.dart';
import '../event_editor/add_edit_event_sheet.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.initialPage = 0});

  final int initialPage;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _controller;
  late int _page;

  @override
  void initState() {
    super.initState();
    _page = widget.initialPage;
    _controller = PageController(initialPage: widget.initialPage);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _controller.jumpToPage(index);
    } else {
      _controller.animateToPage(
        index,
        duration: AppMotion.emphasized,
        curve: AppMotion.emphasizedCurve,
      );
    }
  }

  Future<void> _skipAll() async {
    await ref
        .read(dayCountActionsProvider)
        .setSetting('onboardingCompleted', 'true');
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;

    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _page > 0) _goTo(_page - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              // Progress indicator: 5 short horizontal rules (24×3 dp)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screen,
                  AppSpacing.md,
                  AppSpacing.screen,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < 5; i++)
                      Container(
                        width: 24,
                        height: 3,
                        margin: const EdgeInsetsDirectional.only(
                          end: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: i <= _page ? dc.ink : dc.hairline,
                          borderRadius: BorderRadius.circular(AppRadii.mark),
                        ),
                      ),
                    const Spacer(),
                    if (_page < 4)
                      TextButton(
                        onPressed: () => _goTo(4),
                        child: Text(
                          'Skip',
                          style: AppTypography.labelLarge(dc.inkSecondary),
                        ),
                      )
                    else
                      const SizedBox(height: 48),
                  ],
                ),
              ),

              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    const _Slide1StackedSheets(),
                    const _Slide2DaysUntil(),
                    const _Slide3DaysSince(),
                    const _Slide4HomeWidgets(),
                    _Slide5PickFirstDate(
                      onPickPreset: (preset) {
                        AddEditEventSheet.show(
                          context,
                          initialPreset: preset,
                          isOnboarding: true,
                        );
                      },
                      onSkipForNow: _skipAll,
                    ),
                  ],
                ),
              ),

              if (_page < 4)
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.screen,
                    AppSpacing.md,
                    AppSpacing.screen,
                    AppSpacing.xl,
                  ),
                  child: PrimaryInkButton(
                    label: 'Continue',
                    onPressed: () => _goTo(_page + 1),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideFrame extends StatelessWidget {
  const _SlideFrame({
    required this.visual,
    required this.headline,
    required this.body,
  });

  final Widget visual;
  final String headline;
  final String body;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screen,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Center(child: visual),
          ),
          Text(headline, style: AppTypography.headlineLarge(dc.ink)),
          const SizedBox(height: AppSpacing.md),
          Text(body, style: AppTypography.bodyLarge(dc.inkSecondary)),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

/// Screen 1: three stacked "day sheets" with perforated tops: 14, 42, 3.
class _Slide1StackedSheets extends StatelessWidget {
  const _Slide1StackedSheets();

  @override
  Widget build(BuildContext context) {
    return const _SlideFrame(
      visual: SizedBox(
        width: 268,
        height: 236,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 0,
              top: 12,
              child: _MiniDaySheet(number: '3', label: 'DAYS LEFT', mode: EventMode.until, angle: -0.08),
            ),
            Positioned(
              right: 0,
              bottom: 10,
              child: _MiniDaySheet(number: '42', label: 'DAYS SINCE', mode: EventMode.since, angle: 0.06),
            ),
            Positioned(
              child: _MiniDaySheet(number: '14', label: 'DAYS LEFT', mode: EventMode.until, angle: 0),
            ),
          ],
        ),
      ),
      headline: 'Every date that matters, in one place.',
      body: "Count down to what's coming, and keep track of how long it's been.",
    );
  }
}

class _MiniDaySheet extends StatelessWidget {
  const _MiniDaySheet({
    required this.number,
    required this.label,
    required this.mode,
    required this.angle,
  });

  final String number;
  final String label;
  final EventMode mode;
  final double angle;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: 158,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: dc.surface,
          borderRadius: AppRadii.heroRadius,
          border: Border.all(color: dc.hairline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PerforatedEdge(color: dc.hairline, height: 8),
            const SizedBox(height: AppSpacing.md),
            Text(number, style: AppTypography.heroCount(dc.ink)),
            const SizedBox(height: AppSpacing.xs),
            DirectionUnitLabel(mode: mode, label: label),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }
}

/// Screen 2: single day sheet with 14 rolling down to 13 to 12.
class _Slide2DaysUntil extends StatefulWidget {
  const _Slide2DaysUntil();

  @override
  State<_Slide2DaysUntil> createState() => _Slide2DaysUntilState();
}

class _Slide2DaysUntilState extends State<_Slide2DaysUntil> {
  static const _sequence = ['14', '13', '12'];
  int _idx = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 1400), (_) {
      if (mounted) setState(() => _idx = (_idx + 1) % _sequence.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return _SlideFrame(
      visual: Container(
        width: 240,
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: dc.surfaceAlt,
          borderRadius: AppRadii.heroRadius,
          border: Border.all(color: dc.hairline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PerforatedEdge(color: dc.hairline),
            const SizedBox(height: AppSpacing.md),
            const DirectionUnitLabel(mode: EventMode.until, label: 'DAYS LEFT'),
            const SizedBox(height: AppSpacing.md),
            RollingCountText(
              text: _sequence[_idx],
              style: AppTypography.displayCount(dc.ink, scale: 76),
            ),
            const SizedBox(height: AppSpacing.md),
            const HairlineDivider(),
            const SizedBox(height: AppSpacing.md),
            Text('Japan trip', style: AppTypography.titleMedium(dc.ink)),
          ],
        ),
      ),
      headline: 'See how soon it is.',
      body: 'Exams, trips, birthdays, weddings. Watch the days tick down.',
    );
  }
}

/// Screen 3: day sheet 42 + hairline reset-history preview.
class _Slide3DaysSince extends StatelessWidget {
  const _Slide3DaysSince();

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return _SlideFrame(
      visual: Container(
        width: 260,
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: dc.surfaceAlt,
          borderRadius: AppRadii.heroRadius,
          border: Border.all(color: dc.hairline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PerforatedEdge(color: dc.hairline),
            const SizedBox(height: AppSpacing.md),
            const DirectionUnitLabel(
              mode: EventMode.since,
              label: 'DAYS SINCE',
            ),
            const SizedBox(height: AppSpacing.xs),
            Text('42', style: AppTypography.heroCount(dc.ink)),
            const SizedBox(height: AppSpacing.xs),
            Text('Bike serviced', style: AppTypography.titleMedium(dc.ink)),
            const SizedBox(height: AppSpacing.md),
            const HairlineDivider(),
            _HistoryLine(date: '20 Nov', note: 'Oil change · 12,400 km'),
            const HairlineDivider(),
            _HistoryLine(date: '18 Aug', note: 'Brake pads & chain'),
          ],
        ),
      ),
      headline: "See how long it's been.",
      body:
          'A new job, a habit you quit, the last bike service. Reset anytime and keep the history.',
    );
  }
}

class _HistoryLine extends StatelessWidget {
  const _HistoryLine({required this.date, required this.note});
  final String date;
  final String note;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: Text(date, style: AppTypography.caption(dc.inkSecondary)),
          ),
          Expanded(
            child: Text(
              note,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.caption(dc.ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// Screen 4: drawn phone outline with small and wide Tear-off widgets.
class _Slide4HomeWidgets extends StatelessWidget {
  const _Slide4HomeWidgets();

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return _SlideFrame(
      visual: Container(
        width: 210,
        height: 290,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: dc.surface,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: dc.ink, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: dc.hairline,
                  borderRadius: BorderRadius.circular(AppRadii.mark),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            // Wide widget
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: dc.surfaceAlt,
                borderRadius: AppRadii.tileRadius,
                border: Border.all(color: dc.hairline),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Japan trip',
                      style: AppTypography.caption(dc.ink),
                    ),
                  ),
                  Text('14', style: AppTypography.rowCount(dc.ink, sizeOverride: 28)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            // Small widget
            Container(
              width: 92,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: dc.surfaceAlt,
                borderRadius: AppRadii.tileRadius,
                border: Border.all(color: dc.hairline),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('42', style: AppTypography.rowCount(dc.ink, sizeOverride: 28)),
                  const SizedBox(height: AppSpacing.xxs),
                  Text('SINCE', style: AppTypography.labelCaps(dc.sinceTone)),
                ],
              ),
            ),
          ],
        ),
      ),
      headline: 'Your dates, on your home screen.',
      body:
          'Add a free widget and see your countdowns without opening the app. Every widget is free.',
    );
  }
}

/// Screen 5: 2-column preset grid, Skip for now, and quiet footer caption.
class _Slide5PickFirstDate extends StatelessWidget {
  const _Slide5PickFirstDate({
    required this.onPickPreset,
    required this.onSkipForNow,
  });

  final ValueChanged<EventPreset> onPickPreset;
  final VoidCallback onSkipForNow;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final choices = [
      ('exam', 'Exam'),
      ('trip', 'Trip'),
      ('birthday', 'Birthday'),
      ('anniversary', 'Anniversary'),
      ('job_started', 'New job'),
      ('quit_habit', 'Quit habit'),
      ('bike_service', 'Bike service'),
      ('custom', 'Something else'),
    ];

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screen,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.md),
          Text(
            'What do you want to count?',
            style: AppTypography.headlineLarge(dc.ink),
          ),
          const SizedBox(height: AppSpacing.xl),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: 2.2,
              ),
              itemCount: choices.length,
              itemBuilder: (_, idx) {
                final (id, label) = choices[idx];
                final preset = kEventPresets.firstWhere((p) => p.id == id);
                return Material(
                  color: dc.surfaceAlt,
                  borderRadius: AppRadii.tileRadius,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onPickPreset(preset),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.lg,
                      ),
                      child: Row(
                        children: [
                          AppIcon(preset.icon, size: 20, color: dc.ink),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyLarge(dc.ink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Center(
            child: TextButton(
              onPressed: onSkipForNow,
              child: Text(
                'Skip for now',
                style: AppTypography.labelLarge(dc.inkSecondary),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: Text(
              'Free forever · Offline · No account',
              style: AppTypography.caption(dc.inkTertiary),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}
