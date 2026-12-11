import '../core/constants/app_constants.dart';
import 'category.dart';

/// One clothing product in the shop.
class Product {
  const Product({
    this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.description,
    required this.sku,
    required this.sizes,
  });

  final int? id;
  final String name;
  final Category category;
  final double price;
  final int stock;
  final String description;
  final String sku;
  final List<String> sizes;

  bool get isOutOfStock => stock <= 0;

  bool get isLowStock => stock > 0 && stock <= AppConstants.lowStockLimit;

  /// True for both low stock and out of stock products.
  bool get needsRestock => stock <= AppConstants.lowStockLimit;

  /// Builds a product from a database row that also has the category columns.
  factory Product.fromMap(Map<String, Object?> map) {
    final String sizeText = map['sizes'] as String;
    return Product(
      id: map['id'] as int,
      name: map['name'] as String,
      category: Category(
        id: map['category_id'] as int,
        name: map['category_name'] as String,
        colorValue: map['category_color'] as int,
        iconKey: map['category_icon'] as String,
      ),
      price: (map['price'] as num).toDouble(),
      stock: map['stock'] as int,
      description: map['description'] as String,
      sku: map['sku'] as String,
      sizes: sizeText
          .split(',')
          .map((size) => size.trim())
          .where((size) => size.isNotEmpty)
          .toList(),
    );
  }

  /// Values to save in the database (the id is created by SQLite).
  Map<String, Object?> toMap() {
    return {
      'name': name,
      'category_id': category.id,
      'price': price,
      'stock': stock,
      'description': description,
      'sku': sku,
      'sizes': sizes.join(','),
    };
  }

  @override
  bool operator ==(Object other) => other is Product && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
