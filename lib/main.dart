import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/maintenance_provider.dart';
import 'providers/product_provider.dart';
import 'providers/report_provider.dart';
import 'providers/sales_provider.dart';
import 'providers/settings_provider.dart';
import 'repositories/maintenance_repository.dart';
import 'repositories/product_repository.dart';
import 'repositories/report_repository.dart';
import 'repositories/sale_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/user_repository.dart';

/// The first function that Flutter runs.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Settings are loaded BEFORE the first screen is drawn, because the
  // low stock limit changes how products are shown.
  final SettingsProvider settings = SettingsProvider(SettingsRepository());
  await settings.load();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => AuthProvider(UserRepository())..init(),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(ProductRepository())..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => SalesProvider(SaleRepository())..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => MaintenanceProvider(MaintenanceRepository())..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => ReportProvider(ReportRepository()),
        ),
      ],
      child: const ClothesShopApp(),
    ),
  );
}
