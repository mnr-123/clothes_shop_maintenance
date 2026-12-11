import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/maintenance_record.dart';
import '../../models/product.dart';
import '../../models/report_data.dart';
import '../../providers/maintenance_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/report_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/bar_chart_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/info_row.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_header.dart';

/// Reports: sales, best sellers, categories, stock value and maintenance.
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  @override
  void initState() {
    super.initState();
    // Load after the first frame so the screen can show its loading state.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<ReportProvider>().load();
    });
  }

  Widget _chip(ReportProvider provider, ReportPeriod period) {
    final bool selected = provider.period == period;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(period.label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => provider.load(period),
        selectedColor: AppColors.primary,
        backgroundColor: AppColors.surface,
        side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          color: selected ? Colors.white : AppColors.textPrimary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ReportProvider provider = context.watch<ReportProvider>();
    final ProductProvider products = context.watch<ProductProvider>();
    final MaintenanceProvider maintenance = context.watch<MaintenanceProvider>();
    final SalesReport? report = provider.report;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports', style: AppTextStyles.title),
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
      ),
      body: ResponsiveBody(
        child: Column(
          children: [
            SizedBox(
              height: 42,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.pagePadding,
                ),
                children: [
                  for (final ReportPeriod period in ReportPeriod.values)
                    _chip(provider, period),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: provider.error != null
                  ? ErrorView(
                      message: provider.error!,
                      onRetry: () => provider.load(),
                    )
                  : (report == null || provider.isLoading)
                      ? const Center(child: CircularProgressIndicator())
                      : RefreshIndicator(
                          onRefresh: () => provider.load(),
                          child: _ReportBody(
                            report: report,
                            products: products,
                            maintenance: maintenance,
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  const _ReportBody({
    required this.report,
    required this.products,
    required this.maintenance,
  });

  final SalesReport report;
  final ProductProvider products;
  final MaintenanceProvider maintenance;

  @override
  Widget build(BuildContext context) {
    final List<Product> items = products.products;
    final double stockValue = items.fold<double>(
      0,
      (sum, product) => sum + product.price * product.stock,
    );
    final List<MaintenanceRecord> inPeriod = maintenance.records
        .where((record) => !record.date.isBefore(report.since))
        .toList();
    final double maintenanceCost =
        inPeriod.fold<double>(0, (sum, record) => sum + record.cost);
    final double maxCategory = report.categorySales.isEmpty
        ? 0
        : report.categorySales.first.revenue;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppConstants.pagePadding,
        0,
        AppConstants.pagePadding,
        24,
      ),
      children: [
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'Total sales',
                value: Formatters.currency(report.totalSales),
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                label: 'Orders',
                value: '${report.orders}',
                color: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                label: 'Items sold',
                value: '${report.itemsSold}',
                color: AppColors.accessories,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                label: 'Average bill',
                value: Formatters.currency(report.averageBill),
                color: AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              InfoRow(
                label: 'Payments received',
                value: Formatters.currency(report.paidAmount),
              ),
              const Divider(height: 1, color: AppColors.border),
              InfoRow(
                label: 'Payments pending',
                value: Formatters.currency(report.pendingAmount),
              ),
            ],
          ),
        ),
        if (report.days > 1) ...[
          const SizedBox(height: 12),
          SectionHeader(title: 'Sales per day (${report.days} days)'),
          BarChartCard(
            values: report.dailyTotals,
            labels: report.dayLabels,
            labelEvery: report.days <= 7 ? 1 : 5,
          ),
        ],
        const SizedBox(height: 12),
        const SectionHeader(title: 'Best-selling products'),
        if (report.topProducts.isEmpty)
          const SizedBox(
            height: 160,
            child: EmptyState(
              icon: Icons.bar_chart_rounded,
              title: 'No sales in this period',
              message: 'Create a bill and it will appear in the report.',
            ),
          )
        else
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (int i = 0; i < report.topProducts.length; i++) ...[
                  _TopProductRow(
                    rank: i + 1,
                    product: report.topProducts[i],
                  ),
                  if (i < report.topProducts.length - 1)
                    const Divider(height: 1, color: AppColors.border),
                ],
              ],
            ),
          ),
        if (report.categorySales.isNotEmpty) ...[
          const SizedBox(height: 12),
          const SectionHeader(title: 'Sales by category'),
          AppCard(
            child: Column(
              children: [
                for (final CategorySales category in report.categorySales)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                category.name,
                                style: AppTextStyles.bodyStrong,
                              ),
                            ),
                            Text(
                              Formatters.currency(category.revenue),
                              style: AppTextStyles.body,
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: maxCategory <= 0
                              ? 0
                              : (category.revenue / maxCategory)
                                  .clamp(0.0, 1.0)
                                  .toDouble(),
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(6),
                          backgroundColor: AppColors.border,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 12),
        const SectionHeader(title: 'Inventory'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              InfoRow(
                label: 'Stock value (selling price)',
                value: Formatters.currency(stockValue),
              ),
              const Divider(height: 1, color: AppColors.border),
              InfoRow(
                label: 'Units in stock',
                value: '${products.availableStock}',
              ),
              const Divider(height: 1, color: AppColors.border),
              InfoRow(
                label: 'Low stock products',
                value: '${products.lowStockCount}',
              ),
              const Divider(height: 1, color: AppColors.border),
              InfoRow(
                label: 'Out of stock products',
                value: '${products.outOfStockCount}',
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SectionHeader(title: 'Maintenance'),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            children: [
              InfoRow(
                label: 'Records in this period',
                value: '${inPeriod.length}',
              ),
              const Divider(height: 1, color: AppColors.border),
              InfoRow(
                label: 'Pending tasks (all time)',
                value: '${maintenance.pendingCount}',
              ),
              const Divider(height: 1, color: AppColors.border),
              InfoRow(
                label: 'Maintenance cost in period',
                value: Formatters.currency(maintenanceCost),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: AppTextStyles.headline),
          ),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _TopProductRow extends StatelessWidget {
  const _TopProductRow({required this.rank, required this.product});

  final int rank;
  final TopProduct product;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Text(
              '$rank',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyStrong,
                ),
                const SizedBox(height: 2),
                Text('${product.quantity} sold', style: AppTextStyles.caption),
              ],
            ),
          ),
          Text(
            Formatters.currency(product.revenue),
            style: AppTextStyles.bodyStrong,
          ),
        ],
      ),
    );
  }
}
