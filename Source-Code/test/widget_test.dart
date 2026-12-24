import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pantry_stock_manager/models/ingredient.dart';
import 'package:pantry_stock_manager/providers/ingredient_provider.dart';
import 'package:pantry_stock_manager/screens/add_ingredient_screen.dart';
import 'package:pantry_stock_manager/screens/main_navigation_screen.dart';
import 'package:pantry_stock_manager/utils/app_constants.dart';
import 'package:pantry_stock_manager/utils/app_theme.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Ingredient Model & Low-Stock Detection', () {
    test('detects LOW STOCK when quantity <= minStockLevel', () {
      final low = Ingredient(
        name: 'Tomatoes',
        category: 'Vegetables',
        quantity: 1.0,
        unit: 'Kilograms',
        minStockLevel: 1.0,
      );
      expect(low.isLowStock, isTrue);
      expect(low.stockStatusLabel, equals('LOW STOCK'));
    });

    test('detects IN STOCK when quantity > minStockLevel', () {
      final healthy = Ingredient(
        name: 'Basmati Rice',
        category: 'Grains',
        quantity: 4.5,
        unit: 'Kilograms',
        minStockLevel: 2.0,
      );
      expect(healthy.isLowStock, isFalse);
      expect(healthy.stockStatusLabel, equals('IN STOCK'));
    });

    test('detects OUT OF STOCK when quantity is 0', () {
      final empty = Ingredient(
        name: 'Olive Oil',
        category: 'Oils',
        quantity: 0,
        unit: 'Millilitres',
        minStockLevel: 500,
      );
      expect(empty.isOutOfStock, isTrue);
      expect(empty.isLowStock, isTrue);
      expect(empty.stockStatusLabel, equals('OUT OF STOCK'));
    });

    test('round-trips SQLite map serialization accurately', () {
      final now = DateTime(2026, 12, 24, 12, 0);
      final expiry = DateTime(2027, 3, 15);
      final original = Ingredient(
        id: 7,
        name: 'Turmeric Powder',
        category: 'Spices',
        quantity: 250,
        unit: 'Grams',
        minStockLevel: 100,
        expiryDate: expiry,
        notes: 'Organic jar',
        createdAt: now,
        updatedAt: now,
      );
      final decoded = Ingredient.fromMap(original.toMap());
      expect(decoded.id, equals(7));
      expect(decoded.name, equals('Turmeric Powder'));
      expect(decoded.category, equals('Spices'));
      expect(decoded.quantity, equals(250));
      expect(decoded.unit, equals('Grams'));
      expect(decoded.minStockLevel, equals(100));
      expect(decoded.notes, equals('Organic jar'));
      expect(decoded.expiryDate, equals(expiry));
    });

    test('formats quantities cleanly', () {
      expect(AppConstants.formatQuantity(2.0), equals('2'));
      expect(AppConstants.formatQuantity(2.5), equals('2.5'));
      expect(AppConstants.formatQuantity(0.75), equals('0.75'));
    });
  });

  group('UI Smoke Tests', () {
    testWidgets('renders bottom navigation with 4 tabs', (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => IngredientProvider(),
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const MainNavigationScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final navBar = find.byType(NavigationBar);
      expect(find.descendant(of: navBar, matching: find.text('Home')), findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Ingredients')), findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Low Stock')), findsOneWidget);
      expect(find.descendant(of: navBar, matching: find.text('Settings')), findsOneWidget);
      expect(find.text('Total Items'), findsOneWidget);
    });

    testWidgets('validates required fields on AddIngredientScreen', (tester) async {
      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => IngredientProvider(),
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const AddIngredientScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Save Ingredient'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save Ingredient'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter the ingredient name'), findsOneWidget);
      expect(find.text('Please enter a minimum stock level'), findsOneWidget);
    });
  });
}
