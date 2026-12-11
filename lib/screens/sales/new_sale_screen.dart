import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_input_decoration.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/formatters.dart';
import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/sales_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/product_image.dart';
import '../../widgets/responsive_body.dart';
import 'sale_details_screen.dart';

/// Create a new bill: pick products, set quantities, then check out.
/// Checkout saves the invoice and lowers the stock.
class NewSaleScreen extends StatefulWidget {
  const NewSaleScreen({super.key});

  @override
  State<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends State<NewSaleScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    // Always start with an empty cart.
    context.read<SalesProvider>().clearCart(notify: false);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCheckout() async {
    final int? saleId = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) => const _CheckoutSheet(),
    );
    if (saleId == null || !mounted) return;

    // Stock changed, so reload the products, then show the invoice.
    await context.read<ProductProvider>().load();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => SaleDetailsScreen(saleId: saleId, isNew: true),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProductProvider products = context.watch<ProductProvider>();
    final SalesProvider sales = context.watch<SalesProvider>();
    final String q = _query.trim().toLowerCase();

    final List<Product> available = products.products.where((product) {
      if (product.stock <= 0) return false;
      return q.isEmpty ||
          product.name.toLowerCase().contains(q) ||
          product.sku.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('New sale', style: AppTextStyles.title),
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
      ),
      bottomNavigationBar: sales.cartCount == 0
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${sales.cartCount} items',
                            style: AppTextStyles.caption,
                          ),
                          Text(
                            Formatters.currency(sales.cartTotal),
                            style: AppTextStyles.title,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: 170,
                      child: CustomButton(
                        label: 'Checkout',
                        icon: Icons.shopping_cart_checkout,
                        onPressed: _openCheckout,
                      ),
                    ),
                  ],
                ),
              ),
            ),
      body: ResponsiveBody(
        maxWidth: 760,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.pagePadding,
                4,
                AppConstants.pagePadding,
                12,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                decoration: AppInputDecoration.build(
                  hint: 'Search products to add',
                  prefixIcon: Icons.search,
                ),
              ),
            ),
            Expanded(
              child: available.isEmpty
                  ? const EmptyState(
                      icon: Icons.search_off,
                      title: 'No products available',
                      message: 'Only products that are in stock can be sold.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppConstants.pagePadding,
                        0,
                        AppConstants.pagePadding,
                        24,
                      ),
                      itemCount: available.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final Product product = available[index];
                        return _PickerRow(
                          product: product,
                          quantity: sales.quantityOf(product),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final SalesProvider sales = context.read<SalesProvider>();
    final bool atLimit = quantity >= product.stock;

    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ProductImage(
            category: product.category,
            size: 52,
            iconSize: 26,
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
                  style: AppTextStyles.bodyStrong,
                ),
                const SizedBox(height: 2),
                Text(
                  '${Formatters.currency(product.price)}, ${product.stock} in stock',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          if (quantity == 0)
            FilledButton.tonal(
              onPressed: () => sales.addToCart(product),
              child: const Text('Add'),
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Remove one',
                  onPressed: () => sales.removeOneFromCart(product),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$quantity', style: AppTextStyles.subtitle),
                IconButton(
                  tooltip: atLimit ? 'No more stock' : 'Add one',
                  onPressed: atLimit ? null : () => sales.addToCart(product),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// The bottom sheet where the cart is reviewed and the sale is completed.
class _CheckoutSheet extends StatefulWidget {
  const _CheckoutSheet();

  @override
  State<_CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<_CheckoutSheet> {
  final TextEditingController _customerController = TextEditingController();
  bool _paid = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _customerController.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final SalesProvider sales = context.read<SalesProvider>();
    final int? userId = context.read<AuthProvider>().user?.id;

    final int? saleId = await sales.checkout(
      customerName: _customerController.text,
      isPaid: _paid,
      userId: userId,
    );

    if (!mounted) return;
    if (saleId == null) {
      setState(() {
        _busy = false;
        _error = sales.errorMessage ?? 'Could not save the sale.';
      });
      return;
    }
    Navigator.of(context).pop(saleId);
  }

  @override
  Widget build(BuildContext context) {
    final SalesProvider sales = context.watch<SalesProvider>();
    final List<CartLine> lines = sales.cartLines;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Review and complete sale', style: AppTextStyles.title),
            const SizedBox(height: 12),
            for (final CartLine line in lines)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${line.product.name}  x ${line.quantity}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.body,
                      ),
                    ),
                    Text(
                      Formatters.currency(line.lineTotal),
                      style: AppTextStyles.bodyStrong,
                    ),
                  ],
                ),
              ),
            const Divider(color: AppColors.border),
            Row(
              children: [
                const Expanded(child: Text('Total', style: AppTextStyles.title)),
                Text(
                  Formatters.currency(sales.cartTotal),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CustomTextField(
              label: 'Customer name (optional)',
              hint: 'Walk-in customer',
              prefixIcon: Icons.person_outline,
              controller: _customerController,
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Expanded(
                  child: Text('Payment received', style: AppTextStyles.bodyStrong),
                ),
                Switch(
                  value: _paid,
                  onChanged: (value) => setState(() => _paid = value),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              ErrorBanner(message: _error!),
            ],
            const SizedBox(height: 16),
            CustomButton(
              label: _busy ? 'Saving...' : 'Complete sale',
              icon: Icons.check,
              onPressed: _busy ? null : _complete,
            ),
          ],
        ),
      ),
    );
  }
}
