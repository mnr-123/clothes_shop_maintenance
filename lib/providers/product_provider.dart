import 'package:flutter/foundation.dart'
    show ChangeNotifier, debugPrint;

import '../core/utils/app_exception.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/stock_movement.dart';
import '../repositories/product_repository.dart';

/// Holds the categories, products and stock history.
/// Every change goes to the database first, then the lists are reloaded,
/// so the screen always shows what is really saved.
class ProductProvider extends ChangeNotifier {
  ProductProvider(this._repository);

  final ProductRepository _repository;

  List<Product> _products = [];
  List<Category> _categories = [];
  List<StockMovement> _movements = [];
  bool isLoading = true;
  String? loadError;

  List<Product> get products => _products;
  List<Category> get categories => _categories;
  List<StockMovement> get movements => _movements;

  // ---- Numbers for the Dashboard and Inventory ----
  int get totalProducts => _products.length;

  int get availableStock =>
      _products.fold<int>(0, (sum, product) => sum + product.stock);

  int get inStockCount =>
      _products.where((product) => !product.needsRestock).length;

  int get lowStockCount =>
      _products.where((product) => product.isLowStock).length;

  int get outOfStockCount =>
      _products.where((product) => product.isOutOfStock).length;

  /// Products that need restocking, emptiest first.
  List<Product> get lowStockProducts {
    final List<Product> list =
        _products.where((product) => product.needsRestock).toList();
    list.sort((a, b) => a.stock.compareTo(b.stock));
    return list;
  }

  Product? byId(int id) {
    for (final Product product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  int productCountForCategory(int categoryId) {
    return _products.where((p) => p.category.id == categoryId).length;
  }

  /// Reads everything from the database again.
  Future<void> load() async {
    try {
      _categories = await _repository.getCategories();
      _products = await _repository.getProducts();
      _movements = await _repository.getRecentMovements();
      loadError = null;
    } catch (e) {
      debugPrint('Could not load products: $e');
      loadError = 'Could not load the data from the database.';
    }
    isLoading = false;
    notifyListeners();
  }

  /// Runs a database action, reloads the lists, and returns an error
  /// message (or null when everything worked).
  Future<String?> _run(Future<void> Function() action) async {
    try {
      await action();
      await load();
      return null;
    } catch (e) {
      debugPrint('Database action failed: $e');
      return friendlyError(e);
    }
  }

  Future<String?> saveProduct(Product product) {
    return _run(() async {
      if (product.id == null) {
        await _repository.insertProduct(product);
      } else {
        await _repository.updateProduct(product);
      }
    });
  }

  Future<String?> deleteProduct(int id) {
    return _run(() => _repository.deleteProduct(id));
  }

  /// [change] is positive to add stock and negative to remove stock.
  Future<String?> adjustStock({
    required int productId,
    required int change,
    required String reason,
    String note = '',
  }) {
    return _run(
      () => _repository.adjustStock(
        productId: productId,
        change: change,
        reason: reason,
        note: note,
      ),
    );
  }

  Future<String?> saveCategory(Category category) {
    return _run(() async {
      if (category.id == null) {
        await _repository.insertCategory(category);
      } else {
        await _repository.updateCategory(category);
      }
    });
  }

  Future<String?> deleteCategory(int id) {
    return _run(() => _repository.deleteCategory(id));
  }
}
