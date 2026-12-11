import 'package:flutter/material.dart';

import '../home/dashboard_screen.dart';
import '../inventory/inventory_screen.dart';
import '../products/product_list_screen.dart';
import '../profile/profile_screen.dart';
import '../sales/sales_screen.dart';

/// The main frame of the app after login.
/// It holds the bottom navigation bar and shows one of the five tabs.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  void _goToTab(int index) {
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    // PopScope controls the Android Back button.
    // On any tab other than Dashboard, Back returns to the Dashboard.
    // On the Dashboard, Back closes the app as usual.
    return PopScope(
      canPop: _currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _goToTab(0);
        }
      },
      child: Scaffold(
        // IndexedStack keeps every tab alive, so search text and
        // scroll positions are not lost when you switch tabs.
        body: IndexedStack(
          index: _currentIndex,
          children: [
            DashboardScreen(onNavigate: _goToTab),
            const ProductListScreen(),
            const InventoryScreen(),
            const SalesScreen(),
            const ProfileScreen(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _goToTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.checkroom_outlined),
              selectedIcon: Icon(Icons.checkroom),
              label: 'Products',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Inventory',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Sales',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
