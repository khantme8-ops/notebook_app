import 'package:flutter/foundation.dart';

import '../data/models/note.dart';
import '../data/repositories/note_repository.dart';

enum NoteFilter { all, pinned, favorites, archived }

/// Single source of truth for notes in the UI.
class NotesProvider extends ChangeNotifier {
  NotesProvider({NoteRepository? repository})
      : _repo = repository ?? NoteRepository();

  final NoteRepository _repo;

  List<Note> _notes = <Note>[];
  List<Note> _trashed = <Note>[];
  bool _loading = true;
  String _query = '';
  NoteFilter _filter = NoteFilter.all;
  int? _notebookFilter;

  List<Note> get notes => _notes;
  List<Note> get trashed => _trashed;
  bool get loading => _loading;
  String get query => _query;
  NoteFilter get filter => _filter;
  int? get notebookFilter => _notebookFilter;

  /// Notes after applying the active filter and search query.
  List<Note> get visibleNotes {
    Iterable<Note> result = _notes;

    switch (_filter) {
      case NoteFilter.all:
        result = result.where((Note n) => !n.isArchived);
        break;
      case NoteFilter.pinned:
        result = result.where((Note n) => n.isPinned && !n.isArchived);
        break;
      case NoteFilter.favorites:
        result = result.where((Note n) => n.isFavorite && !n.isArchived);
        break;
      case NoteFilter.archived:
        result = result.where((Note n) => n.isArchived);
        break;
    }

    if (_notebookFilter != null) {
      result = result.where((Note n) => n.notebookId == _notebookFilter);
    }

    if (_query.trim().isNotEmpty) {
      final String q = _query.toLowerCase();
      result = result.where((Note n) =>
          n.title.toLowerCase().contains(q) ||
          n.content.toLowerCase().contains(q) ||
          n.tags.any((String t) => t.toLowerCase().contains(q)));
    }

    final List<Note> list = result.toList()
      ..sort((Note a, Note b) {
        if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
    return list;
  }

  int get pinnedCount => _notes.where((Note n) => n.isPinned).length;
  int get favoriteCount => _notes.where((Note n) => n.isFavorite).length;
  int get archivedCount => _notes.where((Note n) => n.isArchived).length;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _notes = await _repo.getAll(includeArchived: true);
    _trashed = await _repo.getTrashed();
    _loading = false;
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setFilter(NoteFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  void setNotebookFilter(int? notebookId) {
    _notebookFilter = notebookId;
    notifyListeners();
  }

  Future<Note> createNote({int? notebookId, int colorValue = 0xFFFDF6E3}) async {
    final DateTime now = DateTime.now();
    final Note draft = Note(
      title: '',
      content: '',
      notebookId: notebookId,
      colorValue: colorValue,
      createdAt: now,
      updatedAt: now,
    );
    final Note saved = await _repo.insert(draft);
    _notes = <Note>[saved, ..._notes];
    notifyListeners();
    return saved;
  }

  Future<void> saveNote(Note note) async {
    final Note updated = note.copyWith(updatedAt: DateTime.now());
    await _repo.update(updated);
    final int index = _notes.indexWhere((Note n) => n.id == updated.id);
    if (index != -1) {
      _notes[index] = updated;
    } else {
      _notes = <Note>[updated, ..._notes];
    }
    notifyListeners();
  }

  Future<void> togglePin(Note note) async {
    await saveNote(note.copyWith(isPinned: !note.isPinned));
  }

  Future<void> toggleFavorite(Note note) async {
    await saveNote(note.copyWith(isFavorite: !note.isFavorite));
  }

  Future<void> toggleArchive(Note note) async {
    await saveNote(note.copyWith(isArchived: !note.isArchived));
  }

  Future<void> moveToTrash(Note note) async {
    if (note.id == null) return;
    await _repo.moveToTrash(note.id!);
    _notes = _notes.where((Note n) => n.id != note.id).toList();
    _trashed = await _repo.getTrashed();
    notifyListeners();
  }

  Future<void> restore(Note note) async {
    if (note.id == null) return;
    await _repo.restore(note.id!);
    _trashed = _trashed.where((Note n) => n.id != note.id).toList();
    _notes = await _repo.getAll(includeArchived: true);
    notifyListeners();
  }

  Future<void> deletePermanently(Note note) async {
    if (note.id == null) return;
    await _repo.deletePermanently(note.id!);
    _trashed = _trashed.where((Note n) => n.id != note.id).toList();
    notifyListeners();
  }

  Future<void> emptyTrash() async {
    await _repo.emptyTrash();
    _trashed = <Note>[];
    notifyListeners();
  }

  Future<void> refresh() => load();
}
