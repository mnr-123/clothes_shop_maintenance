import 'package:flutter/foundation.dart';

import '../core/utils/app_exception.dart';
import '../core/utils/formatters.dart';
import '../models/product.dart';
import '../models/sale.dart';
import '../repositories/sale_repository.dart';

/// One product in the shopping cart of a new sale.
class CartLine {
  CartLine(this.product, this.quantity);

  final Product product;
  int quantity;

  double get lineTotal => product.price * quantity;
}

/// Holds the invoices, the sales numbers, and the cart of the sale
/// that is being created.
class SalesProvider extends ChangeNotifier {
  SalesProvider(this._repository);

  final SaleRepository _repository;

  // ---- Saved sales ----
  List<Sale> _sales = [];
  bool isLoading = true;

  double todaySales = 0;
  double yesterdaySales = 0;
  int ordersToday = 0;
  int itemsSoldToday = 0;
  List<double> weeklySales = List<double>.filled(7, 0);
  List<String> weekDayLabels = List<String>.filled(7, '');

  List<Sale> get sales => _sales;

  Future<void> load() async {
    try {
      _sales = await _repository.getSales();

      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      final DateTime start = DateTime(now.year, now.month, now.day - 6);
      final rows = await _repository.getSummaryRows(start);

      final List<double> totals = List<double>.filled(7, 0);
      int orders = 0;
      int items = 0;
      for (final row in rows) {
        final DateTime created = DateTime.parse(row['created_at'] as String);
        final DateTime day = DateTime(created.year, created.month, created.day);
        final int index = (day.difference(start).inHours / 24).round();
        if (index < 0 || index > 6) continue;
        totals[index] += (row['total'] as num).toDouble();
        if (day == today) {
          orders += 1;
          items += (row['item_count'] as num).toInt();
        }
      }

      weeklySales = totals;
      todaySales = totals[6];
      yesterdaySales = totals[5];
      ordersToday = orders;
      itemsSoldToday = items;
      weekDayLabels = List<String>.generate(7, (i) {
        if (i == 6) return 'Today';
        return Formatters.weekdayShort(
          DateTime(now.year, now.month, now.day - 6 + i),
        );
      });
    } catch (e) {
      debugPrint('Could not load sales: $e');
    }
    isLoading = false;
    notifyListeners();
  }

  Future<Sale?> getSale(int id) => _repository.getSale(id);

  Future<String?> markPaid(int id) async {
    try {
      await _repository.markPaid(id);
      await load();
      return null;
    } catch (e) {
      return friendlyError(e);
    }
  }

  // ---- Cart ----
  final Map<int, CartLine> _cart = {};

  /// The message of the last failed checkout.
  String? errorMessage;

  List<CartLine> get cartLines => _cart.values.toList();

  int get cartCount =>
      _cart.values.fold<int>(0, (sum, line) => sum + line.quantity);

  double get cartTotal =>
      _cart.values.fold<double>(0, (sum, line) => sum + line.lineTotal);

  int quantityOf(Product product) => _cart[product.id]?.quantity ?? 0;

  /// Adds one unit. Does nothing if there is no more stock.
  void addToCart(Product product) {
    final int id = product.id!;
    final int current = _cart[id]?.quantity ?? 0;
    if (current >= product.stock) return;
    _cart[id] = CartLine(product, current + 1);
    notifyListeners();
  }

  void removeOneFromCart(Product product) {
    final int id = product.id!;
    final int current = _cart[id]?.quantity ?? 0;
    if (current <= 1) {
      _cart.remove(id);
    } else {
      _cart[id] = CartLine(product, current - 1);
    }
    notifyListeners();
  }

  void clearCart({bool notify = true}) {
    _cart.clear();
    errorMessage = null;
    if (notify) notifyListeners();
  }

  /// Saves the cart as an invoice. Returns the new invoice id,
  /// or null if it failed (see [errorMessage]).
  Future<int?> checkout({
    required String customerName,
    required bool isPaid,
    required int? userId,
  }) async {
    errorMessage = null;
    if (_cart.isEmpty) {
      errorMessage = 'The cart is empty.';
      return null;
    }
    try {
      final int saleId = await _repository.createSale(
        customerName:
            customerName.trim().isEmpty ? 'Walk-in customer' : customerName.trim(),
        isPaid: isPaid,
        userId: userId,
        items: _cart.values
            .map(
              (line) => SaleItem(
                productId: line.product.id,
                productName: line.product.name,
                unitPrice: line.product.price,
                quantity: line.quantity,
              ),
            )
            .toList(),
      );
      _cart.clear();
      await load();
      return saleId;
    } catch (e) {
      debugPrint('Checkout failed: $e');
      errorMessage = friendlyError(e);
      notifyListeners();
      return null;
    }
  }
}
