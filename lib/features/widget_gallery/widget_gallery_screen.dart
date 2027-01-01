import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/tear_off_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';
import '../../core/widgets_bridge/widget_sync_service.dart';

class WidgetGalleryScreen extends ConsumerStatefulWidget {
  const WidgetGalleryScreen({super.key});

  @override
  ConsumerState<WidgetGalleryScreen> createState() =>
      _WidgetGalleryScreenState();
}

class _WidgetGalleryScreenState extends ConsumerState<WidgetGalleryScreen> {
  bool _pinSupported = false;
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetSyncService.isPinWidgetSupported().then((ok) {
      if (mounted) setState(() => _pinSupported = ok);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final events = (ref.watch(allEventsProvider).value ?? const [])
        .where((e) => !e.isArchived)
        .toList();
    final settings = ref.watch(appSettingsProvider);
    final now = DateTime.now();

    final top = events.isNotEmpty ? events.first : null;
    var title = 'Japan trip';
    var primary = '14';
    var unit = 'DAYS LEFT';
    var mode = EventMode.until;

    if (top != null) {
      final res = DateMathEngine.evaluate(
        now: now,
        mode: top.mode,
        sinceFlavor: top.sinceFlavor,
        targetDate: LocalDate.parse(top.targetDate),
        repeatFrequency: top.repeatFrequency,
        customRepeatInterval: top.customRepeatInterval,
        pastBehavior: top.pastBehavior,
        feb29Rule: settings.feb29Rule,
      );
      final fmt = DateMathEngine.formatCount(res, DisplayUnit.days);
      title = top.title;
      primary = fmt.primary;
      unit = fmt.unitLabel;
      mode = res.effectiveMode;
    }

    final sizeLabels = const ['Small', 'Wide', 'Large'];

    return Scaffold(
      appBar: AppBar(
        title: Text('Widgets', style: AppTypography.headlineLarge(dc.ink)),
        titleSpacing: 0,
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.screen,
          AppSpacing.md,
          AppSpacing.screen,
          AppSpacing.xxxl,
        ),
        children: [
          Text(
            'Every size is free and updates automatically at midnight.',
            style: AppTypography.bodyLarge(dc.inkSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            height: 220,
            child: PageView(
              onPageChanged: (i) => setState(() => _pageIndex = i),
              children: [
                // Small (2x2)
                Center(
                  child: Container(
                    width: 172,
                    height: 172,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: dc.surfaceAlt,
                      borderRadius: AppRadii.widgetRadius,
                      border: Border.all(color: dc.hairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodyMedium(dc.ink),
                        ),
                        const Spacer(),
                        Text(
                          primary,
                          style: AppTypography.gridCount(dc.ink),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        DirectionUnitLabel(mode: mode, label: unit),
                      ],
                    ),
                  ),
                ),
                // Wide (4x2)
                Center(
                  child: Container(
                    width: double.infinity,
                    height: 148,
                    padding: const EdgeInsets.all(AppSpacing.screen),
                    decoration: BoxDecoration(
                      color: dc.surfaceAlt,
                      borderRadius: AppRadii.widgetRadius,
                      border: Border.all(color: dc.hairline),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleMedium(dc.ink),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              DirectionUnitLabel(mode: mode, label: unit),
                            ],
                          ),
                        ),
                        Text(
                          primary,
                          style: AppTypography.heroCount(dc.ink),
                        ),
                      ],
                    ),
                  ),
                ),
                // Large (4x4)
                Center(
                  child: Container(
                    width: 240,
                    height: 210,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: dc.surfaceAlt,
                      borderRadius: AppRadii.widgetRadius,
                      border: Border.all(color: dc.hairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DAYCOUNT',
                          style: AppTypography.labelCaps(dc.inkSecondary),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        const HairlineDivider(),
                        const SizedBox(height: AppSpacing.sm),
                        _PreviewListRow(title: title, count: primary),
                        const HairlineDivider(),
                        const _PreviewListRow(title: 'Bike serviced', count: '42'),
                        const HairlineDivider(),
                        const _PreviewListRow(title: 'Final exam', count: '30'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: Text(
              sizeLabels[_pageIndex],
              style: AppTypography.caption(dc.inkSecondary),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (_pinSupported) ...[
            PrimaryInkButton(
              label: 'Add to home screen',
              onPressed: () async => WidgetSyncService.requestPinWidget(),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
          const HairlineDivider(),
          const _StepRow(
            number: '1',
            text: 'Long-press an empty space on your home screen.',
          ),
          const HairlineDivider(),
          const _StepRow(
            number: '2',
            text: 'Tap Widgets and find DayCount.',
          ),
          const HairlineDivider(),
          const _StepRow(
            number: '3',
            text: 'Drag a widget onto your screen and resize to fit.',
          ),
          const HairlineDivider(),
        ],
      ),
    );
  }
}

class _PreviewListRow extends StatelessWidget {
  const _PreviewListRow({required this.title, required this.count});
  final String title;
  final String count;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.bodyMedium(dc.ink),
            ),
          ),
          Text(count, style: AppTypography.titleMedium(dc.ink)),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.number, required this.text});
  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Row(
        children: [
          SizedBox(
            width: 28,
            child: Text(
              number,
              style: AppTypography.labelLarge(dc.inkSecondary),
            ),
          ),
          Expanded(
            child: Text(text, style: AppTypography.bodyLarge(dc.ink)),
          ),
        ],
      ),
    );
  }
}
