import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/database/app_database.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/card_appearance.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../../core/models/local_date.dart';
import '../../core/models/presets.dart';
import '../event_detail/event_detail_screen.dart';
import '../event_editor/add_edit_event_sheet.dart';
import '../settings/settings_screen.dart';
import 'event_action_sheet.dart';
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

  Future<void> _showViewSheet() async {
    final actions = ref.read(dayCountActionsProvider);
    final settings = ref.read(appSettingsProvider);
    final dc = context.dc;
    await showModalBottomSheet(
      context: context,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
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
              Text('View & sort', style: AppTypography.titleBar(dc.ink)),
              const SizedBox(height: AppSpacing.md),
              PillSegmentedFilter(
                labels: const ['Grid', 'List'],
                selectedIndex: settings.isGridLayout ? 0 : 1,
                onSelected: (i) {
                  actions.setSetting('isGridLayout', (i == 0).toString());
                  Navigator.of(ctx).pop();
                },
              ),
              const SizedBox(height: AppSpacing.lg),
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
                        if (order == settings.sortOrder)
                          Icon(LucideIcons.check, size: 18, color: dc.ink),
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

  Future<void> _showActionSheet(DayEvent event) {
    return EventActionSheet.show(
      context,
      event: event,
      settings: ref.read(appSettingsProvider),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final settings = ref.watch(appSettingsProvider);
    final appearances = ref.watch(allCardAppearancesProvider);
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
    final rest = hero == null
        ? const <DayEvent>[]
        : items.where((e) => e.id != hero!.id).toList();

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final gridCols = textScale >= 1.6 ? 1 : 2;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // Title + action icons on one clean row (aligned, no empty space above title).
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screen,
                MediaQuery.paddingOf(context).top + AppSpacing.lg,
                AppSpacing.screen - 11,
                0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: GestureDetector(
                      onLongPress: _showViewSheet,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'DayCount',
                            style: AppTypography.titleScreen(dc.ink),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '$upcomingCount upcoming · $sinceCount since',
                            style: AppTypography.subtitle(dc.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleIconButton(
                        icon: LucideIcons.plus,
                        tooltip: 'New date',
                        size: 44,
                        iconSize: 22,
                        onTap: () => AddEditEventSheet.show(context),
                      ),
                      CircleIconButton(
                        icon: LucideIcons.settings,
                        tooltip: 'Settings',
                        size: 44,
                        iconSize: 22,
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.screen)),

          // Filter row with leading 36dp circular search + grid/list toggle buttons.
          SliverToBoxAdapter(
            child: _HomeFilterSearchRow(
              labels: tabLabels,
              selectedIndex: safeTabIndex,
              searchOpen: _searchOpen,
              isGridLayout: settings.isGridLayout,
              searchController: _searchController,
              onSelectTab: (i) => setState(() => _selectedTabIndex = i),
              onToggleLayout: () => ref
                  .read(dayCountActionsProvider)
                  .setSetting('isGridLayout', (!settings.isGridLayout).toString()),
              onOpenSearch: () => setState(() => _searchOpen = true),
              onCloseSearch: () {
                _searchController.clear();
                setState(() {
                  _searchOpen = false;
                  _query = '';
                });
              },
              onQueryChanged: (v) => setState(() => _query = v),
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
                    appearance: appearances[hero.id],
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
                    childAspectRatio: 1.0,
                  ),
                  itemCount: rest.length,
                  itemBuilder: (_, idx) {
                    final e = rest[idx];
                    return EventCard(
                      event: e,
                      settings: settings,
                      appearance: appearances[e.id],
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
                      appearance: appearances[e.id],
                      isCompactGrid: false,
                      onTap: () => _openDetail(e),
                      onLongPress: () => _showActionSheet(e),
                    );
                  },
                ),
              ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: MediaQuery.paddingOf(context).bottom + 104,
              ),
            ),
          ],
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(right: 4, bottom: 4),
        child: Semantics(
          button: true,
          label: 'Create new date',
          child: PressableScale(
            haptic: true,
            pressedScale: 0.94,
            onTap: () => AddEditEventSheet.show(context),
            child: Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: dc.black,
                shape: BoxShape.circle,
              ),
              child: Icon(LucideIcons.plus, size: 24, color: dc.onBlack),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeFilterSearchRow extends StatelessWidget {
  const _HomeFilterSearchRow({
    required this.labels,
    required this.selectedIndex,
    required this.searchOpen,
    required this.isGridLayout,
    required this.searchController,
    required this.onSelectTab,
    required this.onToggleLayout,
    required this.onOpenSearch,
    required this.onCloseSearch,
    required this.onQueryChanged,
  });

  final List<String> labels;
  final int selectedIndex;
  final bool searchOpen;
  final bool isGridLayout;
  final TextEditingController searchController;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onToggleLayout;
  final VoidCallback onOpenSearch;
  final VoidCallback onCloseSearch;
  final ValueChanged<String> onQueryChanged;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    const pillHeight = 36.0;
    const pillRadius = BorderRadius.all(Radius.circular(18));

    return SizedBox(
      height: pillHeight,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          // Pinned search + grid/list toggle on the left; only filter pills scroll.
          IgnorePointer(
            ignoring: searchOpen,
            child: AnimatedSlide(
              offset: searchOpen ? const Offset(-0.12, 0) : Offset.zero,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              child: AnimatedOpacity(
                opacity: searchOpen ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                child: Row(
                  children: [
                    const SizedBox(width: AppSpacing.screen),
                    Semantics(
                      button: true,
                      label: 'Search events',
                      child: PressableScale(
                        haptic: true,
                        pressedScale: 0.94,
                        onTap: onOpenSearch,
                        child: Container(
                          width: pillHeight,
                          height: pillHeight,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: dc.card,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            LucideIcons.search,
                            size: 18,
                            color: dc.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Semantics(
                      button: true,
                      label: isGridLayout
                          ? 'Switch to list view'
                          : 'Switch to grid view',
                      child: PressableScale(
                        haptic: true,
                        pressedScale: 0.94,
                        onTap: onToggleLayout,
                        child: Container(
                          width: pillHeight,
                          height: pillHeight,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: dc.card,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isGridLayout
                                ? LucideIcons.list
                                : LucideIcons.layoutGrid,
                            size: 18,
                            color: dc.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(
                          right: AppSpacing.screen,
                        ),
                        itemCount: labels.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(width: AppSpacing.sm),
                        itemBuilder: (_, tabIdx) {
                          final selected = tabIdx == selectedIndex;
                          return PressableScale(
                            haptic: true,
                            pressedScale: 0.96,
                            onTap: () => onSelectTab(tabIdx),
                            child: AnimatedContainer(
                              duration: AppMotion.fast,
                              curve: AppMotion.easeOut,
                              height: pillHeight,
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                              ),
                              decoration: BoxDecoration(
                                color: selected ? dc.black : dc.card,
                                borderRadius: pillRadius,
                              ),
                              child: Text(
                                labels[tabIdx],
                                maxLines: 1,
                                style: AppTypography.filterPill(
                                  selected ? dc.onBlack : dc.ink,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Expanded full-width search field
          IgnorePointer(
            ignoring: !searchOpen,
            child: AnimatedOpacity(
              opacity: searchOpen ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              child: searchOpen
                  ? Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screen,
                      ),
                      child: Container(
                        height: pillHeight,
                        padding: const EdgeInsets.only(left: 12, right: 6),
                        decoration: BoxDecoration(
                          color: dc.card,
                          borderRadius: pillRadius,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Icon(
                              LucideIcons.search,
                              size: 18,
                              color: dc.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: searchController,
                                autofocus: true,
                                style: AppTypography.body(dc.ink),
                                textAlignVertical: TextAlignVertical.center,
                                decoration: InputDecoration(
                                  hintText: 'Search events',
                                  hintStyle:
                                      AppTypography.body(dc.textSecondary),
                                  isCollapsed: true,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                onChanged: onQueryChanged,
                              ),
                            ),
                            Semantics(
                              button: true,
                              label: 'Clear and close search',
                              child: PressableScale(
                                haptic: true,
                                pressedScale: 0.9,
                                onTap: onCloseSearch,
                                child: SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: Icon(
                                    LucideIcons.x,
                                    size: 16,
                                    color: dc.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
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
                  Text('0', style: AppTypography.heroCount(dc.ink)),
                  const SizedBox(width: AppSpacing.sm),
                  Text('days', style: AppTypography.unitHero(dc.textTertiary)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Nothing to count yet',
                style: AppTypography.titleHero(dc.ink),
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
                    Builder(
                      builder: (_) {
                        final bg = DayCountTokens.iconSwatches[
                            (i + 1) % (DayCountTokens.iconSwatches.length - 1)].color;
                        return PastelAvatar(
                          color: bg,
                          child: AppIcon(
                            presets[i].icon,
                            size: 22,
                            color: DayCountTokens.iconFgForBg(bg),
                          ),
                        );
                      },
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
