import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/notebook.dart';
import '../../providers/notebooks_provider.dart';
import '../../widgets/empty_state.dart';
import 'notebook_detail_screen.dart';

/// Grid of notebooks with create / rename / delete.
class NotebooksScreen extends StatelessWidget {
  const NotebooksScreen({super.key});

  Future<void> _create(BuildContext context) async {
    final _NotebookDraft? draft = await showDialog<_NotebookDraft>(
      context: context,
      builder: (_) => const _NotebookDialog(),
    );
    if (draft == null || !context.mounted) return;
    await context.read<NotebooksProvider>().create(
          name: draft.name,
          colorValue: draft.colorValue,
          iconCodePoint: draft.iconCodePoint,
        );
  }

  Future<void> _rename(BuildContext context, Notebook notebook) async {
    final _NotebookDraft? draft = await showDialog<_NotebookDraft>(
      context: context,
      builder: (_) => _NotebookDialog(initial: notebook),
    );
    if (draft == null || !context.mounted) return;
    await context.read<NotebooksProvider>().rename(notebook, draft.name);
  }

  Future<void> _delete(BuildContext context, Notebook notebook) async {
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Delete notebook?'),
        content: Text(
          '\u201c${notebook.name}\u201d will be removed. Its notes are kept and moved '
          'to \u201cNo notebook\u201d.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await context.read<NotebooksProvider>().delete(notebook);
    }
  }

  @override
  Widget build(BuildContext context) {
    final NotebooksProvider provider = context.watch<NotebooksProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Notebooks')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _create(context),
        icon: const Icon(Icons.create_new_folder_outlined),
        label: const Text('New notebook'),
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.items.isEmpty
              ? EmptyState(
                  icon: Icons.menu_book_outlined,
                  title: 'No notebooks yet',
                  message: 'Group related notes into notebooks.',
                  actionLabel: 'Create notebook',
                  onAction: () => _create(context),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 240,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.35,
                  ),
                  itemCount: provider.items.length,
                  itemBuilder: (BuildContext context, int i) {
                    final Notebook nb = provider.items[i];
                    return _NotebookTile(
                      notebook: nb,
                      count: provider.countFor(nb.id ?? -1),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => NotebookDetailScreen(notebook: nb),
                        ),
                      ),
                      onRename: () => _rename(context, nb),
                      onDelete: () => _delete(context, nb),
                    );
                  },
                ),
    );
  }
}

class _NotebookTile extends StatelessWidget {
  const _NotebookTile({
    required this.notebook,
    required this.count,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  final Notebook notebook;
  final int count;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color bg = isDark
        ? Color.alphaBlend(
            notebook.color.withOpacity(0.16), const Color(0xFF181B22))
        : Color.alphaBlend(
            notebook.color.withOpacity(0.12), Colors.white);

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: notebook.color.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(notebook.icon, color: notebook.color, size: 22),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_horiz_rounded, size: 20),
                    onSelected: (String v) {
                      if (v == 'rename') onRename();
                      if (v == 'delete') onDelete();
                    },
                    itemBuilder: (_) => const <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                          value: 'rename', child: Text('Rename')),
                      PopupMenuItem<String>(
                          value: 'delete', child: Text('Delete')),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              Text(
                notebook.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                '$count ${count == 1 ? 'note' : 'notes'}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotebookDraft {
  const _NotebookDraft(this.name, this.colorValue, this.iconCodePoint);
  final String name;
  final int colorValue;
  final int iconCodePoint;
}

class _NotebookDialog extends StatefulWidget {
  const _NotebookDialog({this.initial});
  final Notebook? initial;

  @override
  State<_NotebookDialog> createState() => _NotebookDialogState();
}

class _NotebookDialogState extends State<_NotebookDialog> {
  late final TextEditingController _controller;
  late int _color;
  late int _icon;

  static const List<int> _colors = <int>[
    0xFF6366F1,
    0xFF0EA5E9,
    0xFF10B981,
    0xFFF59E0B,
    0xFFEF4444,
    0xFFEC4899,
    0xFF8B5CF6,
    0xFF64748B,
  ];

  static const List<int> _icons = <int>[
    0xe0b9, // book
    0xe0c8, // work
    0xe1bd, // lightbulb
    0xe87d, // favorite
    0xe8b6, // school
    0xe02c, // home
    0xe3c9, // flight
    0xe548, // fitness
  ];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial?.name ?? '');
    _color = widget.initial?.colorValue ?? _colors.first;
    _icon = widget.initial?.iconCodePoint ?? _icons.first;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initial == null ? 'New notebook' : 'Rename notebook'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'Notebook name'),
            ),
            const SizedBox(height: 20),
            const Text('Colour', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _colors.map((int c) {
                final bool selected = _color == c;
                return GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Color(c),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? Colors.black54 : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                    child: selected
                        ? const Icon(Icons.check, size: 18, color: Colors.white)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            const Text('Icon', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _icons.map((int code) {
                final bool selected = _icon == code;
                return GestureDetector(
                  onTap: () => setState(() => _icon = code),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: selected
                          ? Color(_color).withOpacity(0.18)
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? Color(_color) : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Icon(
                      IconData(code, fontFamily: 'MaterialIcons'),
                      size: 20,
                      color: selected
                          ? Color(_color)
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final String name = _controller.text.trim();
            if (name.isEmpty) return;
            Navigator.pop(context, _NotebookDraft(name, _color, _icon));
          },
          child: Text(widget.initial == null ? 'Create' : 'Save'),
        ),
      ],
    );
  }
}
