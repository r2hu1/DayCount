import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import 'preset_picker_slide.dart';
import 'widget_preview_mockup.dart';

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
        duration: AppMotion.standard,
        curve: AppMotion.easeOutCubic,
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
              // Back chevron left, centered progress dots, Skip right
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: _page > 0
                          ? CircleIconButton(
                              icon: LucideIcons.chevronLeft,
                              tooltip: 'Back',
                              size: 44,
                              iconSize: 22,
                              onTap: () => _goTo(_page - 1),
                            )
                          : null,
                    ),
                    const Spacer(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 5; i++)
                          AnimatedContainer(
                            duration: AppMotion.fast,
                            width: i == _page ? 18 : 6,
                            height: 6,
                            margin: EdgeInsetsDirectional.only(
                              end: i == 4 ? 0 : 6,
                            ),
                            decoration: BoxDecoration(
                              color: i <= _page ? dc.ink : dc.track,
                              borderRadius: AppRadii.pillRadius,
                            ),
                          ),
                      ],
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: PressableScale(
                          onTap: _page < 4 ? () => _goTo(4) : _skipAll,
                          child: Text(
                            'Skip',
                            style: AppTypography.tab(dc.textSecondary),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: PageView(
                  controller: _controller,
                  onPageChanged: (i) => setState(() => _page = i),
                  children: [
                    const _Slide1(),
                    const _Slide2(),
                    const _Slide3(),
                    const _Slide4(),
                    const PresetPickerSlide(),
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
                  child: PrimaryPillButton(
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
      padding: AppSpacing.screenHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Center(child: visual)),
          Text(
            headline,
            style: AppTypography.titleScreen(dc.ink).copyWith(fontSize: 36),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(body, style: AppTypography.body(dc.textSecondary)),
          const SizedBox(height: AppSpacing.xl),
        ],
      ),
    );
  }
}

class _Slide1 extends StatelessWidget {
  const _Slide1();

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return _SlideFrame(
      visual: SizedBox(
        width: 260,
        height: 210,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              right: 0,
              bottom: 0,
              child: Transform.rotate(
                angle: 0.06,
                child: RefCard(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('42', style: AppTypography.gridCount(dc.ink)),
                      const SizedBox(width: AppSpacing.xs),
                      Text(
                        'days since',
                        style: AppTypography.unitSmall(dc.textTertiary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              top: 12,
              child: RefCard(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text('14', style: AppTypography.displayXL(dc.ink)),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'days',
                      style: AppTypography.unitHero(dc.textTertiary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      headline: 'Every date that matters, in one place.',
      body: "Count down to what's coming, and keep track of how long it's been.",
    );
  }
}

class _Slide2 extends StatelessWidget {
  const _Slide2();

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return _SlideFrame(
      visual: HeroMeshContainer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Japan trip', style: AppTypography.titleHero(DayCountTokens.heroInk)),
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('14', style: AppTypography.heroCount(DayCountTokens.heroInk)),
                const SizedBox(width: AppSpacing.sm),
                Text('days', style: AppTypography.unitHero(DayCountTokens.heroSecondary)),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const TickProgressBar(progress: 0.62, tickCount: 24),
          ],
        ),
      ),
      headline: 'See how soon it is.',
      body: 'Exams, trips, birthdays, weddings. Watch the days tick down.',
    );
  }
}

class _Slide3 extends StatelessWidget {
  const _Slide3();

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return _SlideFrame(
      visual: RefCard(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const RingProgress(progress: 0.46, size: 36),
                const SizedBox(width: AppSpacing.md),
                Text('Bike serviced', style: AppTypography.titleHero(dc.ink)),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('42', style: AppTypography.heroCount(dc.ink, sizeOverride: 48)),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  'days since',
                  style: AppTypography.unitHero(dc.textTertiary),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const SparklineChart(values: [30, 58, 45, 72, 42], height: 72),
          ],
        ),
      ),
      headline: "See how long it's been.",
      body:
          'A new job, a habit you quit, the last bike service. Reset anytime and keep the history.',
    );
  }
}

class _Slide4 extends StatelessWidget {
  const _Slide4();

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return LayoutBuilder(
      builder: (_, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.xl),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppSpacing.md),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 360),
                    child: const WidgetPreviewMockup(),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your dates, on your home screen',
                      style: TextStyle(
                        fontFamily: AppTypography.family,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.6,
                        height: 1.15,
                        color: dc.ink,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Add a widget for any countdown or streak. It updates itself at midnight, no need to open the app.',
                      style: AppTypography.body(dc.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
