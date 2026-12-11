import 'package:flutter_test/flutter_test.dart';

import 'package:clothes_shop_maintenance/core/utils/activity_builder.dart';
import 'package:clothes_shop_maintenance/core/utils/invoice_text.dart';
import 'package:clothes_shop_maintenance/core/utils/report_builder.dart';
import 'package:clothes_shop_maintenance/models/activity_item.dart';
import 'package:clothes_shop_maintenance/models/maintenance_record.dart';
import 'package:clothes_shop_maintenance/models/report_data.dart';
import 'package:clothes_shop_maintenance/models/sale.dart';
import 'package:clothes_shop_maintenance/models/stock_movement.dart';

void main() {
  group('ReportBuilder', () {
    final DateTime today = DateTime(2026, 12, 8, 15);

    final List<Map<String, Object?>> salesRows = [
      {
        'created_at': '2026-12-08T10:00:00.000',
        'total': 4650.0,
        'is_paid': 1,
        'item_count': 3,
      },
      {
        'created_at': '2026-12-07T09:00:00.000',
        'total': 1000.0,
        'is_paid': 0,
        'item_count': 1,
      },
      {
        // Older than 7 days: must be ignored.
        'created_at': '2026-11-20T09:00:00.000',
        'total': 9999.0,
        'is_paid': 1,
        'item_count': 9,
      },
    ];

    final List<Map<String, Object?>> itemRows = [
      {
        'product_name': 'Shirt',
        'quantity': 2,
        'unit_price': 1850.0,
        'category_name': 'Men',
      },
      {
        'product_name': 'Shirt',
        'quantity': 1,
        'unit_price': 1850.0,
        'category_name': 'Men',
      },
      {
        'product_name': 'Scarf',
        'quantity': 1,
        'unit_price': 780.0,
        'category_name': 'Accessories',
      },
    ];

    test('totals, payments and averages', () {
      final SalesReport report = ReportBuilder.build(
        today: today,
        days: 7,
        salesRows: salesRows,
        itemRows: itemRows,
      );
      expect(report.totalSales, 5650);
      expect(report.paidAmount, 4650);
      expect(report.pendingAmount, 1000);
      expect(report.orders, 2);
      expect(report.itemsSold, 4);
      expect(report.averageBill, 2825);
    });

    test('daily totals and labels', () {
      final SalesReport report = ReportBuilder.build(
        today: today,
        days: 7,
        salesRows: salesRows,
        itemRows: itemRows,
      );
      expect(report.dailyTotals.length, 7);
      expect(report.dailyTotals[6], 4650);
      expect(report.dailyTotals[5], 1000);
      expect(report.dailyTotals[0], 0);
      expect(report.dayLabels.last, 'Today');
      expect(report.dayLabels[5], 'Mon');
    });

    test('top products and categories are sorted', () {
      final SalesReport report = ReportBuilder.build(
        today: today,
        days: 7,
        salesRows: salesRows,
        itemRows: itemRows,
      );
      expect(report.topProducts.first.name, 'Shirt');
      expect(report.topProducts.first.quantity, 3);
      expect(report.topProducts.first.revenue, 5550);
      expect(report.categorySales.first.name, 'Men');
      expect(report.categorySales.first.revenue, 5550);
    });

    test('empty data gives zeros and no division error', () {
      final SalesReport report = ReportBuilder.build(
        today: today,
        days: 30,
        salesRows: const [],
        itemRows: const [],
      );
      expect(report.totalSales, 0);
      expect(report.averageBill, 0);
      expect(report.dailyTotals.length, 30);
      expect(report.topProducts, isEmpty);
    });

    test('today period only counts today', () {
      final SalesReport report = ReportBuilder.build(
        today: today,
        days: 1,
        salesRows: salesRows,
        itemRows: itemRows,
      );
      expect(report.orders, 1);
      expect(report.totalSales, 4650);
    });
  });

  group('ActivityBuilder', () {
    test('merges, sorts newest first, keeps only restocks and respects limit', () {
      final DateTime now = DateTime.now();
      final List<ActivityItem> items = ActivityBuilder.build(
        sales: [
          Sale(
            id: 1,
            invoiceNo: 'INV-1001',
            customerName: 'A',
            total: 500,
            isPaid: true,
            createdAt: now.subtract(const Duration(minutes: 5)),
            itemCount: 2,
          ),
        ],
        movements: [
          StockMovement(
            id: 1,
            productId: 1,
            productName: 'Polo',
            change: 40,
            reason: 'restock',
            note: '',
            createdAt: now.subtract(const Duration(hours: 1)),
          ),
          StockMovement(
            id: 2,
            productId: 1,
            productName: 'Polo',
            change: -1,
            reason: 'sale',
            note: 'INV-1001',
            createdAt: now,
          ),
        ],
        maintenance: [
          MaintenanceRecord(
            title: 'Clean floor',
            type: MaintenanceType.cleaning,
            description: '',
            cost: 0,
            isDone: false,
            date: now.subtract(const Duration(days: 1)),
          ),
        ],
      );

      expect(items.length, 3); // the sale movement is not listed
      expect(items[0].type, ActivityType.sale);
      expect(items[1].type, ActivityType.restock);
      expect(items[2].type, ActivityType.maintenance);

      final List<ActivityItem> limited = ActivityBuilder.build(
        sales: const [],
        movements: const [],
        maintenance: [
          for (int i = 0; i < 10; i++)
            MaintenanceRecord(
              title: 'Task $i',
              type: MaintenanceType.repair,
              description: '',
              cost: 0,
              isDone: false,
              date: now,
            ),
        ],
        limit: 4,
      );
      expect(limited.length, 4);
    });
  });

  group('InvoiceText', () {
    test('contains the shop, invoice, items and total', () {
      final Sale sale = Sale(
        id: 1,
        invoiceNo: 'INV-1001',
        customerName: 'Rahim Uddin',
        total: 4650,
        isPaid: false,
        createdAt: DateTime(2026, 12, 8, 10, 42),
        itemCount: 3,
        items: const [
          SaleItem(
            productId: 1,
            productName: 'Shirt',
            unitPrice: 1850,
            quantity: 2,
          ),
          SaleItem(
            productId: 2,
            productName: 'Polo',
            unitPrice: 950,
            quantity: 1,
          ),
        ],
      );
      final String text = InvoiceText.build(sale, 'My Shop');
      expect(text, contains('My Shop'));
      expect(text, contains('INV-1001'));
      expect(text, contains('Rahim Uddin'));
      expect(text, contains('Shirt  2 x ৳ 1,850 = ৳ 3,700'));
      expect(text, contains('Total: ৳ 4,650'));
      expect(text, contains('Payment: Pending'));
    });
  });
}
