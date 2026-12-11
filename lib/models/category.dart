import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// The icons and colours a category can use.
class CategoryStyle {
  CategoryStyle._();

  static const Map<String, IconData> icons = {
    'checkroom': Icons.checkroom,
    'dry_cleaning': Icons.dry_cleaning,
    'child_friendly': Icons.child_friendly,
    'watch': Icons.watch_outlined,
    'style': Icons.style_outlined,
    'bag': Icons.shopping_bag_outlined,
  };

  static const List<Color> colors = [
    AppColors.men,
    AppColors.women,
    AppColors.kids,
    AppColors.accessories,
    AppColors.warning,
    AppColors.success,
  ];
}

/// A product category such as Men, Women or Kids.
class Category {
  const Category({
    this.id,
    required this.name,
    required this.colorValue,
    required this.iconKey,
  });

  final int? id;
  final String name;
  final int colorValue;
  final String iconKey;

  Color get color => Color(colorValue);

  IconData get icon => CategoryStyle.icons[iconKey] ?? Icons.sell_outlined;

  factory Category.fromMap(Map<String, Object?> map) {
    return Category(
      id: map['id'] as int,
      name: map['name'] as String,
      colorValue: map['color'] as int,
      iconKey: map['icon'] as String,
    );
  }

  /// Values to save in the database (the id is created by SQLite).
  Map<String, Object?> toMap() {
    return {'name': name, 'color': colorValue, 'icon': iconKey};
  }

  @override
  bool operator ==(Object other) => other is Category && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
