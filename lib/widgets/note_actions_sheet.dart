import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/note.dart';
import '../providers/notes_provider.dart';

/// Bottom sheet with the common actions for a note.
Future<void> showNoteActions(
  BuildContext context,
  Note note, {
  VoidCallback? onEdit,
  VoidCallback? onDelete,
}) {
  final NotesProvider notes = context.read<NotesProvider>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (BuildContext ctx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(ctx);
                onEdit?.call();
              },
            ),
            ListTile(
              leading: Icon(note.isPinned
                  ? Icons.push_pin
                  : Icons.push_pin_outlined),
              title: Text(note.isPinned ? 'Unpin' : 'Pin to top'),
              onTap: () {
                notes.togglePin(note);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: Icon(note.isFavorite
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded),
              title: Text(note.isFavorite
                  ? 'Remove from favourites'
                  : 'Add to favourites'),
              onTap: () {
                notes.toggleFavorite(note);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: Icon(note.isArchived
                  ? Icons.unarchive_outlined
                  : Icons.archive_outlined),
              title: Text(note.isArchived ? 'Unarchive' : 'Archive'),
              onTap: () {
                notes.toggleArchive(note);
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline,
                  color: Theme.of(ctx).colorScheme.error),
              title: Text('Move to trash',
                  style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
              onTap: () {
                notes.moveToTrash(note);
                Navigator.pop(ctx);
                onDelete?.call();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}
