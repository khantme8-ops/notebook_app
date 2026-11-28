import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/note.dart';
import '../../data/models/notebook.dart';
import '../../providers/notebooks_provider.dart';
import '../../providers/notes_provider.dart';

/// Full-screen Markdown editor with autosave and live preview.
class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, required this.note});

  final Note note;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late final FocusNode _bodyFocus;

  late Note _note;
  Timer? _debounce;
  bool _preview = false;
  bool _dirty = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _note = widget.note;
    _titleController = TextEditingController(text: _note.title);
    _bodyController = TextEditingController(text: _note.content);
    _bodyFocus = FocusNode();
    _titleController.addListener(_onChanged);
    _bodyController.addListener(_onChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _titleController.dispose();
    _bodyController.dispose();
    _bodyFocus.dispose();
    super.dispose();
  }

  void _onChanged() {
    _dirty = true;
    _debounce?.cancel();
    _debounce = Timer(AppConstants.autosaveDebounce, _save);
  }

  Future<void> _save({bool force = false}) async {
    if (!mounted) return;
    if ((!_dirty && !force) || _saving) return;
    _saving = true;
    final Note updated = _note.copyWith(
      title: _titleController.text,
      content: _bodyController.text,
    );
    await context.read<NotesProvider>().saveNote(updated);
    _note = updated;
    _dirty = false;
    _saving = false;
    if (mounted) setState(() {});
  }

  Future<void> _close() async {
    _debounce?.cancel();
    await _save();
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pickColor() async {
    final int? picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Note colour',
                    style: Theme.of(ctx).textTheme.titleMedium),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: List<Widget>.generate(
                    AppConstants.noteColors.length,
                    (int i) {
                      final int value = AppConstants.noteColors[i];
                      final bool selected = _note.colorValue == value;
                      return GestureDetector(
                        onTap: () => Navigator.pop(ctx, value),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Color(value),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: selected
                                  ? Theme.of(ctx).colorScheme.primary
                                  : Colors.black12,
                              width: selected ? 3 : 1,
                            ),
                          ),
                          child: selected
                              ? Icon(Icons.check_rounded,
                                  size: 20,
                                  color: Theme.of(ctx).colorScheme.primary)
                              : null,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null) {
      setState(() => _note = _note.copyWith(colorValue: picked));
      await _save(force: true);
    }
  }

  Future<void> _pickNotebook() async {
    final NotebooksProvider notebooks = context.read<NotebooksProvider>();
    final int? picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext ctx) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.inbox_outlined),
                title: const Text('No notebook'),
                trailing: _note.notebookId == null
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () => Navigator.pop(ctx, -1),
              ),
              const Divider(height: 1),
              ...notebooks.items.map(
                (Notebook nb) => ListTile(
                  leading: Icon(nb.icon, color: nb.color),
                  title: Text(nb.name),
                  trailing: _note.notebookId == nb.id
                      ? const Icon(Icons.check_rounded)
                      : null,
                  onTap: () => Navigator.pop(ctx, nb.id),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (picked == null) return;
    setState(() {
      _note = picked == -1
          ? _note.copyWith(clearNotebook: true)
          : _note.copyWith(notebookId: picked);
    });
    await _save(force: true);
  }

  Future<void> _editTags() async {
    final TextEditingController controller =
        TextEditingController(text: _note.tags.join(', '));
    final String? result = await showDialog<String>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Tags'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'work, ideas, urgent',
            helperText: 'Separate tags with commas',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      final List<String> tags = result
          .split(',')
          .map((String t) => t.trim())
          .where((String t) => t.isNotEmpty)
          .toList();
      setState(() => _note = _note.copyWith(tags: tags));
      await _save(force: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final NotebooksProvider notebooks = context.watch<NotebooksProvider>();
    final Notebook? notebook = notebooks.byId(_note.notebookId);

    final Color bg = isDark
        ? Color.alphaBlend(
            _note.color.withOpacity(0.06), const Color(0xFF0F1115))
        : _note.color;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) async {
        if (didPop) return;
        await _close();
      },
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: _close,
          ),
          title: Text(
            _saving ? 'Saving\u2026' : 'Edited ${DateFormatter.relative(_note.updatedAt)}',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          actions: <Widget>[
            IconButton(
              tooltip: _preview ? 'Edit' : 'Preview',
              icon: Icon(_preview
                  ? Icons.edit_outlined
                  : Icons.visibility_outlined),
              onPressed: () => setState(() => _preview = !_preview),
            ),
            IconButton(
              tooltip: _note.isPinned ? 'Unpin' : 'Pin',
              icon: Icon(_note.isPinned
                  ? Icons.push_pin
                  : Icons.push_pin_outlined),
              onPressed: () async {
                await context.read<NotesProvider>().togglePin(_note);
                setState(() =>
                    _note = _note.copyWith(isPinned: !_note.isPinned));
              },
            ),
            PopupMenuButton<String>(
              onSelected: (String value) async {
                switch (value) {
                  case 'favorite':
                    await context.read<NotesProvider>().toggleFavorite(_note);
                    setState(() => _note =
                        _note.copyWith(isFavorite: !_note.isFavorite));
                    break;
                  case 'archive':
                    await context.read<NotesProvider>().toggleArchive(_note);
                    if (mounted) Navigator.of(context).pop();
                    break;
                  case 'trash':
                    await context.read<NotesProvider>().moveToTrash(_note);
                    if (mounted) Navigator.of(context).pop();
                    break;
                }
              },
              itemBuilder: (_) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'favorite',
                  child: Text(_note.isFavorite
                      ? 'Remove favourite'
                      : 'Add to favourites'),
                ),
                PopupMenuItem<String>(
                  value: 'archive',
                  child: Text(_note.isArchived ? 'Unarchive' : 'Archive'),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem<String>(
                  value: 'trash',
                  child: Text('Move to trash'),
                ),
              ],
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: <Widget>[
              Expanded(
                child: _preview
                    ? _buildPreview(theme)
                    : _buildEditor(theme),
              ),
              _buildToolbar(theme, notebook),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditor(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          TextField(
            controller: _titleController,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
            maxLines: null,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Title',
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            DateFormatter.full(_note.createdAt),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _bodyController,
            focusNode: _bodyFocus,
            maxLines: null,
            minLines: 12,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
            decoration: const InputDecoration(
              hintText: 'Start writing\u2026 Markdown is supported.',
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _titleController.text.trim().isEmpty
                ? 'Untitled note'
                : _titleController.text,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          MarkdownBody(
            data: _bodyController.text.isEmpty
                ? '_Nothing to preview yet._'
                : _bodyController.text,
            selectable: true,
            styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
              p: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
              h1: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
              h2: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
              blockquoteDecoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(8),
                border: Border(
                  left: BorderSide(
                      color: theme.colorScheme.primary, width: 3),
                ),
              ),
              code: TextStyle(
                fontFamily: 'monospace',
                backgroundColor: theme.colorScheme.primary.withOpacity(0.08),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToolbar(ThemeData theme, Notebook? notebook) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.cardTheme.color,
        border: Border(
          top: BorderSide(
            color: theme.dividerTheme.color ?? Colors.black12,
          ),
        ),
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            tooltip: 'Colour',
            icon: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: _note.color,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black12),
              ),
            ),
            onPressed: _pickColor,
          ),
          IconButton(
            tooltip: 'Notebook',
            icon: Icon(notebook?.icon ?? Icons.inbox_outlined,
                color: notebook?.color),
            onPressed: _pickNotebook,
          ),
          IconButton(
            tooltip: 'Tags',
            icon: Badge(
              isLabelVisible: _note.tags.isNotEmpty,
              label: Text('${_note.tags.length}'),
              child: const Icon(Icons.sell_outlined),
            ),
            onPressed: _editTags,
          ),
          const Spacer(),
          if (_note.tags.isNotEmpty)
            Flexible(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Row(
                  children: _note.tags
                      .map((String t) => Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Chip(
                              label: Text(t),
                              visualDensity: VisualDensity.compact,
                              labelStyle: theme.textTheme.labelSmall,
                            ),
                          ))
                      .toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
