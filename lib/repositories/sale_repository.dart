import 'package:sqflite/sqflite.dart';

import '../core/utils/app_exception.dart';
import '../database/database_helper.dart';
import '../models/sale.dart';

/// All database work for sales and invoices.
class SaleRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  static const String _selectSales = '''
    SELECT s.*,
      (SELECT COALESCE(SUM(quantity), 0) FROM sale_items
        WHERE sale_id = s.id) AS item_count
    FROM sales s''';

  /// Saves an invoice, its items, lowers the stock and records the
  /// stock movements. Everything happens in ONE transaction: if any step
  /// fails, nothing is saved.
  Future<int> createSale({
    required String customerName,
    required bool isPaid,
    required int? userId,
    required List<SaleItem> items,
  }) async {
    final Database db = await _db;
    return db.transaction<int>((txn) async {
      final String now = DateTime.now().toIso8601String();
      double total = 0;

      for (final SaleItem item in items) {
        final rows = await txn.query(
          'products',
          columns: ['stock'],
          where: 'id = ?',
          whereArgs: [item.productId],
        );
        if (rows.isEmpty) {
          throw AppException('${item.productName} no longer exists.');
        }
        final int stock = rows.first['stock'] as int;
        if (stock < item.quantity) {
          throw AppException(
            'Not enough stock for ${item.productName}. Only $stock left.',
          );
        }
        total += item.lineTotal;
      }

      final int saleId = await txn.insert('sales', {
        'invoice_no': '',
        'customer_name': customerName,
        'total': total,
        'is_paid': isPaid ? 1 : 0,
        'created_at': now,
        'created_by': userId,
      });
      final String invoiceNo = 'INV-${1000 + saleId}';
      await txn.update(
        'sales',
        {'invoice_no': invoiceNo},
        where: 'id = ?',
        whereArgs: [saleId],
      );

      for (final SaleItem item in items) {
        await txn.insert('sale_items', {
          'sale_id': saleId,
          'product_id': item.productId,
          'product_name': item.productName,
          'unit_price': item.unitPrice,
          'quantity': item.quantity,
        });
        await txn.rawUpdate(
          'UPDATE products SET stock = stock - ? WHERE id = ?',
          [item.quantity, item.productId],
        );
        await txn.insert('stock_movements', {
          'product_id': item.productId,
          'product_name': item.productName,
          'change': -item.quantity,
          'reason': 'sale',
          'note': invoiceNo,
          'created_at': now,
        });
      }
      return saleId;
    });
  }

  Future<List<Sale>> getSales({int limit = 100}) async {
    final Database db = await _db;
    final rows = await db.rawQuery(
      '$_selectSales ORDER BY s.created_at DESC, s.id DESC LIMIT ?',
      [limit],
    );
    return rows.map((row) => Sale.fromMap(row)).toList();
  }

  /// One invoice including its items.
  Future<Sale?> getSale(int id) async {
    final Database db = await _db;
    final rows = await db.rawQuery('$_selectSales WHERE s.id = ?', [id]);
    if (rows.isEmpty) return null;
    final itemRows = await db.query(
      'sale_items',
      where: 'sale_id = ?',
      whereArgs: [id],
      orderBy: 'id',
    );
    return Sale.fromMap(
      rows.first,
      items: itemRows.map(SaleItem.fromMap).toList(),
    );
  }

  Future<void> markPaid(int id) async {
    final Database db = await _db;
    await db.update('sales', {'is_paid': 1}, where: 'id = ?', whereArgs: [id]);
  }

  /// Small rows (date, total, items) of all sales since a date.
  /// Used for today's numbers and the 7-day chart.
  Future<List<Map<String, Object?>>> getSummaryRows(DateTime since) async {
    final Database db = await _db;
    return db.rawQuery('''
      SELECT s.created_at, s.total,
        (SELECT COALESCE(SUM(quantity), 0) FROM sale_items
          WHERE sale_id = s.id) AS item_count
      FROM sales s
      WHERE s.created_at >= ?''', [since.toIso8601String()]);
  }
}
