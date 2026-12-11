import 'package:flutter_test/flutter_test.dart';

import 'package:clothes_shop_maintenance/core/constants/app_constants.dart';
import 'package:clothes_shop_maintenance/models/app_user.dart';
import 'package:clothes_shop_maintenance/models/category.dart';
import 'package:clothes_shop_maintenance/models/maintenance_record.dart';
import 'package:clothes_shop_maintenance/models/product.dart';
import 'package:clothes_shop_maintenance/models/sale.dart';

const Category _men = Category(
  id: 1,
  name: 'Men',
  colorValue: 0xFF2563EB,
  iconKey: 'checkroom',
);

Product _product(int stock) => Product(
      id: 1,
      name: 'Shirt',
      category: _men,
      price: 1850,
      stock: stock,
      description: '',
      sku: 'S-1',
      sizes: const ['M'],
    );

void main() {
  setUp(() => AppConstants.lowStockLimit = AppConstants.defaultLowStockLimit);

  group('Product stock status', () {
    test('out of stock', () {
      expect(_product(0).isOutOfStock, isTrue);
      expect(_product(0).isLowStock, isFalse);
      expect(_product(0).needsRestock, isTrue);
    });

    test('low stock uses the limit (default 10)', () {
      expect(_product(10).isLowStock, isTrue);
      expect(_product(11).isLowStock, isFalse);
      expect(_product(11).needsRestock, isFalse);
    });

    test('low stock follows a changed limit', () {
      AppConstants.lowStockLimit = 20;
      expect(_product(15).isLowStock, isTrue);
    });
  });

  group('Product database mapping', () {
    test('fromMap reads sizes and category', () {
      final Product product = Product.fromMap({
        'id': 7,
        'name': 'Chinos',
        'category_id': 1,
        'category_name': 'Men',
        'category_color': 0xFF2563EB,
        'category_icon': 'checkroom',
        'price': 2200,
        'stock': 8,
        'description': 'Slim',
        'sku': 'MEN-TR-002',
        'sizes': 'S, M ,L,',
      });
      expect(product.id, 7);
      expect(product.price, 2200.0);
      expect(product.sizes, ['S', 'M', 'L']);
      expect(product.category.name, 'Men');
    });

    test('toMap joins sizes and uses the category id', () {
      final Map<String, Object?> map = _product(5).toMap();
      expect(map['category_id'], 1);
      expect(map['sizes'], 'M');
      expect(map['stock'], 5);
    });

    test('products and categories compare by id', () {
      expect(_product(1) == _product(99), isTrue);
      expect(
        _men == const Category(id: 1, name: 'Renamed', colorValue: 0, iconKey: 'x'),
        isTrue,
      );
    });
  });

  group('AppUser', () {
    const AppUser user = AppUser(
      id: 1,
      fullName: 'Monwar Ahmed Minar',
      email: 'm@x.com',
      role: 'Shop Owner',
    );

    test('first name and initials', () {
      expect(user.firstName, 'Monwar');
      expect(user.initials, 'MM');
    });

    test('single name', () {
      const AppUser one = AppUser(id: 2, fullName: 'Rahim', email: '', role: '');
      expect(one.initials, 'R');
    });
  });

  group('MaintenanceRecord', () {
    test('toMap and fromMap give the same record', () {
      final MaintenanceRecord record = MaintenanceRecord(
        title: 'Repair machine',
        type: MaintenanceType.repair,
        description: 'Belt',
        cost: 500,
        isDone: true,
        date: DateTime(2026, 12, 1, 9),
      );
      final MaintenanceRecord copy =
          MaintenanceRecord.fromMap({'id': 3, ...record.toMap()});
      expect(copy.id, 3);
      expect(copy.title, 'Repair machine');
      expect(copy.type, MaintenanceType.repair);
      expect(copy.cost, 500.0);
      expect(copy.isDone, isTrue);
      expect(copy.date, record.date);
    });
  });

  group('Sale', () {
    test('line total and fromMap', () {
      const SaleItem item = SaleItem(
        productId: 1,
        productName: 'Shirt',
        unitPrice: 1850,
        quantity: 2,
      );
      expect(item.lineTotal, 3700);

      final Sale sale = Sale.fromMap({
        'id': 1,
        'invoice_no': 'INV-1001',
        'customer_name': 'Rahim',
        'total': 3700,
        'is_paid': 0,
        'created_at': '2026-12-08T10:00:00.000',
        'item_count': 2,
      });
      expect(sale.isPaid, isFalse);
      expect(sale.itemCount, 2);
      expect(sale.total, 3700.0);
    });
  });
}
