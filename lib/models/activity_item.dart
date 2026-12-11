import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// The kind of event shown in "Recent activities".
enum ActivityType {
  sale(Icons.receipt_long_outlined, AppColors.primary),
  restock(Icons.local_shipping_outlined, AppColors.success),
  maintenance(Icons.build_outlined, AppColors.accessories);

  const ActivityType(this.icon, this.color);

  final IconData icon;
  final Color color;
}

/// One line in the "Recent activities" list.
class ActivityItem {
  const ActivityItem({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.time,
  });

  final ActivityType type;
  final String title;
  final String subtitle;
  final DateTime time;
}
