import 'package:drift/drift.dart' show Value;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/database/app_database.dart';
import '../../core/date_math/date_math_engine.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/tear_off_components.dart';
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
  EventFilter _filter = EventFilter.all;
  String? _selectedCategoryId;
  bool _searchOpen = false;
  bool _showPrimaryButton = true;
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final direction = _scrollController.position.userScrollDirection;
    if (direction == ScrollDirection.reverse && _showPrimaryButton) {
      setState(() => _showPrimaryButton = false);
    } else if (direction == ScrollDirection.forward && !_showPrimaryButton) {
      setState(() => _showPrimaryButton = true);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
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
      if (_filter == EventFilter.archived) {
        if (!e.isArchived) return false;
      } else {
        if (e.isArchived) return false;
        if (_filter == EventFilter.until && e.mode != EventMode.until) {
          return false;
        }
        if (_filter == EventFilter.since && e.mode != EventMode.since) {
          return false;
        }
      }
      if (_selectedCategoryId != null && e.categoryId != _selectedCategoryId) {
        return false;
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
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.screen,
                  AppSpacing.xs,
                  AppSpacing.screen,
                  AppSpacing.md,
                ),
                child: Text(
                  'Sort dates',
                  style: AppTypography.headlineSmall(dc.ink),
                ),
              ),
              const HairlineDivider(),
              for (final order in EventSortOrder.values) ...[
                ListTile(
                  contentPadding: const EdgeInsetsDirectional.symmetric(
                    horizontal: AppSpacing.screen,
                  ),
                  title: Text(order.label, style: AppTypography.bodyLarge(dc.ink)),
                  trailing: order == current
                      ? Icon(LucideIcons.check, size: 20, color: dc.accent)
                      : null,
                  onTap: () {
                    actions.setSetting('sortOrder', order.name);
                    Navigator.of(ctx).pop();
                  },
                ),
                const HairlineDivider(indent: AppSpacing.screen),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showLongPressMenu(DayEvent event) async {
    final actions = ref.read(dayCountActionsProvider);
    final dc = context.dc;
    await showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.screen,
              ),
              leading: AppIcon(event.icon, size: 22, color: dc.ink),
              title: Text(event.title, style: AppTypography.titleMedium(dc.ink)),
            ),
            const HairlineDivider(),
            ListTile(
              contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.screen,
              ),
              leading: Icon(LucideIcons.pin, size: 20, color: dc.ink),
              title: Text(event.isPinned ? 'Unpin' : 'Pin to top'),
              onTap: () async {
                Navigator.of(ctx).pop();
                await actions.upsertEvent(
                  DayEventsCompanion(
                    id: Value(event.id),
                    isPinned: Value(!event.isPinned),
                    updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
                  ),
                );
              },
            ),
            const HairlineDivider(indent: AppSpacing.screen),
            ListTile(
              contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.screen,
              ),
              leading: Icon(LucideIcons.pencil, size: 20, color: dc.ink),
              title: const Text('Edit'),
              onTap: () {
                Navigator.of(ctx).pop();
                AddEditEventSheet.show(context, existingEvent: event);
              },
            ),
            const HairlineDivider(indent: AppSpacing.screen),
            ListTile(
              contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.screen,
              ),
              leading: Icon(LucideIcons.archive, size: 20, color: dc.ink),
              title: Text(event.isArchived ? 'Unarchive' : 'Archive'),
              onTap: () async {
                Navigator.of(ctx).pop();
                await actions.upsertEvent(
                  DayEventsCompanion(
                    id: Value(event.id),
                    isArchived: Value(!event.isArchived),
                    updatedAt: Value(DateTime.now().millisecondsSinceEpoch),
                  ),
                );
              },
            ),
            const HairlineDivider(indent: AppSpacing.screen),
            ListTile(
              contentPadding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.screen,
              ),
              leading: Icon(LucideIcons.trash2, size: 20, color: dc.error),
              title: Text(
                'Delete',
                style: AppTypography.bodyLarge(dc.error),
              ),
              onTap: () async {
                Navigator.of(ctx).pop();
                await _deleteWithUndo(event);
              },
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteWithUndo(DayEvent event) async {
    final actions = ref.read(dayCountActionsProvider);
    await actions.softDeleteEvent(event.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 5),
        content: const Text('Date deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => actions.restoreEvent(event.id),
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
    final actions = ref.read(dayCountActionsProvider);

    final allEvents = eventsAsync.value ?? const <DayEvent>[];
    final hasArchived = allEvents.any((e) => e.isArchived);
    final items = _filterAndSort(allEvents, settings.sortOrder, categories);
    final pinned = _filter == EventFilter.archived
        ? const <DayEvent>[]
        : items.where((e) => e.isPinned).toList();
    final regular = _filter == EventFilter.archived
        ? items
        : items.where((e) => !e.isPinned).toList();
    final todayLine = DateFormat('EEEE, d MMMM').format(DateTime.now());

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverAppBar(
                pinned: true,
                toolbarHeight: 64,
                titleSpacing: AppSpacing.screen,
                title: _searchOpen
                    ? TextField(
                        controller: _searchController,
                        autofocus: true,
                        style: AppTypography.bodyLarge(dc.ink),
                        decoration: const InputDecoration(
                          hintText: 'Search dates, notes, categories',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                        onChanged: (v) => setState(() => _query = v),
                      )
                    : Text('DayCount', style: AppTypography.headlineLarge(dc.ink)),
                actions: [
                  IconButton(
                    tooltip: _searchOpen ? 'Close search' : 'Search',
                    icon: Icon(
                      _searchOpen ? LucideIcons.x : LucideIcons.search,
                      size: 22,
                    ),
                    onPressed: () {
                      setState(() {
                        _searchOpen = !_searchOpen;
                        if (!_searchOpen) {
                          _searchController.clear();
                          _query = '';
                        }
                      });
                    },
                  ),
                  IconButton(
                    tooltip: 'Widgets',
                    icon: const Icon(LucideIcons.layoutGrid, size: 22),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const WidgetGalleryScreen(),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    icon: const Icon(LucideIcons.settings, size: 22),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
              ),

              // Editorial today line
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.screen,
                    0,
                    AppSpacing.screen,
                    AppSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Text(
                        todayLine,
                        style: AppTypography.caption(dc.inkSecondary),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: () => _showSortSheet(settings.sortOrder),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.xs,
                          ),
                          child: Text(
                            settings.sortOrder.label,
                            style: AppTypography.caption(dc.inkSecondary),
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: settings.isGridLayout
                            ? 'Switch to list'
                            : 'Switch to grid',
                        icon: Icon(
                          settings.isGridLayout
                              ? LucideIcons.list
                              : LucideIcons.grid2x2,
                          size: 16,
                          color: dc.inkSecondary,
                        ),
                        onPressed: () {
                          HapticFeedback.selectionClick();
                          actions.setSetting(
                            'isGridLayout',
                            (!settings.isGridLayout).toString(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),

              // Text tabs filter row with vermilion underline
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 44,
                  child: ListView(
                    padding: AppSpacing.screenHorizontal,
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterTab(
                        label: 'All',
                        selected: _filter == EventFilter.all &&
                            _selectedCategoryId == null,
                        onTap: () => setState(() {
                          _filter = EventFilter.all;
                          _selectedCategoryId = null;
                        }),
                      ),
                      _FilterTab(
                        label: 'Until',
                        selected: _filter == EventFilter.until &&
                            _selectedCategoryId == null,
                        onTap: () => setState(() {
                          _filter = EventFilter.until;
                          _selectedCategoryId = null;
                        }),
                      ),
                      _FilterTab(
                        label: 'Since',
                        selected: _filter == EventFilter.since &&
                            _selectedCategoryId == null,
                        onTap: () => setState(() {
                          _filter = EventFilter.since;
                          _selectedCategoryId = null;
                        }),
                      ),
                      if (hasArchived)
                        _FilterTab(
                          label: 'Archived',
                          selected: _filter == EventFilter.archived &&
                              _selectedCategoryId == null,
                          onTap: () => setState(() {
                            _filter = EventFilter.archived;
                            _selectedCategoryId = null;
                          }),
                        ),
                      for (final cat in categories)
                        _FilterTab(
                          label: cat.name,
                          selected: _selectedCategoryId == cat.id,
                          onTap: () => setState(() {
                            _selectedCategoryId =
                                _selectedCategoryId == cat.id ? null : cat.id;
                          }),
                        ),
                    ],
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: HairlineDivider()),

              if (allEvents.isEmpty && eventsAsync.hasValue)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _EmptyState(
                    onAddPreset: (preset) => AddEditEventSheet.show(
                      context,
                      initialPreset: preset,
                    ),
                  ),
                )
              else if (items.isEmpty && _query.isNotEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'No dates match "$_query".',
                          style: AppTypography.titleMedium(dc.ink),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          child: const Text('Clear search'),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                if (pinned.isNotEmpty) ...[
                  SliverPadding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.screen,
                      AppSpacing.lg,
                      AppSpacing.screen,
                      AppSpacing.sm,
                    ),
                    sliver: SliverList.separated(
                      itemCount: pinned.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (_, idx) {
                        final e = pinned[idx];
                        return EventCard(
                          event: e,
                          settings: settings,
                          isHero: true,
                          onTap: () => _openDetail(e),
                          onLongPress: () => _showLongPressMenu(e),
                        );
                      },
                    ),
                  ),
                ],

                if (settings.isGridLayout)
                  SliverPadding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      AppSpacing.screen,
                      AppSpacing.lg,
                      AppSpacing.screen,
                      AppSpacing.huge,
                    ),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: AppSpacing.md,
                        crossAxisSpacing: AppSpacing.md,
                        childAspectRatio: 0.91,
                      ),
                      itemCount: regular.length,
                      itemBuilder: (_, idx) {
                        final e = regular[idx];
                        return EventCard(
                          event: e,
                          settings: settings,
                          isCompactGrid: true,
                          onTap: () => _openDetail(e),
                          onLongPress: () => _showLongPressMenu(e),
                        );
                      },
                    ),
                  )
                else
                  SliverList.builder(
                    itemCount: regular.length,
                    itemBuilder: (_, idx) {
                      final e = regular[idx];
                      return Dismissible(
                        key: ValueKey('ev-${e.id}'),
                        confirmDismiss: (dir) async {
                          if (dir == DismissDirection.startToEnd) {
                            await actions.upsertEvent(
                              DayEventsCompanion(
                                id: Value(e.id),
                                isPinned: Value(!e.isPinned),
                                updatedAt: Value(
                                  DateTime.now().millisecondsSinceEpoch,
                                ),
                              ),
                            );
                            return false;
                          } else {
                            await _deleteWithUndo(e);
                            return true;
                          }
                        },
                        background: Container(
                          color: dc.surfaceAlt,
                          alignment: AlignmentDirectional.centerStart,
                          padding: const EdgeInsetsDirectional.only(
                            start: AppSpacing.screen,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(LucideIcons.pin, size: 18, color: dc.ink),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                e.isPinned ? 'Unpin' : 'Pin',
                                style: AppTypography.labelLarge(dc.ink),
                              ),
                            ],
                          ),
                        ),
                        secondaryBackground: Container(
                          color: dc.surfaceAlt,
                          alignment: AlignmentDirectional.centerEnd,
                          padding: const EdgeInsetsDirectional.only(
                            end: AppSpacing.screen,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Delete',
                                style: AppTypography.labelLarge(dc.error),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Icon(LucideIcons.trash2, size: 18, color: dc.error),
                            ],
                          ),
                        ),
                        child: EventCard(
                          event: e,
                          settings: settings,
                          onTap: () => _openDetail(e),
                          onLongPress: () => _showLongPressMenu(e),
                        ),
                      );
                    },
                  ),

                const SliverToBoxAdapter(child: SizedBox(height: 112)),
              ],
            ],
          ),

          // Primary action button (filled ink, radius 12, height 52, hides on scroll down)
          PositionedDirectional(
            end: AppSpacing.screen,
            bottom: MediaQuery.paddingOf(context).bottom + AppSpacing.screen,
            child: AnimatedSlide(
              duration: AppMotion.standard,
              curve: AppMotion.easeOut,
              offset: _showPrimaryButton ? Offset.zero : const Offset(0, 1.8),
              child: AnimatedOpacity(
                duration: AppMotion.standard,
                opacity: _showPrimaryButton ? 1 : 0,
                child: PrimaryInkButton(
                  label: 'New date',
                  icon: LucideIcons.plus,
                  expand: false,
                  onPressed: () => AddEditEventSheet.show(context),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterTab extends StatelessWidget {
  const _FilterTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              label,
              style: AppTypography.labelLarge(
                selected ? dc.ink : dc.inkSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            AnimatedContainer(
              duration: AppMotion.fast,
              height: 2,
              width: selected ? 20 : 0,
              color: dc.accent,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAddPreset});
  final void Function(EventPreset) onAddPreset;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final exam = kEventPresets.firstWhere((p) => p.id == 'exam');
    final trip = kEventPresets.firstWhere((p) => p.id == 'trip');
    final bike = kEventPresets.firstWhere((p) => p.id == 'bike_service');

    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.screen,
        vertical: AppSpacing.xxl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const DaySheetEmptyArt(),
          const SizedBox(height: AppSpacing.xl),
          Text(
            'Nothing to count yet',
            style: AppTypography.headlineLarge(dc.ink),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            "Add a date you're looking forward to, or one you want to remember.",
            style: AppTypography.bodyLarge(dc.inkSecondary),
          ),
          const SizedBox(height: AppSpacing.xl),
          const HairlineDivider(),
          _QuickStartRow(
            icon: LucideIcons.graduationCap,
            label: 'Add an exam',
            onTap: () => onAddPreset(exam),
          ),
          const HairlineDivider(),
          _QuickStartRow(
            icon: LucideIcons.plane,
            label: 'Plan a trip',
            onTap: () => onAddPreset(trip),
          ),
          const HairlineDivider(),
          _QuickStartRow(
            icon: LucideIcons.wrench,
            label: 'Track days since',
            onTap: () => onAddPreset(bike),
          ),
          const HairlineDivider(),
        ],
      ),
    );
  }
}

class _QuickStartRow extends StatelessWidget {
  const _QuickStartRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Row(
          children: [
            Icon(icon, size: 20, color: dc.ink),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(label, style: AppTypography.titleMedium(dc.ink)),
            ),
            Icon(LucideIcons.arrowRight, size: 18, color: dc.inkSecondary),
          ],
        ),
      ),
    );
  }
}
