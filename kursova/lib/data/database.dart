import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'db_factory_stub.dart'
    if (dart.library.js_interop) 'db_factory_web.dart';

class AppDatabase {
  AppDatabase._();
  static final instance = AppDatabase._();

  static const fileName = 'krok.db';
  static const version = 1;

  Database? _db;

  Database get db {
    final d = _db;
    if (d == null) throw StateError('Базу даних ще не відкрито');
    return d;
  }

  Future<void> open() async {
    if (_db != null) return;
    final factory = platformDatabaseFactory();
    final dir = await factory.getDatabasesPath();
    _db = await factory.openDatabase(
      p.join(dir, fileName),
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _create,
      ),
    );
  }

  static Future<void> _create(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE users (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        name          TEXT    NOT NULL CHECK (length(name) BETWEEN 1 AND 40),
        email         TEXT    NOT NULL UNIQUE COLLATE NOCASE,
        password_hash TEXT    NOT NULL,
        salt          TEXT    NOT NULL,
        created_at    TEXT    NOT NULL
      )''');
    batch.execute('''
      CREATE TABLE session (
        id         INTEGER PRIMARY KEY CHECK (id = 1),
        user_id    INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        started_at TEXT    NOT NULL
      )''');
    batch.execute('''
      CREATE TABLE habits (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id     INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        title       TEXT    NOT NULL CHECK (length(title) BETWEEN 1 AND 40),
        icon        INTEGER NOT NULL,
        color       INTEGER NOT NULL,
        goal_count  INTEGER NOT NULL CHECK (goal_count BETWEEN 1 AND 31),
        goal_period TEXT    NOT NULL CHECK (goal_period IN ('day','week','month')),
        created_at  TEXT    NOT NULL
      )''');
    batch.execute('''
      CREATE TABLE entries (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id   INTEGER NOT NULL REFERENCES habits(id) ON DELETE CASCADE,
        day        TEXT    NOT NULL,
        status     INTEGER NOT NULL CHECK (status IN (0, 1)),
        updated_at TEXT    NOT NULL,
        UNIQUE (habit_id, day)
      )''');
    batch.execute('CREATE INDEX idx_habits_user ON habits(user_id)');
    batch.execute('CREATE INDEX idx_entries_day ON entries(day)');
    await batch.commit(noResult: true);
  }
}
