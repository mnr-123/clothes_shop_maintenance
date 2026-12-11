import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

/// Reads and writes simple settings (name = value) in the app_settings table.
class SettingsRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<String?> get(String key) async {
    final Database db = await _db;
    final rows = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [key],
    );
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> set(String key, String value) async {
    final Database db = await _db;
    await db.insert(
      'app_settings',
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
