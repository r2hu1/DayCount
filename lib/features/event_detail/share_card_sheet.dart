import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/app_database.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';

enum ShareAspect {
  story(9 / 16, '9:16'),
  square(1.0, '1:1'),
  wide(16 / 9, '16:9');

  const ShareAspect(this.ratio, this.label);
  final double ratio;
  final String label;
}

class ShareCardSheet extends StatefulWidget {
  const ShareCardSheet({
    super.key,
    required this.event,
    required this.result,
  });

  final DayEvent event;
  final EventCountResult result;

  static Future<void> show(
    BuildContext context, {
    required DayEvent event,
    required EventCountResult result,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: context.dc.canvas,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
      builder: (_) => ShareCardSheet(event: event, result: result),
    );
  }

  @override
  State<ShareCardSheet> createState() => _ShareCardSheetState();
}

class _ShareCardSheetState extends State<ShareCardSheet> {
  final _boundaryKey = GlobalKey();
  int _aspectIdx = 1;
  bool _showWatermark = true;
  bool _exporting = false;

  Future<void> _share() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary == null) return;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final dir = await getTemporaryDirectory();
      final file = File(
        '${dir.path}/daycount-${widget.event.id}-${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(byteData.buffer.asUint8List());
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: widget.event.title,
        ),
      );
    } catch (e) {
      if (mounted) showRefSnackbar(context, 'Could not export card: $e');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final aspect = ShareAspect.values[_aspectIdx];
    final formatted = DateMathEngine.formatCount(
      widget.result,
      widget.event.displayUnit,
    );
    final dateText = DateFormat('d MMM y').format(
      DateTime(
        widget.result.resolvedDate.year,
        widget.result.resolvedDate.month,
        widget.result.resolvedDate.day,
      ),
    );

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
          Text('Share card', style: AppTypography.titleBar(dc.ink)),
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 280),
            child: AspectRatio(
              aspectRatio: aspect.ratio,
              child: RepaintBoundary(
                key: _boundaryKey,
                child: HeroMeshContainer(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Spacer(),
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: AppIcon(
                          widget.event.icon,
                          size: 22,
                          color: DayCountTokens.heroInk,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        formatted.primary,
                        style: AppTypography.displayL(DayCountTokens.heroInk),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        formatted.unitLabel.toLowerCase(),
                        style: AppTypography.unitHero(DayCountTokens.heroSecondary),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        widget.event.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleHero(DayCountTokens.heroInk),
                      ),
                      Text(
                        dateText,
                        style: AppTypography.caption(DayCountTokens.heroSecondary),
                      ),
                      const Spacer(),
                      if (_showWatermark)
                        Text(
                          'DayCount',
                          style: AppTypography.caption(DayCountTokens.heroSecondary),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PillSegmentedFilter(
            labels: ShareAspect.values.map((a) => a.label).toList(),
            selectedIndex: _aspectIdx,
            onSelected: (i) => setState(() => _aspectIdx = i),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Text('Show DayCount mark', style: AppTypography.body(dc.ink)),
              const Spacer(),
              RefToggle(
                value: _showWatermark,
                onChanged: (v) => setState(() => _showWatermark = v),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryPillButton(
            label: _exporting ? 'Exporting…' : 'Share image',
            icon: LucideIcons.share,
            onPressed: _exporting ? null : _share,
          ),
        ],
      ),
    );
  }
}
