import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/developer_info.dart';

/// "Developer Connect" — who built the app and how to reach them.
class DeveloperConnectScreen extends StatelessWidget {
  const DeveloperConnectScreen({super.key});

  Future<void> _open(BuildContext context, String url) async {
    final Uri uri = Uri.parse(url);
    bool ok = false;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open $url'),
          action: SnackBarAction(
            label: 'Copy',
            onPressed: () => Clipboard.setData(ClipboardData(text: url)),
          ),
        ),
      );
    }
  }

  Future<void> _copy(BuildContext context, String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$label copied')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Developer Connect')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          // ---- Hero card -------------------------------------------------
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  scheme.primary,
                  Color.lerp(scheme.primary, scheme.tertiary, 0.55) ??
                      scheme.primary,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: scheme.onPrimary.withValues(alpha: 0.18),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: scheme.onPrimary.withValues(alpha: 0.35),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        _initials(DeveloperInfo.name),
                        style: TextStyle(
                          color: scheme.onPrimary,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            DeveloperInfo.name,
                            style: TextStyle(
                              color: scheme.onPrimary,
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            DeveloperInfo.role,
                            style: TextStyle(
                              color: scheme.onPrimary.withValues(alpha: 0.85),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: scheme.onPrimary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.code_rounded,
                          size: 15, color: scheme.onPrimary),
                      const SizedBox(width: 6),
                      Text(
                        'Built ${DeveloperInfo.appName} '
                        'v${DeveloperInfo.appVersion}',
                        style: TextStyle(
                          color: scheme.onPrimary,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),

          // ---- Contact ---------------------------------------------------
          _SectionHeader(title: 'Get in touch'),
          Card(
            child: Column(
              children: <Widget>[
                _ContactTile(
                  icon: Icons.send_rounded,
                  iconColor: const Color(0xFF229ED9),
                  title: 'Telegram',
                  subtitle: '@${DeveloperInfo.telegramHandle}',
                  onTap: () => _open(context, DeveloperInfo.telegramUrl),
                  onCopy: () => _copy(
                    context,
                    '@${DeveloperInfo.telegramHandle}',
                    'Telegram handle',
                  ),
                ),
                const Divider(height: 1),
                _ContactTile(
                  icon: Icons.alternate_email_rounded,
                  iconColor: const Color(0xFFEA4335),
                  title: 'Gmail',
                  subtitle: DeveloperInfo.email,
                  onTap: () => _open(context, DeveloperInfo.emailUrl),
                  onCopy: () => _copy(
                    context,
                    DeveloperInfo.email,
                    'Email address',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),

          // ---- About -----------------------------------------------------
          _SectionHeader(title: 'About this app'),
          Card(
            child: Column(
              children: <Widget>[
                const ListTile(
                  leading: Icon(Icons.menu_book_rounded),
                  title: Text(DeveloperInfo.appName),
                  subtitle: Text('Offline-first notes, notebooks and tags'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.tag_rounded),
                  title: const Text('Version'),
                  trailing: Text(
                    DeveloperInfo.appVersion,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.storage_outlined),
                  title: Text('Storage'),
                  subtitle: Text('SQLite on device \u00b7 no account needed'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),

          // ---- Feedback --------------------------------------------------
          FilledButton.icon(
            onPressed: () => _open(context, DeveloperInfo.emailUrl),
            icon: const Icon(Icons.mail_outline_rounded),
            label: const Text('Send feedback'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Center(
            child: Text(
              'Thanks for using ${DeveloperInfo.appName} \u2764',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _initials(String name) {
    final List<String> parts =
        name.trim().split(RegExp(r'\s+')).where((String p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts.last.substring(0, 1))
        .toUpperCase();
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.onCopy,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: iconColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: IconButton(
        tooltip: 'Copy',
        icon: const Icon(Icons.copy_rounded, size: 18),
        onPressed: onCopy,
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
