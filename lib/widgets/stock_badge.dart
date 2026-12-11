import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../models/product.dart';

/// A small coloured pill that shows the stock status of a product.
class StockBadge extends StatelessWidget {
  const StockBadge({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final Color color;
    final String text;

    if (product.isOutOfStock) {
      color = AppColors.danger;
      text = 'Out of stock';
    } else if (product.isLowStock) {
      color = AppColors.warning;
      text = '${product.stock} left';
    } else {
      color = AppColors.success;
      text = '${product.stock} in stock';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
