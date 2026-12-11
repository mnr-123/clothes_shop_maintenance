import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/auth/auth_gate.dart';

/// The root widget. It sets up the theme and starts at the AuthGate,
/// which decides whether to show Login or the main app.
class ClothesShopApp extends StatelessWidget {
  const ClothesShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
    );
  }
}
