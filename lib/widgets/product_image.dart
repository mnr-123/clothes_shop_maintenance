import 'package:flutter/material.dart';

import '../models/category.dart';

/// A placeholder picture for a product. The app has no real photos,
/// so we draw a tinted tile with the category icon instead.
/// If [size] is null, the tile fills the space it is given.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.category,
    this.size,
    this.iconSize = 34,
    this.radius = 16,
  });

  final Category category;
  final double? size;
  final double iconSize;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            category.color.withValues(alpha: 0.22),
            category.color.withValues(alpha: 0.07),
          ],
        ),
      ),
      child: Center(
        child: Icon(category.icon, size: iconSize, color: category.color),
      ),
    );
  }
}
