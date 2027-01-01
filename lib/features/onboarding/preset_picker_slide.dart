import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/database/app_database.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';
import '../../core/models/presets.dart';
import '../event_editor/add_edit_event_sheet.dart';

class _PickerOption {
  const _PickerOption({
    required this.id,
    required this.presetId,
    required this.label,
    required this.example,
    required this.icon,
    required this.pastel,
    required this.mode,
    required this.semanticsMode,
    required this.colorKey,
  });

  final String id;
  final String presetId;
  final String label;
  final String example;
  final IconData icon;
  final Color pastel;
  final EventMode mode;
  final String semanticsMode;
  final String colorKey;
}

const _kUntilOptions = <_PickerOption>[
  _PickerOption(
    id: 'exam',
    presetId: 'exam',
    label: 'Exam',
    example: 'in 42 days',
    icon: LucideIcons.graduationCap,
    pastel: Color(0xFFC3E9DE),
    mode: EventMode.until,
    semanticsMode: 'counting down',
    colorKey: 'mint',
  ),
  _PickerOption(
    id: 'trip',
    presetId: 'trip',
    label: 'Trip',
    example: 'in 14 days',
    icon: LucideIcons.plane,
    pastel: Color(0xFFD3DFF9),
    mode: EventMode.until,
    semanticsMode: 'counting down',
    colorKey: 'lavender',
  ),
  _PickerOption(
    id: 'birthday',
    presetId: 'birthday',
    label: 'Birthday',
    example: 'in 68 days',
    icon: LucideIcons.cake,
    pastel: Color(0xFFF2EDBC),
    mode: EventMode.until,
    semanticsMode: 'counting down',
    colorKey: 'yellow',
  ),
  _PickerOption(
    id: 'anniversary',
    presetId: 'anniversary',
    label: 'Anniversary',
    example: 'in 90 days',
    icon: LucideIcons.heart,
    pastel: Color(0xFFF6D5D0),
    mode: EventMode.until,
    semanticsMode: 'counting down',
    colorKey: 'blush',
  ),
];

const _kSinceOptions = <_PickerOption>[
  _PickerOption(
    id: 'job_started',
    presetId: 'job_started',
    label: 'New job',
    example: 'since Mar 2026',
    icon: LucideIcons.briefcase,
    pastel: Color(0xFFE3D7F7),
    mode: EventMode.since,
    semanticsMode: 'counting up',
    colorKey: 'lilac',
  ),
  _PickerOption(
    id: 'quit_habit',
    presetId: 'quit_habit',
    label: 'Quit a habit',
    example: 'since Jan 2027',
    icon: LucideIcons.sprout,
    pastel: Color(0xFFD9ECD2),
    mode: EventMode.since,
    semanticsMode: 'counting up',
    colorKey: 'sage',
  ),
  _PickerOption(
    id: 'bike_service',
    presetId: 'bike_service',
    label: 'Bike service',
    example: '42 days ago',
    icon: LucideIcons.wrench,
    pastel: Color(0xFFCFE6F0),
    mode: EventMode.since,
    semanticsMode: 'counting up',
    colorKey: 'mint',
  ),
  _PickerOption(
    id: 'started',
    presetId: 'custom',
    label: 'Started',
    example: 'since Nov 2026',
    icon: LucideIcons.flag,
    pastel: Color(0xFFDCE7E2),
    mode: EventMode.since,
    semanticsMode: 'counting up',
    colorKey: 'mint',
  ),
];

class PresetPickerSlide extends ConsumerStatefulWidget {
  const PresetPickerSlide({super.key});

  @override
  ConsumerState<PresetPickerSlide> createState() => _PresetPickerSlideState();
}

