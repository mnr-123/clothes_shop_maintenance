import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_input_decoration.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/product_card.dart';
import '../../widgets/responsive_body.dart';
import 'product_details_screen.dart';
import 'product_form_screen.dart';

/// Product list with search and category filter. Data comes from SQLite.
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int? _selectedCategoryId; // null means "All"

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Product> _filter(List<Product> all) {
    final String q = _query.trim().toLowerCase();
    return all.where((product) {
      final bool categoryMatches =
          _selectedCategoryId == null ||
              product.category.id == _selectedCategoryId;
      final bool textMatches = q.isEmpty ||
          product.name.toLowerCase().contains(q) ||
          product.sku.toLowerCase().contains(q);
      return categoryMatches && textMatches;
    }).toList();
  }

  Widget _buildChip(String label, int? categoryId) {
    final bool selected = _selectedCategoryId == categoryId;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _selectedCategoryId = categoryId),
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
    final ProductProvider provider = context.watch<ProductProvider>();
    final List<Product> products = _filter(provider.products);

    // If the selected category was deleted, fall back to "All".
    final bool categoryStillExists = _selectedCategoryId == null ||
        provider.categories.any((c) => c.id == _selectedCategoryId);
    if (!categoryStillExists) _selectedCategoryId = null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products', style: AppTextStyles.title),
        centerTitle: false,
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (context) => const ProductFormScreen(),
          ),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
      ),
      body: ResponsiveBody(
        maxWidth: 1000,
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : provider.loadError != null && provider.products.isEmpty
                ? ErrorView(
                    message: provider.loadError!,
                    onRetry: () => provider.load(),
                  )
                : Column(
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
                      textInputAction: TextInputAction.search,
                      decoration: AppInputDecoration.build(
                        hint: 'Search by name or SKU',
                        prefixIcon: Icons.search,
                        suffixIcon: _query.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                              ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 42,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.pagePadding,
                      ),
                      children: [
                        _buildChip('All', null),
                        for (final Category category in provider.categories)
                          _buildChip(category.name, category.id),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.pagePadding,
                      12,
                      AppConstants.pagePadding,
                      8,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${products.length} products',
                        style: AppTextStyles.caption,
                      ),
                    ),
                  ),
                  Expanded(
                    child: products.isEmpty
                        ? EmptyState(
                            icon: Icons.search_off,
                            title: 'No products found',
                            message: provider.products.isEmpty
                                ? 'Tap "Add product" to create your first product.'
                                : 'Try a different name or choose another category.',
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.fromLTRB(
                              AppConstants.pagePadding,
                              0,
                              AppConstants.pagePadding,
                              96,
                            ),
                            gridDelegate:
                                const SliverGridDelegateWithMaxCrossAxisExtent(
                              maxCrossAxisExtent: 520,
                              mainAxisExtent: 112,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                            ),
                            itemCount: products.length,
                            itemBuilder: (context, index) {
                              final Product product = products[index];
                              return ProductCard(
                                product: product,
                                onTap: () =>
                                    ProductDetailsScreen.open(context, product),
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
