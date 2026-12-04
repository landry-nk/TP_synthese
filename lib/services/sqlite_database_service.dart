import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

import '../models/auth_user.dart';
import '../models/daily_log.dart';
import '../models/player_goal.dart';
import '../models/sport_event.dart';
import 'database_service.dart';
import 'preferences_service.dart';

class SqliteDatabaseService implements DatabaseService {
  SqliteDatabaseService(this._preferences);

  final PreferencesService _preferences;
  late final Future<Database> _database = _openDatabase();

  int get _ownerId {
    final userId = _preferences.currentUser?.id;
    if (userId == null) {
      throw StateError('Une connexion est nécessaire pour accéder aux données.');
    }
    return userId;
  }

  Future<Database> _openDatabase() async {
    final databasePath = await getDatabasesPath();
    return openDatabase(
      path.join(databasePath, 'hoopslife.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE accounts (id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'display_name TEXT NOT NULL, email TEXT NOT NULL COLLATE NOCASE UNIQUE, '
          'password_hash TEXT NOT NULL, salt TEXT NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE events (id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'title TEXT NOT NULL, type TEXT NOT NULL, starts_at TEXT NOT NULL, '
          'location TEXT NOT NULL, notes TEXT NOT NULL, '
          'owner_id INTEGER NOT NULL)',
        );
        await db.execute(
          'CREATE TABLE daily_logs (date TEXT NOT NULL, '
          'sleep_hours REAL NOT NULL, water_ml INTEGER NOT NULL, '
          'owner_id INTEGER NOT NULL, PRIMARY KEY (date, owner_id))',
        );
        await db.execute(
          'CREATE TABLE goals (id INTEGER PRIMARY KEY AUTOINCREMENT, '
          'title TEXT NOT NULL, current_value REAL NOT NULL, '
          'target_value REAL NOT NULL, unit TEXT NOT NULL, due_date TEXT NOT NULL, '
          'owner_id INTEGER NOT NULL)',
        );
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            'CREATE TABLE accounts (id INTEGER PRIMARY KEY AUTOINCREMENT, '
            'display_name TEXT NOT NULL, email TEXT NOT NULL COLLATE NOCASE UNIQUE, '
            'password_hash TEXT NOT NULL, salt TEXT NOT NULL)',
          );
          await db.execute(
            'ALTER TABLE events ADD COLUMN owner_id INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'ALTER TABLE goals ADD COLUMN owner_id INTEGER NOT NULL DEFAULT 0',
          );
          await db.execute(
            'CREATE TABLE daily_logs_v2 (date TEXT NOT NULL, '
            'sleep_hours REAL NOT NULL, water_ml INTEGER NOT NULL, '
            'owner_id INTEGER NOT NULL, PRIMARY KEY (date, owner_id))',
          );
          await db.execute(
            'INSERT INTO daily_logs_v2 (date, sleep_hours, water_ml, owner_id) '
            'SELECT date, sleep_hours, water_ml, 0 FROM daily_logs',
          );
          await db.execute('DROP TABLE daily_logs');
          await db.execute('ALTER TABLE daily_logs_v2 RENAME TO daily_logs');
        }
      },
    );
  }

  @override
  Future<AccountRecord?> findAccountByEmail(String email) async {
    final db = await _database;
    final rows = await db.query(
      'accounts',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
      limit: 1,
    );
    return rows.isEmpty ? null : AccountRecord.fromMap(rows.first);
  }

  @override
  Future<int> createAccount(AccountRecord account) async {
    final db = await _database;
    return db.insert('accounts', account.toMap());
  }

  @override
  Future<List<SportEvent>> getEvents() async {
    final db = await _database;
    final rows = await db.query(
      'events',
      where: 'owner_id = ?',
      whereArgs: [_ownerId],
      orderBy: 'starts_at ASC',
    );
    return rows.map(SportEvent.fromMap).toList();
  }

  @override
  Future<int> saveEvent(SportEvent event) async {
    final db = await _database;
    final values = event.toMap()..['owner_id'] = _ownerId;
    return db.insert(
      'events',
      values,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteEvent(int id) async {
    final db = await _database;
    await db.delete(
      'events',
      where: 'id = ? AND owner_id = ?',
      whereArgs: [id, _ownerId],
    );
  }

  @override
  Future<DailyLog?> getDailyLog(DateTime date) async {
    final db = await _database;
    final rows = await db.query(
      'daily_logs',
      where: 'date = ? AND owner_id = ?',
      whereArgs: [_dateKey(date), _ownerId],
      limit: 1,
    );
    return rows.isEmpty ? null : DailyLog.fromMap(rows.first);
  }

  @override
  Future<void> saveDailyLog(DailyLog log) async {
    final db = await _database;
    final values = log.toMap()..['owner_id'] = _ownerId;
    await db.insert(
      'daily_logs',
      values,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<List<PlayerGoal>> getGoals() async {
    final db = await _database;
    final rows = await db.query(
      'goals',
      where: 'owner_id = ?',
      whereArgs: [_ownerId],
      orderBy: 'due_date ASC',
    );
    return rows.map(PlayerGoal.fromMap).toList();
  }

  @override
  Future<int> saveGoal(PlayerGoal goal) async {
    final db = await _database;
    final values = goal.toMap()..['owner_id'] = _ownerId;
    return db.insert(
      'goals',
      values,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteGoal(int id) async {
    final db = await _database;
    await db.delete(
      'goals',
      where: 'id = ? AND owner_id = ?',
      whereArgs: [id, _ownerId],
    );
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
