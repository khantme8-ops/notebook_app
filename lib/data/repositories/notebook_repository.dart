import 'package:sqflite/sqflite.dart';

import '../database/app_database.dart';
import '../models/notebook.dart';

/// Persistence for [Notebook] objects.
class NotebookRepository {
  NotebookRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  final AppDatabase _db;

  Future<Database> get _database => _db.database;

  Future<List<Notebook>> getAll() async {
    final Database db = await _database;
    final List<Map<String, Object?>> rows =
        await db.query('notebooks', orderBy: 'updated_at DESC');
    return rows.map(Notebook.fromMap).toList();
  }

  Future<Notebook?> getById(int id) async {
    final Database db = await _database;
    final List<Map<String, Object?>> rows = await db
        .query('notebooks', where: 'id = ?', whereArgs: <Object?>[id]);
    if (rows.isEmpty) return null;
    return Notebook.fromMap(rows.first);
  }

  Future<Notebook> insert(Notebook notebook) async {
    final Database db = await _database;
    final int id = await db.insert('notebooks', notebook.toMap());
    return notebook.copyWith(id: id);
  }

  Future<void> update(Notebook notebook) async {
    if (notebook.id == null) return;
    final Database db = await _database;
    await db.update(
      'notebooks',
      notebook.toMap(),
      where: 'id = ?',
      whereArgs: <Object?>[notebook.id],
    );
  }

  Future<void> delete(int id) async {
    final Database db = await _database;
    await db.delete('notebooks', where: 'id = ?', whereArgs: <Object?>[id]);
  }
}
