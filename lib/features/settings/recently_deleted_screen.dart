import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design_system/tear_off_components.dart';
import '../../core/design_system/tokens.dart';

class RecentlyDeletedScreen extends ConsumerWidget {
  const RecentlyDeletedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dc = context.dc;
    final deletedAsync = ref.watch(deletedEventsProvider);
    final actions = ref.read(dayCountActionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Recently deleted',
          style: AppTypography.headlineLarge(dc.ink),
        ),
        titleSpacing: 0,
      ),
      body: deletedAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err')),
        data: (items) {
          if (items.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: Text(
                'Nothing in trash. Deleted dates are kept for 30 days.',
                style: AppTypography.bodyMedium(dc.inkSecondary),
              ),
            );
          }
          final nowMs = DateTime.now().millisecondsSinceEpoch;
          return ListView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.screen,
              vertical: AppSpacing.md,
            ),
            children: [
              const HairlineDivider(),
              for (final e in items) ...[
                Builder(
                  builder: (_) {
                    final daysLeft = e.deletedAt == null
                        ? 30
                        : (30 -
                                ((nowMs - e.deletedAt!) /
                                        const Duration(days: 1).inMilliseconds)
                                    .floor())
                            .clamp(1, 30);
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.lg,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.title,
                                  style: AppTypography.titleMedium(dc.ink),
                                ),
                                Text(
                                  'Deletes in $daysLeft days',
                                  style: AppTypography.bodyMedium(
                                    dc.inkSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: () => actions.restoreEvent(e.id),
                            child: const Text('Restore'),
                          ),
                          IconButton(
                            tooltip: 'Delete forever',
                            icon: Icon(
                              LucideIcons.trash2,
                              size: 18,
                              color: dc.error,
                            ),
                            onPressed: () =>
                                actions.permanentlyDeleteEvent(e.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const HairlineDivider(),
              ],
            ],
          );
        },
      ),
    );
  }
}
