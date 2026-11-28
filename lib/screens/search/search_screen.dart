import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/note.dart';
import '../../providers/notebooks_provider.dart';
import '../../providers/notes_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/note_card.dart';
import '../notes/note_editor_screen.dart';

/// Full-text search across titles, bodies and tags.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final NotesProvider notes = context.watch<NotesProvider>();
    final NotebooksProvider notebooks = context.watch<NotebooksProvider>();

    final List<Note> results = _query.trim().isEmpty
        ? <Note>[]
        : notes.notes
            .where((Note n) =>
                !n.isTrashed &&
                (n.title.toLowerCase().contains(_query.toLowerCase()) ||
                    n.content.toLowerCase().contains(_query.toLowerCase()) ||
                    n.tags.any((String t) =>
                        t.toLowerCase().contains(_query.toLowerCase()))))
            .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              controller: _controller,
              autofocus: false,
              onChanged: (String v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search notes, tags\u2026',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: _query.trim().isEmpty
                ? const EmptyState(
                    icon: Icons.search_rounded,
                    title: 'Search your notes',
                    message: 'Find notes by title, content or tag.',
                  )
                : results.isEmpty
                    ? EmptyState(
                        icon: Icons.search_off_rounded,
                        title: 'No results',
                        message: 'Nothing matched \u201c$_query\u201d.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        itemCount: results.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (BuildContext context, int i) {
                          final Note note = results[i];
                          return NoteCard(
                            note: note,
                            compact: true,
                            notebookName:
                                notebooks.byId(note.notebookId)?.name,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => NoteEditorScreen(note: note),
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
