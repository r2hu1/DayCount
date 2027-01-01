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
import '../../core/design_system/tear_off_components.dart';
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
      showDragHandle: true,
      builder: (_) => ShareCardSheet(event: event, result: result),
    );
  }

  @override
  State<ShareCardSheet> createState() => _ShareCardSheetState();
}

class _ShareCardSheetState extends State<ShareCardSheet> {
  final _boundaryKey = GlobalKey();
  ShareAspect _aspect = ShareAspect.square;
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not export card: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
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
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screen,
        AppSpacing.xs,
        AppSpacing.screen,
        AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              'Share as image',
              style: AppTypography.headlineSmall(dc.ink),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 300),
            child: AspectRatio(
              aspectRatio: _aspect.ratio,
              child: RepaintBoundary(
                key: _boundaryKey,
                child: Container(
                  decoration: BoxDecoration(
                    color: dc.surfaceAlt,
                    borderRadius: AppRadii.heroRadius,
                    border: Border.all(color: dc.hairline),
                  ),
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      PerforatedEdge(color: dc.hairline),
                      const Spacer(),
                      DirectionUnitLabel(
                        mode: widget.result.effectiveMode,
                        label: formatted.unitLabel,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        formatted.primary,
                        style: AppTypography.displayCount(
                          dc.ink,
                          scale: _aspect == ShareAspect.wide ? 56 : 72,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        widget.event.title,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.titleMedium(dc.ink),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        dateText,
                        style: AppTypography.bodyMedium(dc.inkSecondary),
                      ),
                      const Spacer(),
                      if (_showWatermark)
                        Text(
                          'DAYCOUNT',
                          style: AppTypography.labelCaps(dc.inkTertiary),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: [
              for (final a in ShareAspect.values) ...[
                InkWell(
                  onTap: () => setState(() => _aspect = a),
                  child: Column(
                    children: [
                      Text(
                        a.label,
                        style: AppTypography.labelLarge(
                          _aspect == a ? dc.ink : dc.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Container(
                        height: 2,
                        width: _aspect == a ? 24 : 0,
                        color: dc.accent,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.xl),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Show DayCount mark',
              style: AppTypography.bodyLarge(dc.ink),
            ),
            value: _showWatermark,
            onChanged: (v) => setState(() => _showWatermark = v),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryInkButton(
            label: _exporting ? 'Exporting…' : 'Share image',
            icon: LucideIcons.share,
            onPressed: _exporting ? null : _share,
          ),
        ],
      ),
    );
  }
}
