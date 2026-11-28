import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/note.dart';
import '../../providers/notebooks_provider.dart';
import '../../providers/notes_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/note_actions_sheet.dart';
import '../../widgets/note_card.dart';
import '../developer/developer_connect_screen.dart';
import '../trash/trash_screen.dart';
import 'note_editor_screen.dart';

/// Main notes list with filter chips.
class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  Future<void> _openEditor(BuildContext context, Note note) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NoteEditorScreen(note: note),
      ),
    );
  }

  Future<void> _createNote(BuildContext context) async {
    final NotesProvider notes = context.read<NotesProvider>();
    final Note note = await notes.createNote();
    if (!context.mounted) return;
    await _openEditor(context, note);
  }

  @override
  Widget build(BuildContext context) {
    final NotesProvider notes = context.watch<NotesProvider>();
    final NotebooksProvider notebooks = context.watch<NotebooksProvider>();
    final List<Note> visible = notes.visibleNotes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Developer Connect',
            icon: const Icon(Icons.person_pin_circle_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const DeveloperConnectScreen(),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Trash',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const TrashScreen()),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createNote(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New note'),
      ),
      body: Column(
        children: <Widget>[
          _FilterBar(notes: notes),
          Expanded(
            child: notes.loading
                ? const Center(child: CircularProgressIndicator())
                : visible.isEmpty
                    ? EmptyState(
                        icon: Icons.note_alt_outlined,
                        title: notes.query.isNotEmpty
                            ? 'No matching notes'
                            : 'No notes yet',
                        message: notes.query.isNotEmpty
                            ? 'Try a different search term.'
                            : 'Tap \u201cNew note\u201d to capture your first idea.',
                        actionLabel:
                            notes.query.isNotEmpty ? null : 'Create a note',
                        onAction: notes.query.isNotEmpty
                            ? null
                            : () => _createNote(context),
                      )
                    : RefreshIndicator(
                        onRefresh: notes.refresh,
                        child: ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                          itemCount: visible.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (BuildContext context, int i) {
                            final Note note = visible[i];
                            return NoteCard(
                              note: note,
                              notebookName:
                                  notebooks.byId(note.notebookId)?.name,
                              onTap: () => _openEditor(context, note),
                              onLongPress: () => showNoteActions(
                                context,
                                note,
                                onEdit: () => _openEditor(context, note),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.notes});

  final NotesProvider notes;

  @override
  Widget build(BuildContext context) {
    final List<(NoteFilter, String, IconData)> filters =
        <(NoteFilter, String, IconData)>[
      (NoteFilter.all, 'All', Icons.notes_rounded),
      (NoteFilter.pinned, 'Pinned', Icons.push_pin_outlined),
      (NoteFilter.favorites, 'Favourites', Icons.star_outline_rounded),
      (NoteFilter.archived, 'Archived', Icons.archive_outlined),
    ];

    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: filters.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int i) {
          final (NoteFilter filter, String label, IconData icon) = filters[i];
          final bool selected = notes.filter == filter;
          return FilterChip(
            selected: selected,
            showCheckmark: false,
            avatar: Icon(icon,
                size: 16,
                color: selected
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurfaceVariant),
            label: Text(label),
            labelStyle: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context).colorScheme.onSurface,
            ),
            selectedColor: Theme.of(context).colorScheme.primary,
            backgroundColor: Theme.of(context).cardTheme.color,
            onSelected: (_) => notes.setFilter(filter),
          );
        },
      ),
    );
  }
}
