import 'package:flutter/material.dart';

/// The colour palette of the whole app.
class AppColors {
  AppColors._();

  // Brand colours
  static const Color primary = Color(0xFF1D4ED8);
  static const Color navy = Color(0xFF0F1E3D);
  static const Color accent = Color(0xFFF2A93B);

  // Surfaces and lines
  static const Color background = Color(0xFFF5F7FB);
  static const Color surface = Colors.white;
  static const Color border = Color(0xFFE4E8F0);

  // Text
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);

  // Status colours
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color danger = Color(0xFFDC2626);

  // One colour for each product category
  static const Color men = Color(0xFF2563EB);
  static const Color women = Color(0xFFDB2777);
  static const Color kids = Color(0xFF0D9488);
  static const Color accessories = Color(0xFF7C3AED);
}
