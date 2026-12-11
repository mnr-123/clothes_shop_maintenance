import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui_helpers.dart';
import '../../core/utils/validators.dart';
import '../../models/category.dart';
import '../../providers/product_provider.dart';
import '../../widgets/app_card.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/responsive_body.dart';

/// Category management: add, rename, recolour and delete categories.
class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  Future<void> _delete(BuildContext context, Category category) async {
    final bool confirmed = await confirmAction(
      context,
      title: 'Delete category?',
      message: '"${category.name}" will be removed.',
      confirmLabel: 'Delete',
      isDanger: true,
    );
    if (!confirmed || !context.mounted) return;
    final String? error =
        await context.read<ProductProvider>().deleteCategory(category.id!);
    if (!context.mounted) return;
    showAppMessage(context, error ?? 'Category deleted.');
  }

  @override
  Widget build(BuildContext context) {
    final ProductProvider provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories', style: AppTextStyles.title),
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showDialog<void>(
          context: context,
          builder: (dialogContext) => const _CategoryDialog(),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add category'),
      ),
      body: ResponsiveBody(
        maxWidth: 640,
        child: provider.categories.isEmpty
            ? const EmptyState(
                icon: Icons.category_outlined,
                title: 'No categories',
                message: 'Add categories such as Men, Women or Kids.',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.pagePadding,
                  4,
                  AppConstants.pagePadding,
                  96,
                ),
                itemCount: provider.categories.length,
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final Category category = provider.categories[index];
                  final int count = provider.productCountForCategory(category.id!);
                  return AppCard(
                    padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: category.color.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(category.icon, color: category.color),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(category.name, style: AppTextStyles.bodyStrong),
                              const SizedBox(height: 2),
                              Text('$count products', style: AppTextStyles.caption),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (dialogContext) =>
                                _CategoryDialog(category: category),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          icon: const Icon(
                            Icons.delete_outline,
                            color: AppColors.danger,
                          ),
                          onPressed: () => _delete(context, category),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({this.category});

  final Category? category;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _iconKey;
  late int _colorValue;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final Category? c = widget.category;
    _nameController = TextEditingController(text: c?.name ?? '');
    _iconKey = c?.iconKey ?? CategoryStyle.icons.keys.first;
    _colorValue = c?.colorValue ?? CategoryStyle.colors.first.toARGB32();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final Category category = Category(
      id: widget.category?.id,
      name: _nameController.text.trim(),
      colorValue: _colorValue,
      iconKey: _iconKey,
    );
    final String? error =
        await context.read<ProductProvider>().saveCategory(category);

    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _error = error;
      });
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.category == null ? 'Add category' : 'Edit category'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomTextField(
                label: 'Name',
                hint: 'For example: Footwear',
                prefixIcon: Icons.category_outlined,
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                validator: (value) =>
                    Validators.requiredField(value, 'a category name'),
              ),
              const SizedBox(height: 16),
              const Text('Icon', style: AppTextStyles.bodyStrong),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final MapEntry<String, IconData> entry
                      in CategoryStyle.icons.entries)
                    InkWell(
                      onTap: () => setState(() => _iconKey = entry.key),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: _iconKey == entry.key
                              ? AppColors.primary.withValues(alpha: 0.12)
                              : Colors.transparent,
                          border: Border.all(
                            color: _iconKey == entry.key
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: Icon(entry.value, color: AppColors.textPrimary),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Colour', style: AppTextStyles.bodyStrong),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final Color color in CategoryStyle.colors)
                    InkWell(
                      onTap: () =>
                          setState(() => _colorValue = color.toARGB32()),
                      customBorder: const CircleBorder(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _colorValue == color.toARGB32()
                                ? AppColors.textPrimary
                                : Colors.transparent,
                            width: 3,
                          ),
                        ),
                      ),
                    ),
                ],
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
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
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
