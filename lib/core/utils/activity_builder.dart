import '../../models/activity_item.dart';
import '../../models/maintenance_record.dart';
import '../../models/sale.dart';
import '../../models/stock_movement.dart';
import 'formatters.dart';

/// Combines sales, restocks and maintenance records into one
/// "Recent activities" list, newest first.
class ActivityBuilder {
  ActivityBuilder._();

  static List<ActivityItem> build({
    required List<Sale> sales,
    required List<StockMovement> movements,
    required List<MaintenanceRecord> maintenance,
    int limit = 6,
  }) {
    final List<ActivityItem> items = [];

    for (final Sale sale in sales.take(10)) {
      items.add(
        ActivityItem(
          type: ActivityType.sale,
          title: 'Invoice ${sale.invoiceNo} created',
          subtitle:
              '${sale.itemCount} items, ${Formatters.currency(sale.total)}',
          time: sale.createdAt,
        ),
      );
    }

    for (final StockMovement move in movements) {
      if (move.reason != 'restock') continue;
      items.add(
        ActivityItem(
          type: ActivityType.restock,
          title: 'Restocked ${move.productName}',
          subtitle: '${move.change} units added',
          time: move.createdAt,
        ),
      );
    }

    for (final MaintenanceRecord record in maintenance.take(10)) {
      items.add(
        ActivityItem(
          type: ActivityType.maintenance,
          title: record.title,
          subtitle:
              '${record.type.label}, ${record.isDone ? 'done' : 'pending'}',
          time: record.date,
        ),
      );
    }

    items.sort((a, b) => b.time.compareTo(a.time));
    return items.take(limit).toList();
  }
}
