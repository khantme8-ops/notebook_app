import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/note.dart';
import '../../data/models/notebook.dart';
import '../../providers/notebooks_provider.dart';
import '../../providers/notes_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/note_actions_sheet.dart';
import '../../widgets/note_card.dart';
import '../notes/note_editor_screen.dart';

/// Notes contained in a single notebook.
class NotebookDetailScreen extends StatelessWidget {
  const NotebookDetailScreen({super.key, required this.notebook});

  final Notebook notebook;

  @override
  Widget build(BuildContext context) {
    final NotesProvider notes = context.watch<NotesProvider>();
    final List<Note> items = notes.notes
        .where((Note n) => n.notebookId == notebook.id && !n.isTrashed)
        .toList()
      ..sort((Note a, Note b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            Icon(notebook.icon, color: notebook.color, size: 20),
            const SizedBox(width: 8),
            Flexible(child: Text(notebook.name)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final Note note =
              await notes.createNote(notebookId: notebook.id);
          if (!context.mounted) return;
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => NoteEditorScreen(note: note),
            ),
          );
        },
        child: const Icon(Icons.add_rounded),
      ),
      body: items.isEmpty
          ? EmptyState(
              icon: Icons.note_add_outlined,
              title: 'This notebook is empty',
              message: 'Add your first note to \u201c${notebook.name}\u201d.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (BuildContext context, int i) {
                final Note note = items[i];
                return NoteCard(
                  note: note,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => NoteEditorScreen(note: note),
                    ),
                  ),
                  onLongPress: () => showNoteActions(context, note),
                );
              },
            ),
    );
  }
}
