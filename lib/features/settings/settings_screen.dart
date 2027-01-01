import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../app/providers.dart';
import '../../core/backup/backup_service.dart';
import '../../core/design_system/tear_off_components.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/enums.dart';
import '../categories/category_manager_screen.dart';
import 'recently_deleted_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  static const _systemChannel = MethodChannel('com.voyzer.daycount/system');
  String _version = '1.0.0';
  bool _exactAlarmsAllowed = true;
  String? _importError;

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) {
        setState(() => _version = '${info.version}+${info.buildNumber}');
      }
    });
    ref.read(reminderSchedulerProvider).canScheduleExactAlarms().then((ok) {
      if (mounted) setState(() => _exactAlarmsAllowed = ok);
    });
  }

  Future<void> _exportJson() async {
    try {
      final uri = await BackupService.saveJsonWithPicker(
        ref.read(databaseProvider),
      );
      if (uri != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup exported')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
        );
      }
    }
  }

  Future<void> _exportCsv() async {
    try {
      final uri = await BackupService.saveCsvWithPicker(
        ref.read(databaseProvider),
      );
      if (uri != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Spreadsheet exported')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('CSV export failed: $e')),
        );
      }
    }
  }

  Future<void> _importJson() async {
    setState(() => _importError = null);
    try {
      final preview = await BackupService.pickAndValidateJson();
      if (preview == null || !mounted) return;

      final mode = await showDialog<ImportMode>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Import backup'),
          content: Text(
            'Found ${preview.eventCount} dates and ${preview.resetLogCount} resets.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(ImportMode.replace),
              child: Text('Replace', style: TextStyle(color: ctx.dc.error)),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(ImportMode.merge),
              child: const Text('Merge'),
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              mode == ImportMode.merge ? 'Backup merged' : 'Backup restored',
            ),
          ),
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

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    final settings = ref.watch(appSettingsProvider);
    final actions = ref.read(dayCountActionsProvider);
    final hasEventsWithReminders =
        (ref.watch(allEventsProvider).value ?? const [])
            .any((e) => e.reminderOffsets != '[]');

    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: AppTypography.headlineLarge(dc.ink)),
        titleSpacing: 0,
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.screen,
          AppSpacing.md,
          AppSpacing.screen,
          AppSpacing.xxxl,
        ),
        children: [
          if (_importError != null) ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: dc.surfaceAlt,
                borderRadius: AppRadii.tileRadius,
                border: Border.all(color: dc.error),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _importError!,
                      style: AppTypography.bodyMedium(dc.error),
                    ),
                  ),
                  IconButton(
                    icon: Icon(LucideIcons.x, size: 18, color: dc.error),
                    onPressed: () => setState(() => _importError = null),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],

          _SectionHeader('APPEARANCE'),
          const HairlineDivider(),
          _DropdownRow<AppThemeMode>(
            title: 'Theme',
            value: settings.themeMode,
            items: AppThemeMode.values,
            labelOf: (m) => m.label,
            onChanged: (v) => actions.setSetting('themeMode', v.name),
          ),
          const HairlineDivider(),
          if (settings.themeMode != AppThemeMode.light) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('True black', style: AppTypography.bodyLarge(dc.ink)),
              subtitle: Text(
                'Pure OLED black in dark mode',
                style: AppTypography.bodyMedium(dc.inkSecondary),
              ),
              value: settings.useTrueBlack,
              onChanged: (v) => actions.setSetting('useTrueBlack', v.toString()),
            ),
            const HairlineDivider(),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Use wallpaper colors',
              style: AppTypography.bodyLarge(dc.ink),
            ),
            subtitle: Text(
              'Opt-in Material You colors',
              style: AppTypography.bodyMedium(dc.inkSecondary),
            ),
            value: settings.useDynamicColor,
            onChanged: (v) =>
                actions.setSetting('useDynamicColor', v.toString()),
          ),
          const HairlineDivider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Grid layout', style: AppTypography.bodyLarge(dc.ink)),
            value: settings.isGridLayout,
            onChanged: (v) => actions.setSetting('isGridLayout', v.toString()),
          ),
          const HairlineDivider(),

          const SizedBox(height: AppSpacing.section),
          _SectionHeader('COUNTING'),
          const HairlineDivider(),
          _DropdownRow<DisplayUnit>(
            title: 'Default unit',
            value: settings.defaultDisplayUnit,
            items: DisplayUnit.values,
            labelOf: (u) => u.label,
            onChanged: (v) => actions.setSetting('defaultDisplayUnit', v.name),
          ),
          const HairlineDivider(),
          _DropdownRow<WeekendPreset>(
            title: 'Weekend days',
            subtitle: 'Excluded from business days',
            value: settings.weekendPreset,
            items: WeekendPreset.values,
            labelOf: (w) => w.label,
            onChanged: (v) => actions.setSetting('weekendPreset', v.name),
          ),
          const HairlineDivider(),
          _DropdownRow<Feb29Rule>(
            title: 'Feb 29 on non-leap years',
            value: settings.feb29Rule,
            items: Feb29Rule.values,
            labelOf: (r) => r.label,
            onChanged: (v) => actions.setSetting('feb29Rule', v.name),
          ),
          const HairlineDivider(),
          _ActionRow(
            icon: LucideIcons.tag,
            title: 'Categories',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CategoryManagerScreen(),
              ),
            ),
          ),
          const HairlineDivider(),

          if (hasEventsWithReminders &&
              !_exactAlarmsAllowed &&
              !settings.exactAlarmBannerDismissed) ...[
            const SizedBox(height: AppSpacing.section),
            _SectionHeader('NOTIFICATIONS'),
            const HairlineDivider(),
            _ActionRow(
              icon: LucideIcons.bell,
              title: 'Allow exact alarms',
              subtitle: 'So reminders arrive on time',
              onTap: () async {
                await ref
                    .read(reminderSchedulerProvider)
                    .requestExactAlarmsPermission();
                final ok = await ref
                    .read(reminderSchedulerProvider)
                    .canScheduleExactAlarms();
                if (mounted) setState(() => _exactAlarmsAllowed = ok);
              },
            ),
            const HairlineDivider(),
          ],

          const SizedBox(height: AppSpacing.section),
          _SectionHeader('WIDGETS'),
          const HairlineDivider(),
          _ActionRow(
            icon: LucideIcons.refreshCw,
            title: 'Refresh all widgets',
            subtitle: settings.lastWidgetRefreshDate != null
                ? 'Last refreshed ${settings.lastWidgetRefreshDate}'
                : 'Updates automatically at local midnight',
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              await actions.syncSideEffects();
              if (!mounted) return;
              messenger.showSnackBar(
                const SnackBar(content: Text('Widgets refreshed')),
              );
            },
          ),
          const HairlineDivider(),
          _ActionRow(
            icon: LucideIcons.battery,
            title: 'Battery settings',
            subtitle: 'Check background alarm limits',
            onTap: _openBatterySettings,
          ),
          const HairlineDivider(),

          const SizedBox(height: AppSpacing.section),
          _SectionHeader('BACKUP & DATA'),
          const HairlineDivider(),
          _ActionRow(
            icon: LucideIcons.download,
            title: 'Export backup (JSON)',
            subtitle: 'Save all your dates to a file you choose.',
            onTap: _exportJson,
          ),
          const HairlineDivider(),
          _ActionRow(
            icon: LucideIcons.fileSpreadsheet,
            title: 'Export spreadsheet (CSV)',
            subtitle: 'UTF-8 spreadsheet of your dates.',
            onTap: _exportCsv,
          ),
          const HairlineDivider(),
          _ActionRow(
            icon: LucideIcons.upload,
            title: 'Import backup',
            subtitle: 'Preview before merging or replacing.',
            onTap: _importJson,
          ),
          const HairlineDivider(),
          _ActionRow(
            icon: LucideIcons.trash2,
            title: 'Recently deleted',
            subtitle: '30-day recovery trash',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const RecentlyDeletedScreen(),
              ),
            ),
          ),
          const HairlineDivider(),

          const SizedBox(height: AppSpacing.section),
          _SectionHeader('ABOUT'),
          const HairlineDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Text(
              'Free forever. No ads. No tracking. Works offline.',
              style: AppTypography.bodyMedium(dc.inkSecondary),
            ),
          ),
          const HairlineDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Row(
              children: [
                Text('Version', style: AppTypography.bodyLarge(dc.ink)),
                const Spacer(),
                Text(
                  _version,
                  style: AppTypography.bodyMedium(dc.inkSecondary),
                ),
              ],
            ),
          ),
          const HairlineDivider(),
          _ActionRow(
            title: 'Open-source licenses',
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'DayCount',
              applicationVersion: _version,
            ),
          ),
          const HairlineDivider(),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: AppTypography.labelCaps(context.dc.inkSecondary),
      ),
    );
  }
}

class _DropdownRow<T> extends StatelessWidget {
  const _DropdownRow({
    required this.title,
    this.subtitle,
    required this.value,
    required this.items,
    required this.labelOf,
    required this.onChanged,
  });

  final String title;
  final String? subtitle;
  final T value;
  final List<T> items;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final dc = context.dc;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTypography.bodyLarge(dc.ink)),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppTypography.bodyMedium(dc.inkSecondary),
                  ),
              ],
            ),
          ),
          DropdownButton<T>(
            value: value,
            underline: const SizedBox.shrink(),
            style: AppTypography.bodyMedium(dc.inkSecondary),
            items: items
                .map(
                  (i) => DropdownMenuItem(value: i, child: Text(labelOf(i))),
                )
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

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData? icon;
  final String title;
  final String? subtitle;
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
            if (icon != null) ...[
              Icon(icon, size: 20, color: dc.ink),
              const SizedBox(width: AppSpacing.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.bodyLarge(dc.ink)),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTypography.bodyMedium(dc.inkSecondary),
                    ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 18, color: dc.inkSecondary),
          ],
        ),
      ),
    );
  }
}
