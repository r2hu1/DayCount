import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';

class RecentlyDeletedScreen extends ConsumerWidget {
  const RecentlyDeletedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dc = context.dc;
    final deletedAsync = ref.watch(deletedEventsProvider);
    final actions = ref.read(dayCountActionsProvider);

    return Scaffold(
      body: Column(
        children: [
          RefTopBar(
            leading: CircleIconButton(
              icon: LucideIcons.chevronLeft,
              onTap: () => Navigator.of(context).pop(),
            ),
            title: 'Recently deleted',
          ),
          Expanded(
            child: deletedAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (items) {
                if (items.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.screen),
                    child: Text(
                      'Nothing in trash. Deleted dates are kept for 30 days.',
                      style: AppTypography.body(dc.textSecondary),
                    ),
                  );
                }
                final nowMs = DateTime.now().millisecondsSinceEpoch;
                return ListView.separated(
                  padding: AppSpacing.screenHorizontal,
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, idx) {
                    final e = items[idx];
                    final daysLeft = e.deletedAt == null
                        ? 30
                        : (30 -
                                ((nowMs - e.deletedAt!) /
                                        const Duration(days: 1).inMilliseconds)
                                    .floor())
                            .clamp(1, 30);
                    return RefCard(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.title,
                                  style: AppTypography.titleRow(dc.ink),
                                ),
                                Text(
                                  'Deletes in $daysLeft days',
                                  style: AppTypography.caption(
                                    dc.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PressableScale(
                            onTap: () => actions.restoreEvent(e.id),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              child: Text(
                                'Restore',
                                style: AppTypography.button(dc.ink),
                              ),
                            ),
                          ),
                          CircleIconButton(
                            icon: LucideIcons.trash2,
                            size: 36,
                            iconSize: 16,
                            color: dc.destructive,
                            onTap: () => actions.permanentlyDeleteEvent(e.id),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
