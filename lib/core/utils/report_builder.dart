import '../../models/report_data.dart';
import 'formatters.dart';

/// Turns raw database rows into a [SalesReport].
/// It does no database work, so it is easy to test.
class ReportBuilder {
  ReportBuilder._();

  /// [today] is passed in (instead of calling DateTime.now()) so tests
  /// can use a fixed date.
  static SalesReport build({
    required DateTime today,
    required int days,
    required List<Map<String, Object?>> salesRows,
    required List<Map<String, Object?>> itemRows,
  }) {
    final DateTime todayStart = DateTime(today.year, today.month, today.day);
    final DateTime since =
        DateTime(today.year, today.month, today.day - (days - 1));

    final List<double> daily = List<double>.filled(days, 0);
    double total = 0;
    double paid = 0;
    double pending = 0;
    int orders = 0;
    int items = 0;

    for (final Map<String, Object?> row in salesRows) {
      final DateTime created = DateTime.parse(row['created_at'] as String);
      final DateTime day = DateTime(created.year, created.month, created.day);
      final int index = (day.difference(since).inHours / 24).round();
      if (index < 0 || index >= days) continue;

      final double amount = (row['total'] as num).toDouble();
      daily[index] += amount;
      total += amount;
      if ((row['is_paid'] as int) == 1) {
        paid += amount;
      } else {
        pending += amount;
      }
      orders += 1;
      items += (row['item_count'] as num).toInt();
    }

    final Map<String, int> quantityByProduct = {};
    final Map<String, double> revenueByProduct = {};
    final Map<String, double> revenueByCategory = {};
    for (final Map<String, Object?> row in itemRows) {
      final String name = row['product_name'] as String;
      final int quantity = (row['quantity'] as num).toInt();
      final double revenue = (row['unit_price'] as num).toDouble() * quantity;
      final String category = (row['category_name'] as String?) ?? 'Other';

      quantityByProduct[name] = (quantityByProduct[name] ?? 0) + quantity;
      revenueByProduct[name] = (revenueByProduct[name] ?? 0) + revenue;
      revenueByCategory[category] = (revenueByCategory[category] ?? 0) + revenue;
    }

    final List<TopProduct> top = quantityByProduct.entries
        .map(
          (entry) => TopProduct(
            name: entry.key,
            quantity: entry.value,
            revenue: revenueByProduct[entry.key] ?? 0,
          ),
        )
        .toList()
      ..sort((a, b) => b.quantity.compareTo(a.quantity));

    final List<CategorySales> categories = revenueByCategory.entries
        .map((entry) => CategorySales(name: entry.key, revenue: entry.value))
        .toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));

    final List<String> labels = List<String>.generate(days, (i) {
      final DateTime date = DateTime(since.year, since.month, since.day + i);
      if (date == todayStart && days <= 7) return 'Today';
      return days <= 7 ? Formatters.weekdayShort(date) : '${date.day}';
    });

    return SalesReport(
      since: since,
      days: days,
      totalSales: total,
      paidAmount: paid,
      pendingAmount: pending,
      orders: orders,
      itemsSold: items,
      dailyTotals: daily,
      dayLabels: labels,
      topProducts: top.take(5).toList(),
      categorySales: categories,
    );
  }
}
