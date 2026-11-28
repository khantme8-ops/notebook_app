import 'package:flutter/foundation.dart';

import '../data/models/notebook.dart';
import '../data/repositories/notebook_repository.dart';
import '../data/repositories/note_repository.dart';

/// Holds notebooks plus their note counts.
class NotebooksProvider extends ChangeNotifier {
  NotebooksProvider({
    NotebookRepository? notebookRepository,
    NoteRepository? noteRepository,
  })  : _notebooks = notebookRepository ?? NotebookRepository(),
        _notes = noteRepository ?? NoteRepository();

  final NotebookRepository _notebooks;
  final NoteRepository _notes;

  List<Notebook> _items = <Notebook>[];
  Map<int, int> _counts = <int, int>{};
  bool _loading = true;

  List<Notebook> get items => _items;
  bool get loading => _loading;
  int countFor(int notebookId) => _counts[notebookId] ?? 0;

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    _items = await _notebooks.getAll();
    final Map<int, int> counts = <int, int>{};
    for (final Notebook nb in _items) {
      if (nb.id != null) counts[nb.id!] = await _notes.countInNotebook(nb.id!);
    }
    _counts = counts;
    _loading = false;
    notifyListeners();
  }

  Future<Notebook> create({
    required String name,
    int colorValue = 0xFF6366F1,
    int iconCodePoint = 0xe0b9,
  }) async {
    final DateTime now = DateTime.now();
    final Notebook draft = Notebook(
      name: name.trim().isEmpty ? 'Untitled notebook' : name.trim(),
      colorValue: colorValue,
      iconCodePoint: iconCodePoint,
      createdAt: now,
      updatedAt: now,
    );
    final Notebook saved = await _notebooks.insert(draft);
    _items = <Notebook>[saved, ..._items];
    if (saved.id != null) _counts[saved.id!] = 0;
    notifyListeners();
    return saved;
  }

  Future<void> rename(Notebook notebook, String name) async {
    final Notebook updated = notebook.copyWith(
      name: name.trim().isEmpty ? notebook.name : name.trim(),
      updatedAt: DateTime.now(),
    );
    await _notebooks.update(updated);
    final int i = _items.indexWhere((Notebook n) => n.id == updated.id);
    if (i != -1) _items[i] = updated;
    notifyListeners();
  }

  Future<void> delete(Notebook notebook) async {
    if (notebook.id == null) return;
    await _notebooks.delete(notebook.id!);
    _items = _items.where((Notebook n) => n.id != notebook.id).toList();
    _counts.remove(notebook.id);
    notifyListeners();
  }

  Notebook? byId(int? id) {
    if (id == null) return null;
    for (final Notebook n in _items) {
      if (n.id == id) return n;
    }
    return null;
  }
}
