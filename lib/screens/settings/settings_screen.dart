import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/developer_info.dart';
import '../../providers/notebooks_provider.dart';
import '../../providers/notes_provider.dart';
import '../../providers/settings_provider.dart';
import '../developer/developer_connect_screen.dart';

/// App preferences and statistics.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SettingsProvider settings = context.watch<SettingsProvider>();
    final NotesProvider notes = context.watch<NotesProvider>();
    final NotebooksProvider notebooks = context.watch<NotebooksProvider>();
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          const _SectionHeader(title: 'Appearance'),
          Card(
            child: Column(
              children: <Widget>[
                RadioListTile<ThemeMode>(
                  value: ThemeMode.system,
                  groupValue: settings.themeMode,
                  onChanged: (ThemeMode? v) =>
                      settings.setThemeMode(v ?? ThemeMode.system),
                  title: const Text('System default'),
                  secondary: const Icon(Icons.brightness_auto_outlined),
                ),
                const Divider(height: 1),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.light,
                  groupValue: settings.themeMode,
                  onChanged: (ThemeMode? v) =>
                      settings.setThemeMode(v ?? ThemeMode.light),
                  title: const Text('Light'),
                  secondary: const Icon(Icons.light_mode_outlined),
                ),
                const Divider(height: 1),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.dark,
                  groupValue: settings.themeMode,
                  onChanged: (ThemeMode? v) =>
                      settings.setThemeMode(v ?? ThemeMode.dark),
                  title: const Text('Dark'),
                  secondary: const Icon(Icons.dark_mode_outlined),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionHeader(title: 'Statistics'),
          Card(
            child: Column(
              children: <Widget>[
                _StatRow(
                  icon: Icons.sticky_note_2_outlined,
                  label: 'Notes',
                  value: '${notes.notes.length}',
                ),
                const Divider(height: 1),
                _StatRow(
                  icon: Icons.push_pin_outlined,
                  label: 'Pinned',
                  value: '${notes.pinnedCount}',
                ),
                const Divider(height: 1),
                _StatRow(
                  icon: Icons.star_outline_rounded,
                  label: 'Favourites',
                  value: '${notes.favoriteCount}',
                ),
                const Divider(height: 1),
                _StatRow(
                  icon: Icons.menu_book_outlined,
                  label: 'Notebooks',
                  value: '${notebooks.items.length}',
                ),
                const Divider(height: 1),
                _StatRow(
                  icon: Icons.delete_outline_rounded,
                  label: 'In trash',
                  value: '${notes.trashed.length}',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionHeader(title: 'Data'),
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.refresh_rounded),
                  title: const Text('Reload data'),
                  subtitle: const Text('Re-read everything from local storage'),
                  onTap: () async {
                    await notes.refresh();
                    await notebooks.load();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Data reloaded')),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.delete_sweep_outlined,
                      color: theme.colorScheme.error),
                  title: Text('Empty trash',
                      style: TextStyle(color: theme.colorScheme.error)),
                  subtitle: Text('${notes.trashed.length} note(s)'),
                  onTap: notes.trashed.isEmpty
                      ? null
                      : () async {
                          final bool? ok = await showDialog<bool>(
                            context: context,
                            builder: (BuildContext ctx) => AlertDialog(
                              title: const Text('Empty trash?'),
                              content: const Text(
                                  'This permanently deletes all trashed notes.'),
                              actions: <Widget>[
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Cancel'),
                                ),
                                FilledButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Delete all'),
                                ),
                              ],
                            ),
                          );
                          if (ok == true) await notes.emptyTrash();
                        },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const _SectionHeader(title: 'Developer'),
          Card(
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.person_pin_circle_outlined,
                    color: theme.colorScheme.primary, size: 21),
              ),
              title: const Text('Developer Connect'),
              subtitle: Text(
                '${DeveloperInfo.name} \u00b7 @${DeveloperInfo.telegramHandle}',
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DeveloperConnectScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const _SectionHeader(title: 'About'),
          Card(
            child: Column(
              children: <Widget>[
                const ListTile(
                  leading: Icon(Icons.info_outline_rounded),
                  title: Text(AppConstants.appName),
                  subtitle: Text('Version ${DeveloperInfo.appVersion}'),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.storage_outlined),
                  title: Text('Storage'),
                  subtitle: Text('Offline \u00b7 SQLite on device'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, size: 20),
      title: Text(label),
      trailing: Text(
        value,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}
