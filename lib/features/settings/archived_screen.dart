import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/database/app_database.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../event_detail/event_detail_screen.dart';

class ArchivedScreen extends ConsumerWidget {
  const ArchivedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dc = context.dc;
    final eventsAsync = ref.watch(allEventsProvider);
    final actions = ref.read(dayCountActionsProvider);

    return Scaffold(
      body: Column(
        children: [
          RefTopBar(
            leading: CircleIconButton(
              icon: LucideIcons.chevronLeft,
              onTap: () => Navigator.of(context).pop(),
            ),
            title: 'Archived',
          ),
          Expanded(
            child: eventsAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (err, _) => Center(child: Text('Error: $err')),
              data: (allEvents) {
                final items = allEvents.where((e) => e.isArchived).toList();
                if (items.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(AppSpacing.screen),
                    child: Text(
                      'No archived dates. Archive a date from its menu to hide it from Home without deleting it.',
                      style: AppTypography.body(dc.textSecondary),
                    ),
                  );
                }
                return ListView.separated(
                  padding: AppSpacing.screenHorizontal,
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, idx) {
                    final e = items[idx];
                    final rawBg = DayCountTokens.iconBgForKey(e.colorKey);
                    final iconBg = rawBg.toARGB32() == dc.card.toARGB32()
                        ? dc.cardMuted
                        : rawBg;
                    final iconFg = DayCountTokens.iconFgForBg(rawBg);

                    return RefCard(
                      padding: const EdgeInsetsDirectional.symmetric(
                        horizontal: AppSpacing.lg,
                        vertical: AppSpacing.md,
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => EventDetailScreen(eventId: e.id),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: iconBg,
                              shape: BoxShape.circle,
                            ),
                            child: AppIcon(e.icon, size: 18, color: iconFg),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  e.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.titleRow(dc.ink),
                                ),
                                Text(
                                  e.targetDate,
                                  style: AppTypography.caption(
                                    dc.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PressableScale(
                            haptic: true,
                            onTap: () => actions.updateEventFields(
                              e.id,
                              DayEventsCompanion(
                                isArchived: const Value(false),
                                updatedAt: Value(
                                  DateTime.now().millisecondsSinceEpoch,
                                ),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.sm),
                              child: Text(
                                'Unarchive',
                                style: AppTypography.button(dc.ink),
                              ),
                            ),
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
