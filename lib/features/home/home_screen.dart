import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/database/app_database.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';
import '../../core/models/presets.dart';
import '../event_detail/event_detail_screen.dart';
import '../event_editor/add_edit_event_sheet.dart';
import '../settings/settings_screen.dart';
import '../widget_gallery/widget_gallery_screen.dart';
import 'event_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedTabIndex = 0;
  bool _searchOpen = false;
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<DayEvent> _filterAndSort(
    List<DayEvent> events,
    EventSortOrder sortOrder,
    List<EventCategory> categories,
  ) {
    final now = DateTime.now();
    final q = _query.trim().toLowerCase();
    final catNames = {for (final c in categories) c.id: c.name.toLowerCase()};
    final settings = ref.read(appSettingsProvider);

    final filtered = events.where((e) {
      if (e.isArchived) return false;
      if (_selectedTabIndex == 1 && e.mode != EventMode.until) return false;
      if (_selectedTabIndex == 2 && e.mode != EventMode.since) return false;
      if (_selectedTabIndex >= 3) {
        final catIdx = _selectedTabIndex - 3;
        if (catIdx < categories.length && e.categoryId != categories[catIdx].id) {
          return false;
        }
      }
      if (q.isNotEmpty) {
        final inTitle = e.title.toLowerCase().contains(q);
        final inNotes = e.notes.toLowerCase().contains(q);
        final inCat = (catNames[e.categoryId] ?? '').contains(q);
        if (!inTitle && !inNotes && !inCat) return false;
      }
      return true;
    }).toList();

    int deltaFor(DayEvent e) {
      final res = DateMathEngine.evaluate(
        now: now,
        mode: e.mode,
        sinceFlavor: e.sinceFlavor,
        targetDate: LocalDate.parse(e.targetDate),
        repeatFrequency: e.repeatFrequency,
        customRepeatInterval: e.customRepeatInterval,
        pastBehavior: e.pastBehavior,
        feb29Rule: settings.feb29Rule,
      );
      return res.signedDaysDelta;
    }

    filtered.sort((a, b) {
      switch (sortOrder) {
        case EventSortOrder.soonestFirst:
          return deltaFor(a).abs().compareTo(deltaFor(b).abs());
        case EventSortOrder.longestSince:
          return deltaFor(a).compareTo(deltaFor(b));
        case EventSortOrder.recentlyReset:
          return b.updatedAt.compareTo(a.updatedAt);
        case EventSortOrder.alphabetical:
          return a.title.toLowerCase().compareTo(b.title.toLowerCase());
        case EventSortOrder.custom:
          return a.sortOrder.compareTo(b.sortOrder);
      }
    });
    return filtered;
  }

  void _openDetail(DayEvent event) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EventDetailScreen(eventId: event.id)),
    );
  }

  Future<void> _showSortSheet(EventSortOrder current) async {
    final actions = ref.read(dayCountActionsProvider);
    final dc = context.dc;
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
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
              Text('Sort dates', style: AppTypography.titleBar(dc.ink)),
              const SizedBox(height: AppSpacing.md),
              for (final order in EventSortOrder.values) ...[
                PressableScale(
                  haptic: true,
                  onTap: () {
                    actions.setSetting('sortOrder', order.name);
                    Navigator.of(ctx).pop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            order.label,
                            style: AppTypography.titleRow(dc.ink),
                          ),
                        ),
                        if (order == current)
                          Icon(LucideIcons.check, size: 20, color: dc.ink),
                      ],
                    ),
                  ),
                ),
                const RefHairline(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showActionSheet(DayEvent event) async {
    final actions = ref.read(dayCountActionsProvider);
    final dc = context.dc;
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screen),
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
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: dc.cardMuted,
                      shape: BoxShape.circle,
                    ),
                    child: AppIcon(event.icon, size: 18, color: dc.ink),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      event.title,
                      style: AppTypography.titleCard(dc.ink),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const RefHairline(),
              _SheetAction(
                icon: LucideIcons.pin,
                label: event.isPinned ? 'Unpin' : 'Pin to top',
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await actions.updateEventFields(
                    event.id,
                    DayEventsCompanion(
                      isPinned: Value(!event.isPinned),
                      updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
                    ),
                  );
                },
              ),
              _SheetAction(
                icon: LucideIcons.pencil,
                label: 'Edit',
                onTap: () {
                  Navigator.of(ctx).pop();
                  AddEditEventSheet.show(context, existingEvent: event);
                },
              ),
              _SheetAction(
                icon: LucideIcons.archive,
                label: event.isArchived ? 'Unarchive' : 'Archive',
                onTap: () async {
                  Navigator.of(ctx).pop();
                  await actions.updateEventFields(
                    event.id,
                    DayEventsCompanion(
                      isArchived: Value(!event.isArchived),
                      updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
                    ),
                  );
                },
              ),
              _SheetAction(
                icon: LucideIcons.trash2,
                label: 'Delete',
                destructive: true,
                onTap: () async {
                  final navigator = Navigator.of(ctx);
                  navigator.pop();
                  await actions.softDeleteEvent(event.id);
                  if (!mounted) return;
                  showRefSnackbar(
                    context,
                    'Date deleted',
                    actionLabel: 'Undo',
                    onAction: () => actions.restoreEvent(event.id),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final settings = ref.watch(appSettingsProvider);
    final eventsAsync = ref.watch(allEventsProvider);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final allEvents = eventsAsync.value ?? const <DayEvent>[];
    final activeAll = allEvents.where((e) => !e.isArchived).toList();
    final usedCategoryIds = activeAll
        .map((e) => e.categoryId)
        .whereType<String>()
        .toSet();
    final visibleCategories =
        categories.where((c) => usedCategoryIds.contains(c.id)).toList();
    final upcomingCount =
        activeAll.where((e) => e.mode == EventMode.until).length;
    final sinceCount = activeAll.where((e) => e.mode == EventMode.since).length;

    final tabLabels = [
      'All',
      'Until',
      'Since',
      ...visibleCategories.map((c) => c.name),
    ];
    final safeTabIndex = _selectedTabIndex.clamp(0, tabLabels.length - 1);
    if (safeTabIndex != _selectedTabIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _selectedTabIndex = safeTabIndex);
      });
    }

    final items =
        _filterAndSort(allEvents, settings.sortOrder, visibleCategories);
    // Hero event: first pinned, or nearest upcoming Until event
    DayEvent? hero;
    if (items.isNotEmpty) {
      hero = items.firstWhere(
        (e) => e.isPinned,
        orElse: () => items.firstWhere(
          (e) => e.mode == EventMode.until,
          orElse: () => items.first,
        ),
      );
    }
    final rest =
        hero == null ? const <DayEvent>[] : items.where((e) => e.id != hero!.id).toList();

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final gridCols = textScale >= 1.6 ? 1 : 2;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Reference top row: user/settings left, plus right (no AppBar, no FAB!)
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md,
                MediaQuery.paddingOf(context).top + AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Row(
                children: [
                  CircleIconButton(
                    icon: LucideIcons.settings,
                    tooltip: 'Settings',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                  const Spacer(),
                  CircleIconButton(
                    icon: _searchOpen ? LucideIcons.x : LucideIcons.search,
                    tooltip: 'Search',
                    onTap: () {
                      setState(() {
                        _searchOpen = !_searchOpen;
                        if (!_searchOpen) {
                          _searchController.clear();
                          _query = '';
                        }
                      });
                    },
                  ),
                  CircleIconButton(
                    icon: LucideIcons.layoutGrid,
                    tooltip: 'Widgets',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const WidgetGalleryScreen(),
                      ),
                    ),
                  ),
                  CircleIconButton(
                    icon: LucideIcons.slidersHorizontal,
                    tooltip: 'Sort',
                    onTap: () => _showSortSheet(settings.sortOrder),
                  ),
                  CircleIconButton(
                    icon: LucideIcons.plus,
                    tooltip: 'New date',
                    onTap: () => AddEditEventSheet.show(context),
                  ),
                ],
              ),
            ),
          ),

          // Title & subtitle
          SliverToBoxAdapter(
            child: Padding(
              padding: AppSpacing.screenHorizontal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('DayCount', style: AppTypography.titleScreen(dc.ink)),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '$upcomingCount upcoming · $sinceCount since',
                    style: AppTypography.subtitle(dc.textSecondary),
                  ),
                ],
              ),
            ),
          ),

          if (_searchOpen)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screen,
                  AppSpacing.md,
                  AppSpacing.screen,
                  0,
                ),
                child: Container(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: dc.card,
                    borderRadius: AppRadii.pillRadius,
                  ),
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    style: AppTypography.body(dc.ink),
                    decoration: const InputDecoration(
                      hintText: 'Search dates, notes, categories',
                    ),
                    onChanged: (v) => setState(() => _query = v),
                  ),
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),

          // Text tabs (no underline, no chips)
          SliverToBoxAdapter(
            child: RefTextTabs(
              labels: tabLabels,
              selectedIndex: safeTabIndex,
              onSelected: (i) => setState(() => _selectedTabIndex = i),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.lg)),

          if (activeAll.isEmpty && eventsAsync.hasValue)
            SliverToBoxAdapter(
              child: Padding(
                padding: AppSpacing.screenHorizontal,
                child: _HomeEmptyState(
                  onAdd: () => AddEditEventSheet.show(context),
                  onPickPreset: (preset) =>
                      AddEditEventSheet.show(context, initialPreset: preset),
                ),
              ),
            )
          else if (items.isEmpty && _query.isNotEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No dates match "$_query".',
                      style: AppTypography.titleRow(dc.ink),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PressableScale(
                      onTap: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      child: Text(
                        'Clear search',
                        style: AppTypography.button(dc.ink),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            if (hero != null)
              SliverPadding(
                padding: AppSpacing.screenHorizontal,
                sliver: SliverToBoxAdapter(
                  child: EventCard(
                    event: hero,
                    settings: settings,
                    isHero: true,
                    onTap: () => _openDetail(hero!),
                    onLongPress: () => _showActionSheet(hero!),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
            if (settings.isGridLayout)
              SliverPadding(
                padding: AppSpacing.screenHorizontal,
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridCols,
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    childAspectRatio: 0.95,
                  ),
                  itemCount: rest.length,
                  itemBuilder: (_, idx) {
                    final e = rest[idx];
                    return EventCard(
                      event: e,
                      settings: settings,
                      isCompactGrid: true,
                      onTap: () => _openDetail(e),
                      onLongPress: () => _showActionSheet(e),
                    );
                  },
                ),
              )
            else
              SliverPadding(
                padding: AppSpacing.screenHorizontal,
                sliver: SliverList.separated(
                  itemCount: rest.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (_, idx) {
                    final e = rest[idx];
                    return EventCard(
                      event: e,
                      settings: settings,
                      isCompactGrid: false,
                      onTap: () => _openDetail(e),
                      onLongPress: () => _showActionSheet(e),
                    );
                  },
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxxl)),
          ],
        ],
      ),
    );
  }
}