class _PresetPickerSlideState extends ConsumerState<PresetPickerSlide>
    with SingleTickerProviderStateMixin {
  final Set<String> _selectedIds = {};
  late final AnimationController _entryController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _entryController.value = 1.0;
    } else if (_entryController.status == AnimationStatus.dismissed) {
      _entryController.forward();
    }
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  void _toggle(String id) {
    HapticFeedback.lightImpact();
    setState(() {
      if (!_selectedIds.add(id)) _selectedIds.remove(id);
    });
  }

  Future<void> _continueWithSelected() async {
    if (_selectedIds.isEmpty || _saving) return;
    setState(() => _saving = true);

    final actions = ref.read(dayCountActionsProvider);
    final now = DateTime.now();
    final today = LocalDate.fromDateTime(now);
    final nowMs = now.millisecondsSinceEpoch;
    final allOpts = [..._kUntilOptions, ..._kSinceOptions];

    for (var i = 0; i < allOpts.length; i++) {
      final opt = allOpts[i];
      if (!_selectedIds.contains(opt.id)) continue;
      final preset = kEventPresets.firstWhere(
        (p) => p.id == opt.presetId,
        orElse: () => kEventPresets.last,
      );
      final targetDate = opt.id == 'started'
          ? today.addDays(-30)
          : today.addDays(preset.defaultDaysOffset);

      await actions.upsertEvent(
        DayEventsCompanion.insert(
          id: kUuid.v4(),
          title: opt.id == 'started' ? 'Started something' : preset.suggestedTitle.isEmpty ? opt.label : preset.suggestedTitle,
          mode: opt.mode,
          sinceFlavor: Value(preset.sinceFlavor),
          targetDate: targetDate.toIsoString(),
          startDate: Value(
            opt.mode == EventMode.until && targetDate > today
                ? today.toIsoString()
                : null,
          ),
          usualGapDays: Value(preset.usualGapDays),
          repeatFrequency: Value(preset.repeatFrequency),
          pastBehavior: Value(
            preset.repeatFrequency != RepeatFrequency.none
                ? PastBehavior.rollOver
                : PastBehavior.countUp,
          ),
          icon: preset.icon == 'calendar' && opt.id == 'started'
              ? 'flag'
              : preset.icon,
          colorKey: opt.colorKey,
          categoryId: Value(preset.categoryId),
          isPinned: Value(i == 0 || _selectedIds.length == 1),
          createdAt: nowMs + i,
          updatedAt: nowMs + i,
        ),
      );
    }

    await actions.setSetting('onboardingCompleted', 'true');
  }

  Widget _buildAnimatedTile(int index, _PickerOption opt) {
    final dc = context.dc;
    final selected = _selectedIds.contains(opt.id);
    final begin = (index * 0.06).clamp(0.0, 0.5);
    final end = (begin + 0.48).clamp(0.1, 1.0);

    return AnimatedBuilder(
      animation: _entryController,
      builder: (_, child) {
        final t = Curves.easeOut.transform(
          ((_entryController.value - begin) / (end - begin)).clamp(0.0, 1.0),
        );
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - t)),
            child: child,
          ),
        );
      },
      child: Semantics(
        button: true,
        selected: selected,
        label:
            '${opt.label}, ${opt.semanticsMode}, ${selected ? "selected" : "not selected"}',
        excludeSemantics: true,
        child: PressableScale(
          pressedScale: 0.97,
          onTap: () => _toggle(opt.id),
          child: AnimatedContainer(
            duration: AppMotion.fast,
            curve: AppMotion.easeOut,
            constraints: const BoxConstraints(minHeight: 76),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: selected ? dc.black : dc.card,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: opt.pastel,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        opt.icon,
                        size: 20,
                        color: const Color(0xFF0A0A0A),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            opt.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTypography.family,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: selected ? dc.onBlack : dc.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            opt.example,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTypography.family,
                              fontSize: 12,
                              color: selected
                                  ? dc.onBlack.withValues(alpha: 0.6)
                                  : dc.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (selected)
                  PositionedDirectional(
                    top: -4,
                    end: -4,
                    child: Container(
                      width: 18,
                      height: 18,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: dc.onBlack,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        LucideIcons.check,
                        size: 11,
                        color: dc.black,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGrid(List<_PickerOption> options, int baseIndex, bool singleCol) {
    if (singleCol) {
      return Column(
        children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            _buildAnimatedTile(baseIndex + i, options[i]),
          ],
        ],
      );
    }
    return Column(
      children: [
        for (var i = 0; i < options.length; i += 2) ...[
          if (i > 0) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _buildAnimatedTile(baseIndex + i, options[i])),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < options.length
                      ? _buildAnimatedTile(baseIndex + i + 1, options[i + 1])
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final count = _selectedIds.length;
    final buttonLabel = count == 0
        ? 'Choose at least one'
        : 'Continue with $count';
    final width = MediaQuery.sizeOf(context).width;
    final singleCol = width < 360;

    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsetsDirectional.fromSTEB(
            AppSpacing.screen,
            AppSpacing.md,
            AppSpacing.screen,
            MediaQuery.paddingOf(context).bottom + 104,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'What do you want to count?',
                maxLines: 2,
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
                'Pick one or more. You can add anything later.',
                style: AppTypography.body(dc.textSecondary),
              ),
              const SizedBox(height: AppSpacing.xl),

              Text(
                'Counting down to',
                style: TextStyle(
                  fontFamily: AppTypography.family,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: dc.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              _buildGrid(_kUntilOptions, 0, singleCol),

              const SizedBox(height: AppSpacing.screen),
              Text(
                'Counting up since',
                style: TextStyle(
                  fontFamily: AppTypography.family,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: dc.textSecondary,
                ),
              ),
              const SizedBox(height: 10),
              _buildGrid(_kSinceOptions, 4, singleCol),

              const SizedBox(height: AppSpacing.lg),
              // Full-width "Custom date" row
              PressableScale(
                pressedScale: 0.97,
                onTap: () {
                  AddEditEventSheet.show(context, isOnboarding: true);
                },
                child: Container(
                  height: 56,
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 14,
                  ),
                  decoration: BoxDecoration(
                    color: dc.card,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: dc.card,
                          shape: BoxShape.circle,
                          border: Border.all(color: dc.hairline),
                        ),
                        child: Icon(
                          LucideIcons.calendarPlus,
                          size: 18,
                          color: dc.ink,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'Custom date',
                          style: AppTypography.titleGrid(dc.ink),
                        ),
                      ),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 18,
                        color: dc.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // Pinned bottom bar over 24dp canvas fade
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 24,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      dc.canvas.withValues(alpha: 0),
                      dc.canvas,
                    ],
                  ),
                ),
              ),
              Container(
                color: dc.canvas,
                padding: EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screen,
                  0,
                  AppSpacing.screen,
                  MediaQuery.paddingOf(context).bottom + 16,
                ),
                child: Opacity(
                  opacity: count == 0 ? 0.35 : 1.0,
                  child: PressableScale(
                    pressedScale: 0.97,
                    onTap: count == 0 ? null : _continueWithSelected,
                    child: Container(
                      height: 52,
                      width: double.infinity,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: dc.black,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Text(
                        buttonLabel,
                        style: TextStyle(
                          fontFamily: AppTypography.family,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: dc.onBlack,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
