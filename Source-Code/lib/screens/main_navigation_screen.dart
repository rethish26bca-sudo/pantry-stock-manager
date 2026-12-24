import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/ingredient_provider.dart';
import '../utils/app_colors.dart';
import 'add_ingredient_screen.dart';
import 'home_screen.dart';
import 'ingredients_screen.dart';
import 'low_stock_screen.dart';
import 'settings_screen.dart';

class MainNavigationScreen extends StatelessWidget {
  const MainNavigationScreen({super.key});

  static const List<Widget> _screens = [
    HomeScreen(),
    IngredientsScreen(),
    LowStockScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<IngredientProvider>(
      builder: (context, provider, _) {
        final lowCount = provider.lowStockCount;
        final currentIndex = provider.currentTabIndex;

        return Scaffold(
          body: IndexedStack(
            index: currentIndex,
            children: _screens,
          ),
          floatingActionButton: (currentIndex == 0 || currentIndex == 1)
              ? FloatingActionButton.extended(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const AddIngredientScreen()),
                    );
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text(
                    'Add Item',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: currentIndex,
            onDestinationSelected: provider.setTabIndex,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.kitchen_outlined),
                selectedIcon: Icon(Icons.kitchen_rounded),
                label: 'Ingredients',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: lowCount > 0,
                  backgroundColor: AppColors.lowStock,
                  label: Text(
                    lowCount > 99 ? '99+' : '$lowCount',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                  child: const Icon(Icons.warning_amber_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: lowCount > 0,
                  backgroundColor: AppColors.lowStock,
                  label: Text(
                    lowCount > 99 ? '99+' : '$lowCount',
                    style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
                  ),
                  child: const Icon(Icons.warning_amber_rounded),
                ),
                label: 'Low Stock',
              ),
              const NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
            ],
          ),
        );
      },
    );
  }
}
