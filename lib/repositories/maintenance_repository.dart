import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';
import '../models/maintenance_record.dart';

/// All database work for maintenance records.
class MaintenanceRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  Future<List<MaintenanceRecord>> getAll() async {
    final Database db = await _db;
    final rows = await db.query('maintenance_records', orderBy: 'date DESC, id DESC');
    return rows.map(MaintenanceRecord.fromMap).toList();
  }

  Future<void> insert(MaintenanceRecord record) async {
    final Database db = await _db;
    await db.insert('maintenance_records', record.toMap());
  }

  Future<void> setDone(int id, bool isDone) async {
    final Database db = await _db;
    await db.update(
      'maintenance_records',
      {'is_done': isDone ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    final Database db = await _db;
    await db.delete('maintenance_records', where: 'id = ?', whereArgs: [id]);
  }
}
