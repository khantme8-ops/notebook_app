import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/date_formatter.dart';
import '../../data/models/note.dart';
import '../../providers/notes_provider.dart';
import '../../widgets/empty_state.dart';

/// Deleted notes, with restore and permanent delete.
class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final NotesProvider notes = context.watch<NotesProvider>();
    final List<Note> trashed = notes.trashed;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trash'),
        actions: <Widget>[
          if (trashed.isNotEmpty)
            TextButton(
              onPressed: () async {
                final bool? ok = await showDialog<bool>(
                  context: context,
                  builder: (BuildContext ctx) => AlertDialog(
                    title: const Text('Empty trash?'),
                    content: const Text(
                        'All notes in the trash will be deleted permanently.'),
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
              child: const Text('Empty'),
            ),
        ],
      ),
      body: trashed.isEmpty
          ? const EmptyState(
              icon: Icons.delete_outline_rounded,
              title: 'Trash is empty',
              message: 'Deleted notes will appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: trashed.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (BuildContext context, int i) {
                final Note note = trashed[i];
                return Card(
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    title: Text(
                      note.title.trim().isEmpty ? 'Untitled note' : note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      note.deletedAt == null
                          ? 'Deleted'
                          : 'Deleted ${DateFormatter.relative(note.deletedAt!)}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        IconButton(
                          tooltip: 'Restore',
                          icon: const Icon(Icons.restore_rounded),
                          onPressed: () => notes.restore(note),
                        ),
                        IconButton(
                          tooltip: 'Delete permanently',
                          icon: Icon(Icons.delete_forever_rounded,
                              color: Theme.of(context).colorScheme.error),
                          onPressed: () => notes.deletePermanently(note),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