class _SheetAction extends StatelessWidget {
  const _SheetAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final color = destructive ? dc.destructive : dc.ink;
    return PressableScale(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(width: AppSpacing.md),
            Text(label, style: AppTypography.titleRow(color)),
          ],
        ),
      ),
    );
  }
}

class _HomeEmptyState extends StatelessWidget {
  const _HomeEmptyState({
    required this.onAdd,
    required this.onPickPreset,
  });

  final VoidCallback onAdd;
  final ValueChanged<EventPreset> onPickPreset;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final presets = kEventPresets.take(4).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RefCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text('0', style: AppTypography.displayM(dc.ink)),
                  const SizedBox(width: AppSpacing.sm),
                  Text('days', style: AppTypography.unitLarge(dc.textTertiary)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Nothing to count yet',
                style: AppTypography.titleCard(dc.ink),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                "Add a date you're looking forward to, or one you want to remember.",
                style: AppTypography.body(dc.textSecondary),
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryPillButton(
                label: 'Add your first date',
                onPressed: onAdd,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < presets.length; i++)
              PressableScale(
                haptic: true,
                onTap: () => onPickPreset(presets[i]),
                child: Column(
                  children: [
                    PastelAvatar(
                      color: dc.avatarForIndex(i),
                      child: AppIcon(presets[i].icon, size: 22, color: dc.ink),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      presets[i].label,
                      style: AppTypography.caption(dc.textSecondary),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
