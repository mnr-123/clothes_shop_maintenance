import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:clothes_shop_maintenance/core/constants/app_constants.dart';
import 'package:clothes_shop_maintenance/models/category.dart';
import 'package:clothes_shop_maintenance/models/product.dart';
import 'package:clothes_shop_maintenance/screens/auth/login_screen.dart';
import 'package:clothes_shop_maintenance/screens/auth/register_screen.dart';
import 'package:clothes_shop_maintenance/widgets/empty_state.dart';
import 'package:clothes_shop_maintenance/widgets/error_view.dart';
import 'package:clothes_shop_maintenance/widgets/product_card.dart';
import 'package:clothes_shop_maintenance/widgets/stock_badge.dart';

const Category _men = Category(
  id: 1,
  name: 'Men',
  colorValue: 0xFF2563EB,
  iconKey: 'checkroom',
);

Product _product(int stock) => Product(
      id: 1,
      name: 'Classic Oxford Shirt',
      category: _men,
      price: 1850,
      stock: stock,
      description: '',
      sku: 'S-1',
      sizes: const ['M'],
    );

/// Makes the test screen tall enough, so no button is off-screen.
void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  setUp(() => AppConstants.lowStockLimit = AppConstants.defaultLowStockLimit);

  group('LoginScreen', () {
    testWidgets('shows validation messages for an empty form', (tester) async {
      _useTallScreen(tester);
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(find.text('Please enter your email'), findsOneWidget);
      expect(find.text('Please enter your password'), findsOneWidget);
    });

    testWidgets('rejects a short password', (tester) async {
      _useTallScreen(tester);
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      await tester.enterText(find.byType(TextFormField).at(0), 'a@b.com');
      await tester.enterText(find.byType(TextFormField).at(1), '123');
      await tester.tap(find.text('Sign in'));
      await tester.pump();

      expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    });

    testWidgets('show and hide password button works', (tester) async {
      _useTallScreen(tester);
      await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

      expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
      await tester.tap(find.byIcon(Icons.visibility_outlined));
      await tester.pump();
      expect(find.byIcon(Icons.visibility_off_outlined), findsOneWidget);
    });
  });

  group('RegisterScreen', () {
    testWidgets('detects passwords that do not match', (tester) async {
      _useTallScreen(tester);
      await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));

      await tester.enterText(find.byType(TextFormField).at(0), 'Test User');
      await tester.enterText(find.byType(TextFormField).at(1), 'a@b.com');
      await tester.enterText(find.byType(TextFormField).at(2), '123456');
      await tester.enterText(find.byType(TextFormField).at(3), '654321');
      await tester.tap(find.text('Create account'));
      await tester.pump();

      expect(find.text('Passwords do not match'), findsOneWidget);
    });
  });

  group('Reusable widgets', () {
    testWidgets('StockBadge shows the three stock states', (tester) async {
      for (final MapEntry<int, String> entry in {
        0: 'Out of stock',
        5: '5 left',
        20: '20 in stock',
      }.entries) {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(body: StockBadge(product: _product(entry.key))),
          ),
        );
        expect(find.text(entry.value), findsOneWidget);
      }
    });

    testWidgets('ProductCard shows details and can be tapped', (tester) async {
      int taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              height: 112,
              child: ProductCard(product: _product(20), onTap: () => taps++),
            ),
          ),
        ),
      );

      expect(find.text('Classic Oxford Shirt'), findsOneWidget);
      expect(find.text('Men'), findsOneWidget);
      expect(find.text('৳ 1,850'), findsOneWidget);

      await tester.tap(find.byType(ProductCard));
      expect(taps, 1);
    });

    testWidgets('EmptyState shows its texts', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: EmptyState(
              icon: Icons.search_off,
              title: 'No products found',
              message: 'Try again.',
            ),
          ),
        ),
      );
      expect(find.text('No products found'), findsOneWidget);
      expect(find.text('Try again.'), findsOneWidget);
    });

    testWidgets('ErrorView calls retry', (tester) async {
      int retries = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ErrorView(message: 'Database error', onRetry: () => retries++),
          ),
        ),
      );
      expect(find.text('Database error'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      expect(retries, 1);
    });
  });
}
