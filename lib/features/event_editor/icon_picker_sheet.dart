import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/design_system/app_icons.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';

class IconPickerResult {
  const IconPickerResult({
    required this.iconKey,
    required this.colorKey,
  });

  final String iconKey;
  final String colorKey;
}

class IconPickerSheet extends ConsumerStatefulWidget {
  const IconPickerSheet({
    super.key,
    required this.initialIconKey,
    required this.initialColorKey,
  });

  final String initialIconKey;
  final String initialColorKey;

  static Future<IconPickerResult?> show(
    BuildContext context, {
    required String initialIconKey,
    required String initialColorKey,
  }) {
    return showModalBottomSheet<IconPickerResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      clipBehavior: Clip.antiAlias,
      backgroundColor: context.dc.canvas,
      shape: const RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.85,
        child: IconPickerSheet(
          initialIconKey: initialIconKey,
          initialColorKey: initialColorKey,
        ),
      ),
    );
  }

  @override
  ConsumerState<IconPickerSheet> createState() => _IconPickerSheetState();
}

class _IconPickerSheetState extends ConsumerState<IconPickerSheet> {
  final _searchController = TextEditingController();
  late String _selectedIcon;
  late String _selectedColor;
  int _categoryIdx = 1; // Default to 'Events' if Recent is empty
  String _query = '';
  List<String> _recentKeys = const [];

  @override
  void initState() {
    super.initState();
    _selectedIcon = widget.initialIconKey;
    _selectedColor = widget.initialColorKey;
    _loadRecents();
  }

  Future<void> _loadRecents() async {
    final raw = await ref.read(databaseProvider).getSetting('recent_icons');
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List && mounted) {
          final keys = decoded.whereType<String>().take(12).toList();
          setState(() {
            _recentKeys = keys;
            if (keys.isNotEmpty) _categoryIdx = 0;
          });
        }
      } catch (_) {}
    }
  }

  Future<void> _saveRecentAndClose() async {
    final updated = [
      _selectedIcon,
      ..._recentKeys.where((k) => k != _selectedIcon),
    ].take(12).toList();
    await ref
        .read(databaseProvider)
        .setSetting('recent_icons', jsonEncode(updated));
    if (mounted) {
      Navigator.of(context).pop(
        IconPickerResult(
          iconKey: _selectedIcon,
          colorKey: _selectedColor,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<AppIconChoice> _filteredIcons() {
    final allIcons = buildAllIconChoices();
    if (_query.trim().isNotEmpty) {
      return allIcons.where((c) => c.matches(_query)).toList();
    }
    final cat = kIconCategories[_categoryIdx];
    if (cat == 'All') {
      return allIcons;
    }
    if (cat == 'Recent') {
      final result = <AppIconChoice>[];
      for (final k in _recentKeys) {
        final match = allIcons.where((c) => c.key == k);
        if (match.isNotEmpty) result.add(match.first);
      }
      return result.isEmpty ? kAppIconChoices.take(12).toList() : result;
    }
    return allIcons.where((c) => c.category == cat).toList();
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final icons = _filteredIcons();

    return ColoredBox(
      color: dc.canvas,
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.md),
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

          // Search field: white/#18181A, 44dp tall, 14dp radius
          Padding(
            padding: AppSpacing.screenHorizontal,
            child: Container(
              height: 44,
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: dc.card,
                borderRadius: AppRadii.searchRadius,
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.search, size: 18, color: dc.textSecondary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: AppTypography.body(dc.ink),
                      decoration: InputDecoration(
                        hintText: 'Search icons',
                        hintStyle: AppTypography.body(dc.textSecondary),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        isDense: true,
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  if (_query.isNotEmpty)
                    PressableScale(
                      onTap: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      child: Icon(
                        LucideIcons.x,
                        size: 16,
                        color: dc.textSecondary,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Category pills
          if (_query.trim().isEmpty) ...[
            FilterPillRow(
              labels: kIconCategories,
              selectedIndex: _categoryIdx,
              onSelected: (i) => setState(() => _categoryIdx = i),
            ),
            const SizedBox(height: AppSpacing.lg),
          ] else
            const SizedBox(height: AppSpacing.md),

          // 6-column grid of 56dp tiles
          Expanded(
            child: icons.isEmpty
                ? Center(
                    child: Text(
                      _query.trim().isNotEmpty
                          ? 'No icons match "$_query"'
                          : 'No icons in this category',
                      style: AppTypography.body(dc.textSecondary),
                    ),
                  )
                : GridView.builder(
                    padding: AppSpacing.screenHorizontal,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      mainAxisSpacing: AppSpacing.sm,
                      crossAxisSpacing: AppSpacing.sm,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: icons.length,
                    itemBuilder: (_, idx) {
                      final item = icons[idx];
                      final selected = item.key == _selectedIcon;
                      return Semantics(
                        label: item.label,
                        selected: selected,
                        button: true,
                        child: PressableScale(
                          pressedScale: 0.96,
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedIcon = item.key);
                          },
                          child: AnimatedContainer(
                            duration: AppMotion.fast,
                            curve: AppMotion.easeOut,
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected ? dc.black : dc.card,
                              borderRadius: AppRadii.iconTileRadius,
                            ),
                            child: Icon(
                              item.data,
                              size: 24,
                              color: selected ? dc.onBlack : dc.ink,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // 8 color swatches for icon circle background
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screen,
              AppSpacing.md,
              AppSpacing.screen,
              AppSpacing.md,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final swatch in DayCountTokens.iconSwatches)
                  Semantics(
                    label: '${swatch.key} background',
                    selected: _selectedColor == swatch.key,
                    button: true,
                    child: PressableScale(
                      pressedScale: 0.92,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedColor = swatch.key);
                      },
                      child: Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: swatch.color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _selectedColor == swatch.key
                                ? dc.ink
                                : dc.hairline,
                            width: _selectedColor == swatch.key ? 2 : 1,
                          ),
                        ),
                        child: _selectedColor == swatch.key
                            ? Icon(
                                LucideIcons.check,
                                size: 15,
                                color: DayCountTokens.iconFgForBg(swatch.color),
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // Pinned 52dp black pill "Done" button
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              AppSpacing.screen,
              0,
              AppSpacing.screen,
              MediaQuery.paddingOf(context).bottom + AppSpacing.lg,
            ),
            child: PressableScale(
              pressedScale: 0.98,
              onTap: _saveRecentAndClose,
              child: Container(
                height: 52,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: dc.black,
                  borderRadius: AppRadii.pillRadius,
                ),
                child: Text(
                  'Done',
                  style: AppTypography.button(dc.onBlack),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
