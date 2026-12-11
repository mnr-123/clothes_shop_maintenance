import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/activity_builder.dart';
import '../../core/utils/formatters.dart';
import '../../models/activity_item.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/maintenance_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/sales_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/dashboard_card.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/product_image.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_header.dart';
import '../../widgets/stock_badge.dart';
import '../maintenance/maintenance_screen.dart';
import '../products/product_details_screen.dart';
import '../products/product_form_screen.dart';
import '../reports/reports_screen.dart';
import '../sales/new_sale_screen.dart';

/// Home dashboard. Every number comes from the SQLite database
/// through the providers, so it updates after each sale or stock change.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.onNavigate});

  /// Switches the bottom navigation tab. 0 Dashboard, 1 Products,
  /// 2 Inventory, 3 Sales, 4 Profile.
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) {
    final ProductProvider products = context.watch<ProductProvider>();
    final SalesProvider sales = context.watch<SalesProvider>();
    final MaintenanceProvider maintenance = context.watch<MaintenanceProvider>();
    final String firstName =
        context.watch<AuthProvider>().user?.firstName ?? 'there';
    final String shopName = context.watch<SettingsProvider>().shopName;

    final List<Product> lowStock = products.lowStockProducts.take(3).toList();
    final List<ActivityItem> activities = ActivityBuilder.build(
      sales: sales.sales,
      movements: products.movements,
      maintenance: maintenance.records,
    );

    return Scaffold(
      body: SafeArea(
        child: ResponsiveBody(
          child: RefreshIndicator(
            // Pull down to reload everything from the database.
            onRefresh: () => Future.wait([
              products.load(),
              sales.load(),
              maintenance.load(),
            ]),
            child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppConstants.pagePadding,
              16,
              AppConstants.pagePadding,
              24,
            ),
            children: [
              _WelcomeHeader(firstName: firstName, shopName: shopName),
              const SizedBox(height: 20),
              if (products.loadError != null) ...[
                ErrorBanner(message: products.loadError!),
                const SizedBox(height: 16),
              ],
              _SalesSummaryCard(sales: sales),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DashboardCard(
                      icon: Icons.checkroom,
                      label: 'Total products',
                      value: '${products.totalProducts}',
                      color: AppColors.primary,
                      onTap: () => onNavigate(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DashboardCard(
                      icon: Icons.inventory_2_outlined,
                      label: 'Available stock',
                      value: '${products.availableStock}',
                      color: AppColors.success,
                      onTap: () => onNavigate(2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const SectionHeader(title: 'Quick actions'),
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.add_box_outlined,
                      label: 'Add product',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => const ProductFormScreen(),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.point_of_sale,
                      label: 'New sale',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => const NewSaleScreen(),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.bar_chart_rounded,
                      label: 'Reports',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => const ReportsScreen(),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.build_outlined,
                      label: 'Maintenance',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => const MaintenanceScreen(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SectionHeader(
                title: 'Low stock',
                actionLabel: 'View all',
                onAction: () => onNavigate(2),
              ),
              if (lowStock.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: Text(
                    'All products are well stocked.',
                    style: AppTextStyles.body,
                  ),
                ),
              for (final Product product in lowStock)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _LowStockTile(product: product),
                ),
              const SizedBox(height: 10),
              const SectionHeader(title: 'Recent activities'),
              if (activities.isEmpty)
                const Text(
                  'No activity yet. Sales, restocks and maintenance will appear here.',
                  style: AppTextStyles.body,
                )
              else
                _ActivityCard(items: activities),
            ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({required this.firstName, required this.shopName});

  final String firstName;
  final String shopName;

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(Formatters.dateLabel(now), style: AppTextStyles.caption),
        const SizedBox(height: 4),
        Text(
          '${Formatters.greeting(now)}, $firstName',
          style: AppTextStyles.headline,
        ),
        const SizedBox(height: 2),
        Text(shopName, style: AppTextStyles.body),
      ],
    );
  }
}

class _SalesSummaryCard extends StatelessWidget {
  const _SalesSummaryCard({required this.sales});

  final SalesProvider sales;

  String _comparisonText() {
    if (sales.yesterdaySales <= 0) {
      return sales.todaySales > 0
          ? 'No sales yesterday'
          : 'No sales yet today';
    }
    final double change =
        (sales.todaySales - sales.yesterdaySales) / sales.yesterdaySales * 100;
    final String amount = change.abs().toStringAsFixed(1);
    return change >= 0
        ? '$amount% more than yesterday'
        : '$amount% less than yesterday';
  }

  @override
  Widget build(BuildContext context) {
    const TextStyle softWhite = TextStyle(
      color: Color(0xCCFFFFFF),
      fontSize: 13,
      fontWeight: FontWeight.w500,
    );
    final double average =
        sales.ordersToday == 0 ? 0 : sales.todaySales / sales.ordersToday;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy, AppColors.primary],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Today's sales", style: softWhite),
          const SizedBox(height: 6),
          Text(
            Formatters.currency(sales.todaySales),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.trending_up, size: 18, color: AppColors.accent),
              const SizedBox(width: 6),
              Text(_comparisonText(), style: softWhite),
            ],
          ),
          const SizedBox(height: 20),
          _MiniBarChart(values: sales.weeklySales, labels: sales.weekDayLabels),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _SalesFact(label: 'Orders', value: '${sales.ordersToday}'),
              ),
              Expanded(
                child: _SalesFact(
                  label: 'Items sold',
                  value: '${sales.itemsSoldToday}',
                ),
              ),
              Expanded(
                child: _SalesFact(
                  label: 'Average bill',
                  value: Formatters.currency(average),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SalesFact extends StatelessWidget {
  const _SalesFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: Color(0xB3FFFFFF), fontSize: 12),
        ),
      ],
    );
  }
}

/// A tiny bar chart built from plain containers (no chart package needed).
class _MiniBarChart extends StatelessWidget {
  const _MiniBarChart({required this.values, required this.labels});

  final List<double> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final double maxValue = values.reduce((a, b) => a > b ? a : b);
    final int lastIndex = values.length - 1;

    return SizedBox(
      height: 100,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (int i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      // Every bar is at least 6 pixels tall, even with no sales.
                      height: maxValue > 0 ? 6 + 64 * (values[i] / maxValue) : 6,
                      decoration: BoxDecoration(
                        color: i == lastIndex
                            ? AppColors.accent
                            : Colors.white.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      labels[i],
                      maxLines: 1,
                      style: const TextStyle(
                        color: Color(0xB3FFFFFF),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.border),
              ),
              child: Icon(icon, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LowStockTile extends StatelessWidget {
  const _LowStockTile({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => ProductDetailsScreen.open(context, product),
      child: Row(
        children: [
          ProductImage(
            category: product.category,
            size: 48,
            iconSize: 24,
            radius: 14,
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
                  style: AppTextStyles.subtitle,
                ),
                const SizedBox(height: 2),
                Text(product.category.name, style: AppTextStyles.caption),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StockBadge(product: product),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.items});

  final List<ActivityItem> items;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _ActivityTile(item: items[i]),
            if (i < items.length - 1)
              const Divider(height: 1, color: AppColors.border),
          ],
        ],
      ),
    );
  }
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.item});

  final ActivityItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: item.type.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(item.type.icon, size: 20, color: item.type.color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyStrong,
                ),
                const SizedBox(height: 2),
                Text(
                  item.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(Formatters.timeAgo(item.time), style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
