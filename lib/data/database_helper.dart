import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Opens the database of the app. There is only one instance, so every
/// screen shares the same connection.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const _fileName = 'resonance.db';
  static const _version = 2;

  Future<Database>? _database;

  // Opens the file the first time and reuses it afterwards.
  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), _fileName);
    return openDatabase(
      path,
      version: _version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createTables,
      onUpgrade: _upgradeTables,
    );
  }

  // Runs only once, when the file does not exist yet.
  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        university TEXT NOT NULL,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE notebook (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        run INTEGER NOT NULL,
        event INTEGER NOT NULL,
        mass REAL NOT NULL,
        note TEXT NOT NULL,
        tag TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');
    await _createSettingsTable(db);
  }

  // Runs when the phone has an older version of the file. Accounts and notes
  // are kept, only the new table is added.
  Future<void> _upgradeTables(Database db, int oldVersion, int version) async {
    if (oldVersion < 2) await _createSettingsTable(db);
  }

  Future<void> _createSettingsTable(Database db) {
    return db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    final db = await _database;
    await db?.close();
    _database = null;
  }
}
