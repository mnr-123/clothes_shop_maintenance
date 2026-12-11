import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/product.dart';
import '../../models/stock_movement.dart';
import '../../providers/product_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/product_image.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/section_header.dart';
import '../products/product_details_screen.dart';
import 'stock_dialog.dart';

/// Inventory overview: stock counts, stock levels and stock history.
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  /// Used only to decide how long each progress bar is.
  static const double _barMaxStock = 70;

  @override
  Widget build(BuildContext context) {
    final ProductProvider provider = context.watch<ProductProvider>();

    // Copy the list, then sort it so the emptiest products come first.
    final List<Product> items = [...provider.products]
      ..sort((a, b) => a.stock.compareTo(b.stock));
    final List<StockMovement> history = provider.movements.take(8).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory', style: AppTextStyles.title),
        centerTitle: false,
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
      ),
      body: ResponsiveBody(
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : provider.loadError != null && provider.products.isEmpty
                ? ErrorView(
                    message: provider.loadError!,
                    onRetry: () => provider.load(),
                  )
                : RefreshIndicator(
                    onRefresh: () => provider.load(),
                    child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.pagePadding,
                  4,
                  AppConstants.pagePadding,
                  24,
                ),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryTile(
                          label: 'In stock',
                          value: provider.inStockCount,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SummaryTile(
                          label: 'Low stock',
                          value: provider.lowStockCount,
                          color: AppColors.warning,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SummaryTile(
                          label: 'Out of stock',
                          value: provider.outOfStockCount,
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    label: 'Record restock',
                    icon: Icons.local_shipping_outlined,
                    onPressed: items.isEmpty
                        ? null
                        : () => showStockDialog(context),
                  ),
                  const SizedBox(height: 12),
                  const SectionHeader(title: 'Stock levels'),
                  if (items.isEmpty)
                    const SizedBox(
                      height: 240,
                      child: EmptyState(
                        icon: Icons.inventory_2_outlined,
                        title: 'No products yet',
                        message: 'Add products first, then track their stock here.',
                      ),
                    ),
                  for (final Product product in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _StockRow(
                        product: product,
                        barMaxStock: _barMaxStock,
                      ),
                    ),
                  const SizedBox(height: 12),
                  const SectionHeader(title: 'Stock history'),
                  if (history.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'No stock changes recorded yet.',
                        style: AppTextStyles.body,
                      ),
                    )
                  else
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < history.length; i++) ...[
                            _HistoryTile(movement: history[i]),
                            if (i < history.length - 1)
                              const Divider(height: 1, color: AppColors.border),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
                  ),
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(height: 10),
          Text('$value', style: AppTextStyles.headline),
          const SizedBox(height: 2),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _StockRow extends StatelessWidget {
  const _StockRow({required this.product, required this.barMaxStock});

  final Product product;
  final double barMaxStock;

  @override
  Widget build(BuildContext context) {
    final Color color = product.isOutOfStock
        ? AppColors.danger
        : product.isLowStock
            ? AppColors.warning
            : AppColors.success;
    final double progress =
        (product.stock / barMaxStock).clamp(0.0, 1.0).toDouble();

    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: () => ProductDetailsScreen.open(context, product),
      child: Row(
        children: [
          ProductImage(
            category: product.category,
            size: 44,
            iconSize: 22,
            radius: 12,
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
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: progress,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(6),
                  backgroundColor: AppColors.border,
                  color: color,
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${product.stock}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const Text('units', style: AppTextStyles.caption),
            ],
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.movement});

  final StockMovement movement;

  @override
  Widget build(BuildContext context) {
    final bool isIncrease = movement.change > 0;
    final Color color = isIncrease ? AppColors.success : AppColors.danger;
    final String amount =
        isIncrease ? '+${movement.change}' : '${movement.change}';
    final String detail = movement.note.isEmpty
        ? movement.reasonLabel
        : '${movement.reasonLabel}, ${movement.note}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isIncrease ? Icons.arrow_upward : Icons.arrow_downward,
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movement.productName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyStrong,
                ),
                const SizedBox(height: 2),
                Text(
                  '$detail, ${Formatters.timeAgo(movement.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amount,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
