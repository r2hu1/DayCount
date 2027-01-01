import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/database/app_database.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';

class CategoryManagerScreen extends ConsumerWidget {
  const CategoryManagerScreen({super.key});

  Future<void> _addOrEdit(
    BuildContext context,
    WidgetRef ref, {
    EventCategory? existing,
  }) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final dc = context.dc;
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          existing == null ? 'New category' : 'Edit category',
          style: AppTypography.titleBar(dc.ink),
        ),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          style: AppTypography.body(dc.ink),
          decoration: const InputDecoration(hintText: 'Category name'),
        ),
        actions: [
          PressableScale(
            onTap: () => Navigator.of(ctx).pop(false),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text('Cancel', style: AppTypography.button(dc.textSecondary)),
            ),
          ),
          PressableScale(
            onTap: () => Navigator.of(ctx).pop(true),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text('Save', style: AppTypography.button(dc.ink)),
            ),
          ),
        ],
      ),
    );
    if (saved == true && nameCtrl.text.trim().isNotEmpty) {
      await ref.read(databaseProvider).upsertCategory(
            EventCategoriesCompanion.insert(
              id: existing?.id ?? kUuid.v4(),
              name: nameCtrl.text.trim(),
              colorKey: existing?.colorKey ?? 'blue',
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
      body: Column(
        children: [
          RefTopBar(
            leading: CircleIconButton(
              icon: LucideIcons.chevronLeft,
              onTap: () => Navigator.of(context).pop(),
            ),
            title: 'Categories',
            trailing: CircleIconButton(
              icon: LucideIcons.plus,
              onTap: () => _addOrEdit(context, ref),
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: AppSpacing.screenHorizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, idx) {
                final c = categories[idx];
                final count = events.where((e) => e.categoryId == c.id).length;
                return RefCard(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  onTap: () => _addOrEdit(context, ref, existing: c),
                  child: Row(
                    children: [
                      Builder(
                        builder: (_) {
                          final bg = DayCountTokens.iconSwatches[
                              (idx + 1) % (DayCountTokens.iconSwatches.length - 1)].color;
                          return PastelAvatar(
                            size: 40,
                            color: bg,
                            child: AppIcon(
                              c.icon,
                              size: 18,
                              color: DayCountTokens.iconFgForBg(bg),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(c.name, style: AppTypography.titleRow(dc.ink)),
                      ),
                      Text(
                        '$count',
                        style: AppTypography.caption(dc.textSecondary),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      CircleIconButton(
                        icon: LucideIcons.trash2,
                        size: 36,
                        iconSize: 16,
                        color: dc.textSecondary,
                        onTap: () =>
                            ref.read(databaseProvider).deleteCategory(c.id),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
