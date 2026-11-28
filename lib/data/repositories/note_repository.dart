import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/note.dart';

/// All persistence for [Note] objects.
class NoteRepository {
  NoteRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  final AppDatabase _db;

  Future<Database> get _database => _db.database;

  Future<List<Note>> getAll({
    bool includeTrashed = false,
    bool includeArchived = false,
  }) async {
    final Database db = await _database;
    final List<String> where = <String>[];
    if (!includeTrashed) where.add('is_trashed = 0');
    if (!includeArchived) where.add('is_archived = 0');

    final List<Map<String, Object?>> rows = await db.query(
      'notes',
      where: where.isEmpty ? null : where.join(' AND '),
      orderBy: 'is_pinned DESC, updated_at DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<List<Note>> getByNotebook(int notebookId) async {
    final Database db = await _database;
    final List<Map<String, Object?>> rows = await db.query(
      'notes',
      where: 'notebook_id = ? AND is_trashed = 0',
      whereArgs: <Object?>[notebookId],
      orderBy: 'is_pinned DESC, updated_at DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<List<Note>> getTrashed() async {
    final Database db = await _database;
    final List<Map<String, Object?>> rows = await db.query(
      'notes',
      where: 'is_trashed = 1',
      orderBy: 'deleted_at DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<List<Note>> getArchived() async {
    final Database db = await _database;
    final List<Map<String, Object?>> rows = await db.query(
      'notes',
      where: 'is_archived = 1 AND is_trashed = 0',
      orderBy: 'updated_at DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<List<Note>> search(String query) async {
    final String q = query.trim();
    if (q.isEmpty) return <Note>[];
    final Database db = await _database;
    final String like = '%$q%';
    final List<Map<String, Object?>> rows = await db.query(
      'notes',
      where: 'is_trashed = 0 AND (title LIKE ? OR content LIKE ? OR tags LIKE ?)',
      whereArgs: <Object?>[like, like, like],
      orderBy: 'is_pinned DESC, updated_at DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<Note?> getById(int id) async {
    final Database db = await _database;
    final List<Map<String, Object?>> rows =
        await db.query('notes', where: 'id = ?', whereArgs: <Object?>[id]);
    if (rows.isEmpty) return null;
    return Note.fromMap(rows.first);
  }

  Future<Note> insert(Note note) async {
    final Database db = await _database;
    final int id = await db.insert('notes', note.toMap());
    return note.copyWith(id: id);
  }

  Future<void> update(Note note) async {
    if (note.id == null) return;
    final Database db = await _database;
    await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[note.id],
    );
  }

  Future<void> moveToTrash(int id) async {
    final Database db = await _database;
    await db.update(
      'notes',
      <String, Object?>{
        'is_trashed': 1,
        'is_pinned': 0,
        'deleted_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> restore(int id) async {
    final Database db = await _database;
    await db.update(
      'notes',
      <String, Object?>{'is_trashed': 0, 'deleted_at': null},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> deletePermanently(int id) async {
    final Database db = await _database;
    await db.delete('notes', where: 'id = ?', whereArgs: <Object?>[id]);
  }

  Future<void> emptyTrash() async {
    final Database db = await _database;
    await db.delete('notes', where: 'is_trashed = 1');
  }

  Future<int> countInNotebook(int notebookId) async {
    final Database db = await _database;
    final List<Map<String, Object?>> rows = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM notes WHERE notebook_id = ? AND is_trashed = 0',
      <Object?>[notebookId],
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }
}
