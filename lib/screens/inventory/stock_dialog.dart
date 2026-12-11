import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/ui_helpers.dart';
import '../../core/utils/validators.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../../widgets/custom_dropdown.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/error_banner.dart';

/// Opens the "Update stock" dialog.
/// If [product] is null, the dialog lets the user choose a product.
Future<void> showStockDialog(BuildContext context, {Product? product}) async {
  final bool? saved = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StockDialog(product: product),
  );
  if (saved == true && context.mounted) {
    showAppMessage(context, 'Stock updated.');
  }
}

/// A dialog to add stock (restock) or remove stock (damage, loss, correction).
/// Every change is saved in the stock history.
class StockDialog extends StatefulWidget {
  const StockDialog({super.key, this.product});

  final Product? product;

  @override
  State<StockDialog> createState() => _StockDialogState();
}

class _StockDialogState extends State<StockDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  Product? _selected;
  bool _isAdd = true;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selected = widget.product;
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final int quantity = int.parse(_quantityController.text.trim());

    setState(() {
      _saving = true;
      _error = null;
    });

    final String? error = await context.read<ProductProvider>().adjustStock(
          productId: _selected!.id!,
          change: _isAdd ? quantity : -quantity,
          reason: _isAdd ? 'restock' : 'adjustment',
          note: _noteController.text.trim(),
        );

    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final List<Product> products = context.watch<ProductProvider>().products;

    return AlertDialog(
      title: const Text('Update stock'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.product == null) ...[
                CustomDropdown<Product>(
                  label: 'Product',
                  hint: 'Choose a product',
                  prefixIcon: Icons.checkroom,
                  value: _selected,
                  items: [
                    for (final Product product in products)
                      DropdownMenuItem<Product>(
                        value: product,
                        child: Text(
                          product.name,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _selected = value),
                  validator: (value) =>
                      value == null ? 'Please choose a product' : null,
                ),
                const SizedBox(height: 16),
              ] else ...[
                Text(
                  widget.product!.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text('Current stock: ${widget.product!.stock} units'),
                const SizedBox(height: 16),
              ],
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment<bool>(
                      value: true,
                      label: Text('Add stock'),
                      icon: Icon(Icons.add),
                    ),
                    ButtonSegment<bool>(
                      value: false,
                      label: Text('Remove'),
                      icon: Icon(Icons.remove),
                    ),
                  ],
                  selected: {_isAdd},
                  onSelectionChanged: (selection) =>
                      setState(() => _isAdd = selection.first),
                ),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Quantity',
                hint: 'Number of units',
                prefixIcon: Icons.numbers,
                controller: _quantityController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                validator: Validators.positiveWholeNumber,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Note (optional)',
                hint: _isAdd ? 'For example: New delivery' : 'For example: Damaged',
                prefixIcon: Icons.notes,
                controller: _noteController,
                textCapitalization: TextCapitalization.sentences,
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                ErrorBanner(message: _error!),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(_saving ? 'Saving...' : 'Save'),
        ),
      ],
    );
  }
}
