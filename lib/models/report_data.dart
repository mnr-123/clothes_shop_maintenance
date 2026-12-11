/// The time range of a report.
enum ReportPeriod {
  today(1, 'Today'),
  week(7, '7 days'),
  month(30, '30 days');

  const ReportPeriod(this.days, this.label);

  final int days;
  final String label;
}

/// A product and how much of it was sold in the report period.
class TopProduct {
  const TopProduct({
    required this.name,
    required this.quantity,
    required this.revenue,
  });

  final String name;
  final int quantity;
  final double revenue;
}

/// How much money a category earned in the report period.
class CategorySales {
  const CategorySales({required this.name, required this.revenue});

  final String name;
  final double revenue;
}

/// All the numbers of one sales report.
class SalesReport {
  const SalesReport({
    required this.since,
    required this.days,
    required this.totalSales,
    required this.paidAmount,
    required this.pendingAmount,
    required this.orders,
    required this.itemsSold,
    required this.dailyTotals,
    required this.dayLabels,
    required this.topProducts,
    required this.categorySales,
  });

  /// First day of the report (midnight).
  final DateTime since;
  final int days;
  final double totalSales;
  final double paidAmount;
  final double pendingAmount;
  final int orders;
  final int itemsSold;
  final List<double> dailyTotals;
  final List<String> dayLabels;
  final List<TopProduct> topProducts;
  final List<CategorySales> categorySales;

  double get averageBill => orders == 0 ? 0 : totalSales / orders;
}
