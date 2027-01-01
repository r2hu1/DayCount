import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/local_date.dart';

class ResetSheetResult {
  const ResetSheetResult({
    required this.resetDate,
    required this.note,
    this.resetTime,
  });

  final LocalDate resetDate;
  final String note;
  final TimeOfDay? resetTime;
}

class ResetSheet extends StatefulWidget {
  const ResetSheet({
    super.key,
    required this.title,
    this.currentStreakDays,
    this.initialDate,
    this.initialNote = '',
    this.isEditing = false,
  });

  final String title;
  final int? currentStreakDays;
  final LocalDate? initialDate;
  final String initialNote;
  final bool isEditing;

  static Future<ResetSheetResult?> show(
    BuildContext context, {
    required String title,
    int? currentStreakDays,
    LocalDate? initialDate,
    String initialNote = '',
    bool isEditing = false,
  }) {
    return showModalBottomSheet<ResetSheetResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: context.dc.canvas,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
      builder: (_) => ResetSheet(
        title: title,
        currentStreakDays: currentStreakDays,
        initialDate: initialDate,
        initialNote: initialNote,
        isEditing: isEditing,
      ),
    );
  }

  @override
  State<ResetSheet> createState() => _ResetSheetState();
}

class _ResetSheetState extends State<ResetSheet> {
  late LocalDate _resetDate;
  late TimeOfDay _resetTime;
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _resetDate = widget.initialDate ?? LocalDate.fromDateTime(now);
    _resetTime = TimeOfDay.fromDateTime(now);
    _noteController = TextEditingController(text: widget.initialNote);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_resetDate.year, _resetDate.month, _resetDate.day),
      firstDate: DateTime(1970),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked != null) {
      setState(() => _resetDate = LocalDate.fromDateTime(picked));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _resetTime,
    );
    if (picked != null) {
      setState(() => _resetTime = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final dateStr = DateFormat('EEE, d MMM y').format(
      DateTime(_resetDate.year, _resetDate.month, _resetDate.day),
    );
    final timeStr = _resetTime.format(context);
    final streak = widget.currentStreakDays;
    final bodyText = streak == null
        ? 'Adjust the date or note for this entry.'
        : streak > 0
            ? 'Your $streak-day streak will be saved to history.'
            : 'Start fresh from now. You can log a note for later.';

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.screen,
        AppSpacing.sm,
        AppSpacing.screen,
        MediaQuery.paddingOf(context).bottom +
            MediaQuery.viewInsetsOf(context).bottom +
            AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: dc.track,
                borderRadius: AppRadii.pillRadius,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            widget.isEditing ? 'Edit reset entry' : 'Reset ${widget.title}?',
            style: AppTypography.titleBar(dc.ink),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            bodyText,
            style: AppTypography.body(dc.textSecondary),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'When did it happen?',
            style: AppTypography.caption(dc.textSecondary).copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: RefCard(
                  color: dc.card,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  onTap: _pickDate,
                  child: Row(
                    children: [
                      Icon(LucideIcons.calendar, size: 17, color: dc.ink),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          dateStr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleRow(dc.ink).copyWith(
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: RefCard(
                  color: dc.card,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  onTap: _pickTime,
                  child: Row(
                    children: [
                      Icon(LucideIcons.clock, size: 17, color: dc.ink),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          timeStr,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.titleRow(dc.ink).copyWith(
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          RefCard(
            color: dc.card,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: TextField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              style: AppTypography.body(dc.ink),
              decoration: InputDecoration(
                hintText: 'What happened?',
                hintStyle: AppTypography.body(dc.textSecondary),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryPillButton(
            label: widget.isEditing ? 'Save changes' : 'Reset',
            onPressed: () {
              Navigator.of(context).pop(
                ResetSheetResult(
                  resetDate: _resetDate,
                  resetTime: _resetTime,
                  note: _noteController.text.trim(),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          Center(
            child: PressableScale(
              onTap: () => Navigator.of(context).pop(),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                child: Text(
                  'Cancel',
                  style: AppTypography.button(dc.textSecondary).copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
