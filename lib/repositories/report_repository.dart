import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

/// Reads the raw rows that reports are built from.
class ReportRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  /// One row per invoice since a date.
  Future<List<Map<String, Object?>>> getSalesRows(DateTime since) async {
    final Database db = await _db;
    return db.rawQuery('''
      SELECT s.created_at, s.total, s.is_paid,
        (SELECT COALESCE(SUM(quantity), 0) FROM sale_items
          WHERE sale_id = s.id) AS item_count
      FROM sales s
      WHERE s.created_at >= ?''', [since.toIso8601String()]);
  }

  /// One row per sold item since a date, with the category name.
  Future<List<Map<String, Object?>>> getItemRows(DateTime since) async {
    final Database db = await _db;
    return db.rawQuery('''
      SELECT si.product_name, si.quantity, si.unit_price,
             COALESCE(c.name, 'Other') AS category_name
      FROM sale_items si
      JOIN sales s ON s.id = si.sale_id
      LEFT JOIN products p ON p.id = si.product_id
      LEFT JOIN categories c ON c.id = p.category_id
      WHERE s.created_at >= ?''', [since.toIso8601String()]);
  }
}
