import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/database/app_database.dart';
import '../../core/design_system/daycount_theme.dart';
import '../../core/design_system/tear_off_components.dart';
import '../../core/design_system/tokens.dart';

class CategoryManagerScreen extends ConsumerWidget {
  const CategoryManagerScreen({super.key});

  Future<void> _addOrEdit(
    BuildContext context,
    WidgetRef ref, {
    EventCategory? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    var selectedColor = existing?.colorKey ?? 'ink';
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          final dc = ctx.dc;
          return AlertDialog(
            title: Text(existing == null ? 'New category' : 'Edit category'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  style: AppTypography.bodyLarge(dc.ink),
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    for (final p in kDayCountPalettes)
                      Expanded(
                        child: InkWell(
                          onTap: () =>
                              setDialogState(() => selectedColor = p.key),
                          child: Container(
                            height: 24,
                            margin: const EdgeInsetsDirectional.only(
                              end: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: p.resolve(dc.isDark),
                              borderRadius:
                                  BorderRadius.circular(AppRadii.mark),
                              border: p.key == selectedColor
                                  ? Border.all(color: dc.ink, width: 2)
                                  : null,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
    if (saved == true && nameCtrl.text.trim().isNotEmpty) {
      await ref.read(databaseProvider).upsertCategory(
            EventCategoriesCompanion.insert(
              id: existing?.id ?? kUuid.v4(),
              name: nameCtrl.text.trim(),
              colorKey: selectedColor,
              icon: existing?.icon ?? 'tag',
              sortOrder: Value(existing?.sortOrder ?? 99),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dc = context.dc;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final events = ref.watch(allEventsProvider).value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text('Categories', style: AppTypography.headlineLarge(dc.ink)),
        titleSpacing: 0,
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screen,
          vertical: AppSpacing.md,
        ),
        children: [
          const HairlineDivider(),
          for (final c in categories) ...[
            Builder(
              builder: (_) {
                final count = events.where((e) => e.categoryId == c.id).length;
                final markColor =
                    paletteForKey(c.colorKey).resolve(dc.isDark);
                return InkWell(
                  onTap: () => _addOrEdit(context, ref, existing: c),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.lg,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: markColor,
                            borderRadius: BorderRadius.circular(AppRadii.mark),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            c.name,
                            style: AppTypography.bodyLarge(dc.ink),
                          ),
                        ),
                        Text(
                          '$count',
                          style: AppTypography.bodyMedium(dc.inkSecondary),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: 'Delete category',
                          icon: Icon(
                            LucideIcons.trash2,
                            size: 18,
                            color: dc.inkSecondary,
                          ),
                          onPressed: () =>
                              ref.read(databaseProvider).deleteCategory(c.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const HairlineDivider(),
          ],
          InkWell(
            onTap: () => _addOrEdit(context, ref),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Row(
                children: [
                  Icon(LucideIcons.plus, size: 18, color: dc.ink),
                  const SizedBox(width: AppSpacing.md),
                  Text(
                    'New category',
                    style: AppTypography.labelLarge(dc.ink),
                  ),
                ],
              ),
            ),
          ),
          const HairlineDivider(),
        ],
      ),
    );
  }
}
