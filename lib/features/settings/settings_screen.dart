import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app/providers.dart';
import '../../core/backup/backup_service.dart';
import '../../core/design_system/ref_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../categories/category_manager_screen.dart';
import '../widget_gallery/widget_gallery_screen.dart';
import 'archived_screen.dart';
import 'recently_deleted_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const _systemChannel = MethodChannel('com.voyzer.daycount/system');
  String _version = '1.0.0';
  String? _importError;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) {
        setState(() => _version = '${info.version}+${info.buildNumber}');
      }
    });
  }

  Future<void> _exportJson() async {
    try {
      final uri = await BackupService.saveJsonWithPicker(
        ref.read(databaseProvider),
      );
      if (uri != null && mounted) showRefSnackbar(context, 'Backup exported');
    } catch (e) {
      if (mounted) showRefSnackbar(context, 'Export failed: $e');
    }
  }

  Future<void> _exportCsv() async {
    try {
      final uri = await BackupService.saveCsvWithPicker(
        ref.read(databaseProvider),
      );
      if (uri != null && mounted) {
        showRefSnackbar(context, 'Spreadsheet exported');
      }
    } catch (e) {
      if (mounted) showRefSnackbar(context, 'CSV export failed: $e');
    }
  }

  Future<void> _importJson() async {
    setState(() => _importError = null);
    try {
      final preview = await BackupService.pickAndValidateJson();
      if (preview == null || !mounted) return;
      final dc = context.dc;

      final mode = await showDialog<ImportMode>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text('Import backup', style: AppTypography.titleBar(dc.ink)),
          content: Text(
            'Found ${preview.eventCount} dates and ${preview.resetLogCount} resets.',
            style: AppTypography.body(dc.textSecondary),
          ),
          actions: [
            PressableScale(
              onTap: () => Navigator.of(ctx).pop(),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text('Cancel', style: AppTypography.button(dc.textSecondary)),
              ),
            ),
            PressableScale(
              onTap: () => Navigator.of(ctx).pop(ImportMode.replace),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text('Replace', style: AppTypography.button(dc.destructive)),
              ),
            ),
            PressableScale(
              onTap: () => Navigator.of(ctx).pop(ImportMode.merge),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text('Merge', style: AppTypography.button(dc.ink)),
              ),
            ),
          ],
        ),
      );
      if (mode == null) return;

      await BackupService.applyImport(
        db: ref.read(databaseProvider),
        preview: preview,
        mode: mode,
      );
      await ref.read(dayCountActionsProvider).syncSideEffects();
      if (mounted) {
        showRefSnackbar(
          context,
          mode == ImportMode.merge ? 'Backup merged' : 'Backup restored',
        );
      }
    } on BackupException catch (e) {
      if (mounted) setState(() => _importError = e.message);
    } catch (e) {
      if (mounted) setState(() => _importError = 'Import failed: $e');
    }
  }

  Future<void> _openBatterySettings() async {
    try {
      await _systemChannel.invokeMethod('openBatterySettings');
    } catch (_) {}
  }

  Future<void> _openDonateLink() async {
    try {
      await _systemChannel.invokeMethod('openExternalUrl', {
        'url': 'https://buymeacoffee.com/r2hu1',
      });
    } catch (_) {
      if (mounted) {
        showRefSnackbar(context, 'Could not open browser');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final settings = ref.watch(appSettingsProvider);
    final actions = ref.read(dayCountActionsProvider);
    final themeIdx = AppThemeMode.values.indexOf(settings.themeMode);

    return Scaffold(
      body: Column(
        children: [
          RefTopBar(
            leading: CircleIconButton(
              icon: LucideIcons.chevronLeft,
              tooltip: 'Back',
              onTap: () => Navigator.of(context).pop(),
            ),
            title: 'Settings',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.screen,
                AppSpacing.sm,
                AppSpacing.screen,
                AppSpacing.xxxl,
              ),
              children: [
                if (_importError != null) ...[
                  RefCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _importError!,
                            style: AppTypography.body(dc.destructive),
                          ),
                        ),
                        CircleIconButton(
                          icon: LucideIcons.x,
                          size: 32,
                          iconSize: 16,
                          onTap: () => setState(() => _importError = null),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],

                _Label('Appearance'),
                PillSegmentedFilter(
                  labels: AppThemeMode.values.map((m) => m.label).toList(),
                  selectedIndex: themeIdx,
                  onSelected: (i) =>
                      actions.setSetting('themeMode', AppThemeMode.values[i].name),
                ),
                const SizedBox(height: AppSpacing.xl),

                _Label('View'),
                PillSegmentedFilter(
                  labels: const ['Grid', 'List'],
                  selectedIndex: settings.isGridLayout ? 0 : 1,
                  onSelected: (i) =>
                      actions.setSetting('isGridLayout', (i == 0).toString()),
                ),
                const SizedBox(height: AppSpacing.md),
                RefCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: _DropdownRow<EventSortOrder>(
                    label: 'Sort dates',
                    value: settings.sortOrder,
                    items: EventSortOrder.values,
                    labelOf: (o) => o.label,
                    onChanged: (v) => actions.setSetting('sortOrder', v.name),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                _Label('Counting'),
                RefCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Column(
                    children: [
                      _DropdownRow<DisplayUnit>(
                        label: 'Default unit',
                        value: settings.defaultDisplayUnit,
                        items: DisplayUnit.values,
                        labelOf: (u) => u.label,
                        onChanged: (v) =>
                            actions.setSetting('defaultDisplayUnit', v.name),
                      ),
                      const RefHairline(),
                      _DropdownRow<WeekendPreset>(
                        label: 'Weekend days',
                        value: settings.weekendPreset,
                        items: WeekendPreset.values,
                        labelOf: (w) => w.label,
                        onChanged: (v) =>
                            actions.setSetting('weekendPreset', v.name),
                      ),
                      const RefHairline(),
                      _DropdownRow<Feb29Rule>(
                        label: 'Feb 29 rule',
                        value: settings.feb29Rule,
                        items: Feb29Rule.values,
                        labelOf: (r) => r.label,
                        onChanged: (v) =>
                            actions.setSetting('feb29Rule', v.name),
                      ),
                      const RefHairline(),
                      _NavRow(
                        icon: LucideIcons.tag,
                        title: 'Categories',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const CategoryManagerScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                _Label('Widgets'),
                RefCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Column(
                    children: [
                      _NavRow(
                        icon: LucideIcons.layoutGrid,
                        title: 'Widget gallery',
                        subtitle: 'Preview and pin free widgets',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const WidgetGalleryScreen(),
                          ),
                        ),
                      ),
                      const _IndentedHairline(),
                      _NavRow(
                        icon: LucideIcons.refreshCw,
                        title: 'Refresh all widgets',
                        subtitle: settings.lastWidgetRefreshDate ?? 'Automatic at midnight',
                        onTap: () async {
                          final messenger = ScaffoldMessenger.of(context);
                          await actions.syncSideEffects();
                          if (!mounted) return;
                          messenger.showSnackBar(
                            const SnackBar(content: Text('Widgets refreshed')),
                          );
                        },
                      ),
                      const _IndentedHairline(),
                      _NavRow(
                        icon: LucideIcons.battery,
                        title: 'Battery settings',
                        subtitle: 'Keep midnight refresh reliable',
                        onTap: _openBatterySettings,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                _Label('Backup & data'),
                RefCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Column(
                    children: [
                      _NavRow(
                        icon: LucideIcons.download,
                        title: 'Export backup (JSON)',
                        subtitle: 'Save all your dates to a file you choose.',
                        onTap: _exportJson,
                      ),
                      const _IndentedHairline(),
                      _NavRow(
                        icon: LucideIcons.fileSpreadsheet,
                        title: 'Export spreadsheet (CSV)',
                        subtitle: 'UTF-8 spreadsheet of your dates.',
                        onTap: _exportCsv,
                      ),
                      const _IndentedHairline(),
                      _NavRow(
                        icon: LucideIcons.upload,
                        title: 'Import backup',
                        subtitle: 'Restore from a JSON backup file.',
                        onTap: _importJson,
                      ),
                      const _IndentedHairline(),
                      _NavRow(
                        icon: LucideIcons.archive,
                        title: 'Archived',
                        subtitle: 'Hidden from Home',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ArchivedScreen(),
                          ),
                        ),
                      ),
                      const _IndentedHairline(),
                      _NavRow(
                        icon: LucideIcons.trash2,
                        title: 'Recently deleted',
                        subtitle: '30-day recovery trash',
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const RecentlyDeletedScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                _Label('About'),
                RefCard(
                  color: dc.black,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  onTap: _openDonateLink,
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: dc.onBlack.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          LucideIcons.heart,
                          size: 18,
                          color: dc.onBlack,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Donate Developer',
                              style: AppTypography.titleRow(dc.onBlack),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'I built and maintain DayCount on my own. Support development on Buy Me a Coffee.',
                              style: AppTypography.caption(
                                dc.onBlack.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Icon(
                        LucideIcons.chevronRight,
                        size: 18,
                        color: dc.onBlack.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                RefCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.md,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Free forever · No ads · No tracking · Offline',
                        style: AppTypography.body(dc.ink),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Version $_version',
                        style: AppTypography.caption(dc.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IndentedHairline extends StatelessWidget {
  const _IndentedHairline();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsetsDirectional.only(start: 36),
      color: context.dc.hairline,
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.xs,
        bottom: AppSpacing.sm,
      ),
      child: Text(text, style: AppTypography.caption(context.dc.textSecondary)),
    );
  }
}

class _DropdownRow<T> extends StatelessWidget {
  const _DropdownRow({
    required this.label,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTypography.titleRow(dc.ink))),
          DropdownButton<T>(
            value: value,
            underline: const SizedBox.shrink(),
            style: AppTypography.body(dc.textSecondary),
            items: items
                .map((i) => DropdownMenuItem(value: i, child: Text(labelOf(i))))
                .toList(),
            onChanged: (v) {
              if (v != null) onChanged(v);
            },
          ),
        ],
      ),
    );
  }
}

class _NavRow extends StatelessWidget {
  const _NavRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return PressableScale(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 22,
                child: Icon(icon, size: 19, color: dc.ink),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.titleRow(dc.ink)),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: AppTypography.caption(dc.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Icon(LucideIcons.chevronRight, size: 18, color: dc.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
