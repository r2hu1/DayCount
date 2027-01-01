import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/tear_off_components.dart';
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
      showDragHandle: true,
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
    final dateStr = DateFormat('EEEE, d MMMM y').format(
      DateTime(_resetDate.year, _resetDate.month, _resetDate.day),
    );

    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        AppSpacing.screen,
        AppSpacing.xs,
        AppSpacing.screen,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.isEditing ? 'Edit reset entry' : 'Reset ${widget.title}',
            style: AppTypography.headlineSmall(dc.ink),
          ),
          const SizedBox(height: AppSpacing.lg),
          const HairlineDivider(),
          InkWell(
            onTap: _pickDate,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Row(
                children: [
                  Icon(LucideIcons.calendar, size: 20, color: dc.ink),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      dateStr,
                      style: AppTypography.titleMedium(dc.ink),
                    ),
                  ),
                  Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: dc.inkSecondary,
                  ),
                ],
              ),
            ),
          ),
          const HairlineDivider(),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _noteController,
            textCapitalization: TextCapitalization.sentences,
            maxLines: 2,
            style: AppTypography.bodyLarge(dc.ink),
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'e.g. Changed synthetic oil at 12,400 km',
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          PrimaryInkButton(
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
