import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui_helpers.dart';
import '../../core/utils/validators.dart';
import '../../models/category.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_dropdown.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/responsive_body.dart';
import '../categories/category_screen.dart';

/// Form to add a new product, or edit an existing one.
class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});

  /// If null, the form creates a new product.
  final Product? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _stockController;
  late final TextEditingController _skuController;
  late final TextEditingController _sizesController;
  late final TextEditingController _descriptionController;
  Category? _category;
  bool _saving = false;
  String? _error;

  bool get _isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    final Product? p = widget.product;
    final List<Category> categories = context.read<ProductProvider>().categories;

    _nameController = TextEditingController(text: p?.name ?? '');
    _priceController = TextEditingController(
      text: p == null
          ? ''
          : p.price.toStringAsFixed(p.price % 1 == 0 ? 0 : 2),
    );
    _stockController = TextEditingController();
    _skuController = TextEditingController(
      text: p?.sku ??
          'SKU-${DateTime.now().millisecondsSinceEpoch % 1000000}',
    );
    _sizesController = TextEditingController(text: p?.sizes.join(', ') ?? '');
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _category = p?.category ?? (categories.isNotEmpty ? categories.first : null);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _skuController.dispose();
    _sizesController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  List<String> _parseSizes(String text) {
    final List<String> sizes = text
        .split(',')
        .map((size) => size.trim())
        .where((size) => size.isNotEmpty)
        .toList();
    return sizes.isEmpty ? ['One size'] : sizes;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });

    final Product product = Product(
      id: widget.product?.id,
      name: _nameController.text.trim(),
      category: _category!,
      price: double.parse(_priceController.text.trim()),
      stock: widget.product?.stock ?? int.parse(_stockController.text.trim()),
      description: _descriptionController.text.trim(),
      sku: _skuController.text.trim().toUpperCase(),
      sizes: _parseSizes(_sizesController.text),
    );

    final String? error =
        await context.read<ProductProvider>().saveProduct(product);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _error = error;
      });
      return;
    }
    showAppMessage(context, _isEditing ? 'Product updated.' : 'Product added.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final List<Category> categories =
        context.watch<ProductProvider>().categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit product' : 'Add product',
          style: AppTextStyles.title,
        ),
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 640,
          child: categories.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'You need at least one category before adding a product.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body,
                        ),
                        const SizedBox(height: 16),
                        CustomButton(
                          label: 'Add a category',
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) => const CategoryScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.pagePadding,
                    4,
                    AppConstants.pagePadding,
                    24,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        CustomTextField(
                          label: 'Product name',
                          hint: 'For example: Classic Oxford Shirt',
                          prefixIcon: Icons.checkroom,
                          controller: _nameController,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: (value) => Validators.requiredField(
                            value,
                            'the product name',
                          ),
                        ),
                        const SizedBox(height: 16),
                        CustomDropdown<Category>(
                          label: 'Category',
                          hint: 'Choose a category',
                          prefixIcon: Icons.category_outlined,
                          value: _category,
                          items: [
                            for (final Category category in categories)
                              DropdownMenuItem<Category>(
                                value: category,
                                child: Text(category.name),
                              ),
                          ],
                          onChanged: (value) => setState(() => _category = value),
                          validator: (value) =>
                              value == null ? 'Please choose a category' : null,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Price (${AppConstants.currencySymbol})',
                          hint: 'For example: 1850',
                          prefixIcon: Icons.sell_outlined,
                          controller: _priceController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          validator: Validators.price,
                        ),
                        const SizedBox(height: 16),
                        if (_isEditing)
                          const InfoBanner(
                            message:
                                'To change the stock, use "Update stock" on the '
                                'product page. This way every change is recorded.',
                          )
                        else
                          CustomTextField(
                            label: 'Opening stock (units)',
                            hint: 'For example: 25',
                            prefixIcon: Icons.inventory_2_outlined,
                            controller: _stockController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            validator: Validators.wholeNumber,
                          ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'SKU (unique code)',
                          hint: 'For example: MEN-SH-001',
                          prefixIcon: Icons.qr_code_2,
                          controller: _skuController,
                          textCapitalization: TextCapitalization.characters,
                          textInputAction: TextInputAction.next,
                          validator: (value) =>
                              Validators.requiredField(value, 'a SKU code'),
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Sizes (separate with commas)',
                          hint: 'S, M, L, XL',
                          prefixIcon: Icons.straighten,
                          controller: _sizesController,
                          textInputAction: TextInputAction.next,
                        ),
                        const SizedBox(height: 16),
                        CustomTextField(
                          label: 'Description',
                          hint: 'Short description of the product',
                          prefixIcon: Icons.notes,
                          controller: _descriptionController,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                        ),
                        const SizedBox(height: 24),
                        if (_error != null) ...[
                          ErrorBanner(message: _error!),
                          const SizedBox(height: 16),
                        ],
                        CustomButton(
                          label: _saving
                              ? 'Saving...'
                              : (_isEditing ? 'Save changes' : 'Add product'),
                          onPressed: _saving ? null : _save,
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
