import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/ui_helpers.dart';
import '../../core/utils/validators.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/error_banner.dart';

/// Opens the "Change password" dialog.
Future<void> showChangePasswordDialog(BuildContext context) async {
  final bool? changed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => const _ChangePasswordDialog(),
  );
  if (changed == true && context.mounted) {
    showAppMessage(context, 'Password changed.');
  }
}

class _ChangePasswordDialog extends StatefulWidget {
  const _ChangePasswordDialog();

  @override
  State<_ChangePasswordDialog> createState() => _ChangePasswordDialogState();
}

class _ChangePasswordDialogState extends State<_ChangePasswordDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });

    final String? error = await context.read<AuthProvider>().changePassword(
          currentPassword: _currentController.text,
          newPassword: _newController.text,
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
    return AlertDialog(
      title: const Text('Change password'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                label: 'Current password',
                hint: 'Your current password',
                prefixIcon: Icons.lock_outline,
                controller: _currentController,
                isPassword: true,
                textInputAction: TextInputAction.next,
                validator: Validators.password,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'New password',
                hint: 'At least 6 characters',
                prefixIcon: Icons.lock_reset,
                controller: _newController,
                isPassword: true,
                textInputAction: TextInputAction.next,
                validator: Validators.password,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                label: 'Confirm new password',
                hint: 'Type the new password again',
                prefixIcon: Icons.lock_reset,
                controller: _confirmController,
                isPassword: true,
                textInputAction: TextInputAction.done,
                validator: (value) =>
                    Validators.confirmPassword(value, _newController.text),
                onFieldSubmitted: (_) => _save(),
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
          child: Text(_saving ? 'Saving...' : 'Change'),
        ),
      ],
    );
  }
}
