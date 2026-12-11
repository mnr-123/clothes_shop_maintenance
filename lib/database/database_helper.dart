import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../core/constants/app_constants.dart';
import '../models/category.dart';
import 'seed_data.dart';

/// Opens the SQLite database and creates the tables the first time.
/// Only one copy of this class exists (a "singleton").
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  Future<Database>? _opening;

  /// Every repository calls this to get the open database.
  Future<Database> get database => _opening ??= _open();

  Future<Database> _open() async {
    final String folder = await getDatabasesPath();
    final String path = p.join(folder, AppConstants.databaseName);
    return openDatabase(
      path,
      version: 2,
      onConfigure: (db) async {
        // Makes SQLite enforce links between tables.
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  /// Runs when an older database file is found on the phone.
  /// Version 1 (Phase 2) had no indexes. Version 2 (Phase 3) adds them.
  /// Existing data is kept.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createIndexes(db);
    }
  }

  /// Indexes make searches and reports faster, like the index of a book.
  Future<void> _createIndexes(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sales_created ON sales(created_at)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_sale_items_sale ON sale_items(sale_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_products_category ON products(category_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_movements_created ON stock_movements(created_at)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_movements_product ON stock_movements(product_id)',
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        role TEXT NOT NULL,
        created_at TEXT NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE COLLATE NOCASE,
        color INTEGER NOT NULL,
        icon TEXT NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category_id INTEGER NOT NULL REFERENCES categories(id),
        price REAL NOT NULL,
        stock INTEGER NOT NULL DEFAULT 0,
        description TEXT NOT NULL DEFAULT '',
        sku TEXT NOT NULL UNIQUE,
        sizes TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE stock_movements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL REFERENCES products(id) ON DELETE CASCADE,
        product_name TEXT NOT NULL,
        change INTEGER NOT NULL,
        reason TEXT NOT NULL,
        note TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_no TEXT NOT NULL DEFAULT '',
        customer_name TEXT NOT NULL,
        total REAL NOT NULL,
        is_paid INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        created_by INTEGER
      )''');

    await db.execute('''
      CREATE TABLE sale_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id INTEGER NOT NULL REFERENCES sales(id) ON DELETE CASCADE,
        product_id INTEGER,
        product_name TEXT NOT NULL,
        unit_price REAL NOT NULL,
        quantity INTEGER NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE maintenance_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        type TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        cost REAL NOT NULL DEFAULT 0,
        is_done INTEGER NOT NULL DEFAULT 0,
        date TEXT NOT NULL
      )''');

    await _createIndexes(db);
    await _seed(db);
  }

  /// Saves the starter categories and products.
  Future<void> _seed(Database db) async {
    final String now = DateTime.now().toIso8601String();
    final Map<String, int> categoryIds = {};

    for (final Category category in SeedData.categories) {
      categoryIds[category.name] = await db.insert(
        'categories',
        category.toMap(),
      );
    }

    final Batch batch = db.batch();
    for (final SeedProduct item in SeedData.products) {
      batch.insert('products', {
        'name': item.name,
        'category_id': categoryIds[item.category],
        'price': item.price,
        'stock': item.stock,
        'description': item.description,
        'sku': item.sku,
        'sizes': item.sizes,
        'created_at': now,
      });
    }
    await batch.commit(noResult: true);
  }
}
