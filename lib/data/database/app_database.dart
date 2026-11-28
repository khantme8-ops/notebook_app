import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../core/constants/app_constants.dart';

/// Thin wrapper around the SQLite database. Owns schema creation and migration.
class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    return _db ??= await _open();
  }

  Future<Database> _open() async {
    final String dir = await getDatabasesPath();
    final String path = p.join(dir, AppConstants.dbName);
    return openDatabase(
      path,
      version: AppConstants.dbVersion,
      onConfigure: (Database db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE notebooks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        icon_code_point INTEGER NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE notes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL DEFAULT '',
        content TEXT NOT NULL DEFAULT '',
        notebook_id INTEGER,
        color_value INTEGER NOT NULL,
        is_pinned INTEGER NOT NULL DEFAULT 0,
        is_favorite INTEGER NOT NULL DEFAULT 0,
        is_archived INTEGER NOT NULL DEFAULT 0,
        is_trashed INTEGER NOT NULL DEFAULT 0,
        tags TEXT NOT NULL DEFAULT '',
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        deleted_at INTEGER,
        FOREIGN KEY (notebook_id) REFERENCES notebooks (id) ON DELETE SET NULL
      )
    ''');

    await db.execute('CREATE INDEX idx_notes_notebook ON notes (notebook_id)');
    await db.execute('CREATE INDEX idx_notes_updated ON notes (updated_at)');
    await db.execute('CREATE INDEX idx_notes_trashed ON notes (is_trashed)');

    await _seed(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Future migrations go here. Kept explicit so upgrades never lose data.
  }

  Future<void> _seed(Database db) async {
    final int now = DateTime.now().millisecondsSinceEpoch;
    final int personal = await db.insert('notebooks', <String, Object?>{
      'name': 'Personal',
      'color_value': 0xFF6366F1,
      'icon_code_point': 0xe0b9,
      'created_at': now,
      'updated_at': now,
    });
    final int work = await db.insert('notebooks', <String, Object?>{
      'name': 'Work',
      'color_value': 0xFF0EA5E9,
      'icon_code_point': 0xe0c8,
      'created_at': now,
      'updated_at': now,
    });

    await db.insert('notes', <String, Object?>{
      'title': 'Welcome to Notebook',
      'content': '# Welcome \ud83d\udc4b\n\n'
          'This is a **professional** note taking app built with Flutter.\n\n'
          '## What you can do\n'
          '- Create notebooks and colour-code your notes\n'
          '- Write in Markdown and preview it instantly\n'
          '- Pin, favourite, archive and search your notes\n'
          '- Everything is stored offline on your device\n\n'
          '> Tip: press the + button to start writing.',
      'notebook_id': personal,
      'color_value': 0xFFFDF6E3,
      'is_pinned': 1,
      'is_favorite': 1,
      'is_archived': 0,
      'is_trashed': 0,
      'tags': 'guide,start',
      'created_at': now,
      'updated_at': now,
    });

    await db.insert('notes', <String, Object?>{
      'title': 'Sprint planning',
      'content': '## Agenda\n1. Review last sprint\n2. Pick backlog items\n'
          '3. Estimate effort\n\n- [ ] Draft roadmap\n- [ ] Book meeting room',
      'notebook_id': work,
      'color_value': 0xFFEFF6FF,
      'is_pinned': 0,
      'is_favorite': 0,
      'is_archived': 0,
      'is_trashed': 0,
      'tags': 'work,planning',
      'created_at': now,
      'updated_at': now,
    });
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
