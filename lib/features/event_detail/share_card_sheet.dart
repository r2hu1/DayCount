import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/app_database.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/card_appearance.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';

enum ShareAspect {
  story(9 / 16, '9:16'),
  square(1.0, '1:1'),
  wide(16 / 9, '16:9');

  const ShareAspect(this.ratio, this.label);
  final double ratio;
  final String label;
}

class ShareCardSheet extends ConsumerStatefulWidget {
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
  ConsumerState<ShareCardSheet> createState() => _ShareCardSheetState();
}

class _ShareCardSheetState extends ConsumerState<ShareCardSheet> {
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
    final event = widget.event;
    final result = widget.result;

    final customApp = ref.watch(allCardAppearancesProvider)[event.id];
    final hasCustomGrad = customApp != null && !customApp.isNone;
    final useDarkSurface = hasCustomGrad && customApp.isDarkGradient;

    final ink = useDarkSurface
        ? const Color(0xFFF5F4F7)
        : DayCountTokens.heroInk;
    final sub = useDarkSurface
        ? const Color(0xFF9A9A9E)
        : (hasCustomGrad
            ? customApp.secondaryInk
            : DayCountTokens.heroSecondary);
    final iconBg = useDarkSurface
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.white.withValues(alpha: 0.85);
    final iconFg = ink;

    final isSince = event.mode == EventMode.since;
    final isToday = result.signedDaysDelta == 0;
    final isCompletedUntil = !isSince && result.signedDaysDelta < 0;

    final countStr = isToday
        ? 'Today'
        : NumberFormat.decimalPattern().format(result.absDays);
    final unitStr = isToday
        ? ''
        : isCompletedUntil
            ? (result.absDays == 1 ? 'day ago' : 'days ago')
            : (result.absDays == 1 ? 'day' : 'days');

    final resolvedDt = DateTime(
      result.resolvedDate.year,
      result.resolvedDate.month,
      result.resolvedDate.day,
    );
    final dateFormatted = DateFormat('EEE, d MMM y').format(resolvedDt);
    final dateText = isCompletedUntil
        ? 'Ended $dateFormatted'
        : isSince
            ? 'Since $dateFormatted'
            : 'On $dateFormatted';

    final cardInner = FittedBox(
      fit: BoxFit.scaleDown,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: AppIcon(event.icon, size: 22, color: iconFg),
            ),
            const SizedBox(height: 12),
            Text(
              countStr,
              style: AppTypography.displayL(ink).copyWith(height: 1.0),
            ),
            if (unitStr.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                unitStr,
                style: AppTypography.unitHero(sub),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              event.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.titleHero(ink),
            ),
            const SizedBox(height: 2),
            Text(
              dateText,
              textAlign: TextAlign.center,
              style: AppTypography.caption(sub),
            ),
            if (_showWatermark) ...[
              const SizedBox(height: 14),
              Text(
                'DayCount',
                style: AppTypography.caption(sub.withValues(alpha: 0.75)),
              ),
            ],
          ],
        ),
      ),
    );

    final shareCardWidget = hasCustomGrad
        ? Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: customApp.toGradient(),
              borderRadius: AppRadii.heroRadius,
            ),
            child: Center(child: cardInner),
          )
        : HeroMeshContainer(
            padding: const EdgeInsets.all(20),
            child: Center(child: cardInner),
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
                child: shareCardWidget,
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
