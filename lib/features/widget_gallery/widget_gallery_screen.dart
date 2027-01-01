import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/ref_components.dart';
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
    final top = events.isNotEmpty ? events.first : null;

    var title = 'Japan trip';
    var primary = '14';
    var unit = 'days';

    if (top != null) {
      final res = DateMathEngine.evaluate(
        now: DateTime.now(),
        mode: top.mode,
        sinceFlavor: top.sinceFlavor,
        targetDate: LocalDate.parse(top.targetDate),
        repeatFrequency: top.repeatFrequency,
        customRepeatInterval: top.customRepeatInterval,
        pastBehavior: top.pastBehavior,
        feb29Rule: settings.feb29Rule,
      );
      title = top.title;
      primary = '${res.absDays}';
      unit = res.effectiveMode == EventMode.until ? 'days' : 'days since';
    }

    const sizeLabels = ['Small', 'Wide', 'Large'];

    return Scaffold(
      body: Column(
        children: [
          RefTopBar(
            leading: CircleIconButton(
              icon: LucideIcons.chevronLeft,
              onTap: () => Navigator.of(context).pop(),
            ),
            title: 'Widgets',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.screen,
                AppSpacing.md,
                AppSpacing.screen,
                AppSpacing.xxxl,
              ),
              children: [
                Text(
                  'Every size is free and updates automatically at midnight.',
                  style: AppTypography.body(dc.textSecondary),
                ),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  height: 220,
                  child: PageView(
                    onPageChanged: (i) => setState(() => _pageIndex = i),
                    children: [
                      Center(
                        child: Container(
                          width: 172,
                          height: 172,
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: dc.card,
                            borderRadius: AppRadii.widgetRadius,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const RingProgress(progress: 0.65, size: 32),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.titleRow(dc.ink),
                              ),
                              const Spacer(),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    primary,
                                    style: AppTypography.numberL(dc.ink),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Text(
                                    unit,
                                    style: AppTypography.unitSmall(
                                      dc.textTertiary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      Center(
                        child: HeroMeshContainer(
                          child: SizedBox(
                            height: 108,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.titleCard(dc.ink),
                                  ),
                                ),
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      primary,
                                      style: AppTypography.displayM(dc.ink),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Text(
                                      unit,
                                      style: AppTypography.unitLarge(
                                        dc.heroUnitText,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Center(
                        child: Container(
                          width: 240,
                          height: 204,
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          decoration: BoxDecoration(
                            color: dc.card,
                            borderRadius: AppRadii.widgetRadius,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DayCount',
                                style: AppTypography.caption(dc.textSecondary),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              _PreviewRow(title: title, count: primary),
                              const RefHairline(),
                              const _PreviewRow(
                                title: 'Bike serviced',
                                count: '42',
                              ),
                              const RefHairline(),
                              const _PreviewRow(
                                title: 'Final exam',
                                count: '30',
                              ),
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
                    style: AppTypography.caption(dc.textSecondary),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                if (_pinSupported) ...[
                  PrimaryPillButton(
                    label: 'Add to home screen',
                    onPressed: () async => WidgetSyncService.requestPinWidget(),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                ],
                RefCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('1. Long-press an empty space on your home screen.',
                          style: AppTypography.body(dc.ink)),
                      const SizedBox(height: AppSpacing.sm),
                      Text('2. Tap Widgets and find DayCount.',
                          style: AppTypography.body(dc.ink)),
                      const SizedBox(height: AppSpacing.sm),
                      Text('3. Drag a widget onto your screen and resize.',
                          style: AppTypography.body(dc.ink)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.title, required this.count});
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
              style: AppTypography.body(dc.ink),
            ),
          ),
          Text(count, style: AppTypography.titleRow(dc.ink)),
        ],
      ),
    );
  }
}
