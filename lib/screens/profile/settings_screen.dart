import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/ui_helpers.dart';
import '../../core/utils/validators.dart';
import '../../providers/product_provider.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/info_banner.dart';
import '../../widgets/responsive_body.dart';

/// Shop settings: the shop name and the low stock limit.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _limitController;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final SettingsProvider settings = context.read<SettingsProvider>();
    _nameController = TextEditingController(text: settings.shopName);
    _limitController = TextEditingController(text: '${settings.lowStockLimit}');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _limitController.dispose();
    super.dispose();
  }

  String? _validateLimit(String? value) {
    final int? number = int.tryParse((value ?? '').trim());
    if (number == null || number < 1 || number > 1000) {
      return 'Enter a whole number from 1 to 1000';
    }
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });

    final String? error = await context.read<SettingsProvider>().save(
          shopName: _nameController.text,
          lowStockLimit: int.parse(_limitController.text.trim()),
        );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _saving = false;
        _error = error;
      });
      return;
    }

    // Products must be rebuilt so low stock labels use the new limit.
    await context.read<ProductProvider>().load();
    if (!mounted) return;
    showAppMessage(context, 'Settings saved.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop settings', style: AppTextStyles.title),
        backgroundColor: AppColors.background,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: ResponsiveBody(
          maxWidth: 640,
          child: SingleChildScrollView(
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
                    label: 'Shop name',
                    hint: 'Your shop name',
                    prefixIcon: Icons.storefront_outlined,
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: (value) =>
                        Validators.requiredField(value, 'the shop name'),
                  ),
                  const SizedBox(height: 16),
                  CustomTextField(
                    label: 'Low stock limit (units)',
                    hint: 'For example: 10',
                    prefixIcon: Icons.warning_amber_rounded,
                    controller: _limitController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    validator: _validateLimit,
                    onFieldSubmitted: (_) => _save(),
                  ),
                  const SizedBox(height: 12),
                  const InfoBanner(
                    message:
                        'A product with this many units or fewer is shown as '
                        '"low stock" on the Dashboard, Products and Inventory.',
                  ),
                  const SizedBox(height: 24),
                  if (_error != null) ...[
                    ErrorBanner(message: _error!),
                    const SizedBox(height: 16),
                  ],
                  CustomButton(
                    label: _saving ? 'Saving...' : 'Save settings',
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
