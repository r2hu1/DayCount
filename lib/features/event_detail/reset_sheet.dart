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
  });

  final LocalDate resetDate;
  final String note;
}

class ResetSheet extends StatefulWidget {
  const ResetSheet({
    super.key,
    required this.title,
    this.initialDate,
    this.initialNote = '',
    this.isEditing = false,
  });

  final String title;
  final LocalDate? initialDate;
  final String initialNote;
  final bool isEditing;

  static Future<ResetSheetResult?> show(
    BuildContext context, {
    required String title,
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
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _resetDate = widget.initialDate ?? LocalDate.fromDateTime(DateTime.now());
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

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final dateStr = DateFormat('EEE · d MMM y').format(
      DateTime(_resetDate.year, _resetDate.month, _resetDate.day),
    );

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
            widget.isEditing ? 'Edit reset entry' : 'Reset ${widget.title}',
            style: AppTypography.titleBar(dc.ink),
          ),
          const SizedBox(height: AppSpacing.lg),
          RefCard(
            color: dc.card,
            onTap: _pickDate,
            child: Row(
              children: [
                Icon(LucideIcons.calendar, size: 18, color: dc.ink),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(dateStr, style: AppTypography.titleRow(dc.ink)),
                ),
                Icon(
                  LucideIcons.chevronRight,
                  size: 18,
                  color: dc.textSecondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          RefCard(
            color: dc.card,
            child: TextField(
              controller: _noteController,
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              style: AppTypography.body(dc.ink),
              decoration: const InputDecoration(
                hintText: 'Add a note (optional)',
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryPillButton(
            label: widget.isEditing ? 'Save changes' : 'Reset counter',
            onPressed: () {
              Navigator.of(context).pop(
                ResetSheetResult(
                  resetDate: _resetDate,
                  note: _noteController.text.trim(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
