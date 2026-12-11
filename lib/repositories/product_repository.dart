import 'package:sqflite/sqflite.dart';

import '../core/utils/app_exception.dart';
import '../database/database_helper.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';

/// All database work for categories, products and stock changes.
class ProductRepository {
  Future<Database> get _db => DatabaseHelper.instance.database;

  static const String _selectProducts = '''
    SELECT p.*, c.name AS category_name, c.color AS category_color,
           c.icon AS category_icon
    FROM products p
    JOIN categories c ON c.id = p.category_id''';

  // ---------- Categories ----------

  Future<List<Category>> getCategories() async {
    final Database db = await _db;
    final rows = await db.query('categories', orderBy: 'name COLLATE NOCASE');
    return rows.map(Category.fromMap).toList();
  }

  Future<void> insertCategory(Category category) async {
    final Database db = await _db;
    try {
      await db.insert('categories', category.toMap());
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw AppException('A category named "${category.name}" already exists.');
      }
      rethrow;
    }
  }

  Future<void> updateCategory(Category category) async {
    final Database db = await _db;
    try {
      await db.update(
        'categories',
        category.toMap(),
        where: 'id = ?',
        whereArgs: [category.id],
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw AppException('A category named "${category.name}" already exists.');
      }
      rethrow;
    }
  }

  Future<void> deleteCategory(int id) async {
    final Database db = await _db;
    final int used = Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM products WHERE category_id = ?',
            [id],
          ),
        ) ??
        0;
    if (used > 0) {
      throw AppException(
        'This category has $used product(s). Move or delete them first.',
      );
    }
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Products ----------

  Future<List<Product>> getProducts() async {
    final Database db = await _db;
    final rows = await db.rawQuery(
      '$_selectProducts ORDER BY p.name COLLATE NOCASE',
    );
    return rows.map(Product.fromMap).toList();
  }

  Future<void> insertProduct(Product product) async {
    final Database db = await _db;
    try {
      await db.transaction((txn) async {
        final String now = DateTime.now().toIso8601String();
        final int id = await txn.insert('products', {
          ...product.toMap(),
          'created_at': now,
        });
        if (product.stock > 0) {
          await txn.insert('stock_movements', {
            'product_id': id,
            'product_name': product.name,
            'change': product.stock,
            'reason': 'opening',
            'note': 'Opening stock',
            'created_at': now,
          });
        }
      });
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw AppException('The SKU "${product.sku}" is already used.');
      }
      rethrow;
    }
  }

  /// Updates the product details. Stock is NOT changed here;
  /// stock only changes through [adjustStock] so every change is recorded.
  Future<void> updateProduct(Product product) async {
    final Database db = await _db;
    final Map<String, Object?> values = product.toMap()..remove('stock');
    try {
      await db.update(
        'products',
        values,
        where: 'id = ?',
        whereArgs: [product.id],
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw AppException('The SKU "${product.sku}" is already used.');
      }
      rethrow;
    }
  }

  Future<void> deleteProduct(int id) async {
    final Database db = await _db;
    await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Stock ----------

  /// Adds (positive) or removes (negative) stock and records the change.
  Future<void> adjustStock({
    required int productId,
    required int change,
    required String reason,
    String note = '',
  }) async {
    final Database db = await _db;
    await db.transaction((txn) async {
      final rows = await txn.query(
        'products',
        columns: ['name', 'stock'],
        where: 'id = ?',
        whereArgs: [productId],
      );
      if (rows.isEmpty) {
        throw const AppException('This product no longer exists.');
      }
      final int stock = rows.first['stock'] as int;
      if (stock + change < 0) {
        throw AppException('Only $stock units are in stock.');
      }
      await txn.update(
        'products',
        {'stock': stock + change},
        where: 'id = ?',
        whereArgs: [productId],
      );
      await txn.insert('stock_movements', {
        'product_id': productId,
        'product_name': rows.first['name'],
        'change': change,
        'reason': reason,
        'note': note,
        'created_at': DateTime.now().toIso8601String(),
      });
    });
  }

  Future<List<StockMovement>> getRecentMovements({int limit = 30}) async {
    final Database db = await _db;
    final rows = await db.query(
      'stock_movements',
      orderBy: 'created_at DESC, id DESC',
      limit: limit,
    );
    return rows.map(StockMovement.fromMap).toList();
  }
}
