import 'package:flutter/material.dart';

import '../core/theme/app_input_decoration.dart';
import '../core/theme/app_text_styles.dart';

/// A dropdown list with a label above it, styled like [CustomTextField].
class CustomDropdown<T> extends StatelessWidget {
  const CustomDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    required this.items,
    required this.onChanged,
    this.value,
    this.validator,
  });

  final String label;
  final String hint;
  final IconData prefixIcon;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? Function(T?)? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.bodyStrong),
        const SizedBox(height: 8),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: onChanged,
          validator: validator,
          isExpanded: true,
          borderRadius: BorderRadius.circular(14),
          decoration: AppInputDecoration.build(
            hint: hint,
            prefixIcon: prefixIcon,
          ),
        ),
      ],
    );
  }
}
