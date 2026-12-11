import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/ui_helpers.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/info_row.dart';
import '../../widgets/product_image.dart';
import '../../widgets/responsive_body.dart';
import '../../widgets/stock_badge.dart';
import '../inventory/stock_dialog.dart';
import 'product_form_screen.dart';

/// Shows the full details of one product, and lets you edit it,
/// change its stock or delete it.
/// It reads the product from the provider, so it updates after an edit.
class ProductDetailsScreen extends StatelessWidget {
  const ProductDetailsScreen({super.key, required this.productId});

  final int productId;

  /// Opens this screen on top of the current one.
  static Future<void> open(BuildContext context, Product product) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ProductDetailsScreen(productId: product.id!),
      ),
    );
  }

  Future<void> _delete(BuildContext context, Product product) async {
    final bool confirmed = await confirmAction(
      context,
      title: 'Delete product?',
      message:
          '"${product.name}" will be removed. Past invoices keep their '
          'records. This cannot be undone.',
      confirmLabel: 'Delete',
      isDanger: true,
    );
    if (!confirmed || !context.mounted) return;

    final String? error =
        await context.read<ProductProvider>().deleteProduct(product.id!);
    if (!context.mounted) return;
    if (error != null) {
      showAppMessage(context, error);
      return;
    }
    showAppMessage(context, 'Product deleted.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final Product? product = context.select<ProductProvider, Product?>(
      (provider) => provider.byId(productId),
    );

    // The product was deleted: show an empty page until we leave.
    if (product == null) {
      return const Scaffold(body: SizedBox.shrink());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product details', style: AppTextStyles.title),
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 640,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.pagePadding,
              4,
              AppConstants.pagePadding,
              24,
            ),
            children: [
              SizedBox(
                height: 240,
                child: ProductImage(
                  category: product.category,
                  iconSize: 96,
                  radius: 24,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: product.category.color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      product.category.name,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: product.category.color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  StockBadge(product: product),
                ],
              ),
              const SizedBox(height: 12),
              Text(product.name, style: AppTextStyles.headline),
              const SizedBox(height: 6),
              Text(
                Formatters.currency(product.price),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 20),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Description', style: AppTextStyles.title),
                    const SizedBox(height: 8),
                    Text(
                      product.description.isEmpty
                          ? 'No description added.'
                          : product.description,
                      style: AppTextStyles.body,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  children: [
                    InfoRow(label: 'SKU', value: product.sku),
                    const Divider(height: 1, color: AppColors.border),
                    InfoRow(label: 'Category', value: product.category.name),
                    const Divider(height: 1, color: AppColors.border),
                    InfoRow(label: 'Stock', value: '${product.stock} units'),
                    const Divider(height: 1, color: AppColors.border),
                    InfoRow(label: 'Sizes', value: product.sizes.join(', ')),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      label: 'Edit product',
                      icon: Icons.edit_outlined,
                      isOutlined: true,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) =>
                              ProductFormScreen(product: product),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      label: 'Update stock',
                      icon: Icons.inventory_2_outlined,
                      onPressed: () => showStockDialog(context, product: product),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              CustomButton(
                label: 'Delete product',
                icon: Icons.delete_outline,
                isOutlined: true,
                color: AppColors.danger,
                onPressed: () => _delete(context, product),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
