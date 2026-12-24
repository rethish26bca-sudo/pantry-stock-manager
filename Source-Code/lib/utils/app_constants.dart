import 'package:flutter/material.dart';

class AppConstants {
  AppConstants._();

  static const String appName = 'Pantry Stock Manager';
  static const String appTagline = 'Manage Your Pantry Smartly';
  static const String appVersion = '1.0.0';
  static const String databaseName = 'pantry_stock_manager.db';
  static const int databaseVersion = 1;

  static const List<String> categories = [
    'Vegetables',
    'Fruits',
    'Grains',
    'Spices',
    'Dairy Products',
    'Pulses',
    'Oils',
    'Other Ingredients',
  ];

  static const List<String> units = [
    'Kilograms',
    'Grams',
    'Litres',
    'Millilitres',
    'Pieces',
    'Packets',
  ];

  static const Map<String, String> unitAbbreviations = {
    'Kilograms': 'kg',
    'Grams': 'g',
    'Litres': 'L',
    'Millilitres': 'ml',
    'Pieces': 'pcs',
    'Packets': 'pkts',
  };

  static String unitShort(String unit) => unitAbbreviations[unit] ?? unit;

  static IconData categoryIcon(String category) {
    switch (category) {
      case 'Vegetables':
        return Icons.eco_rounded;
      case 'Fruits':
        return Icons.apple_rounded;
      case 'Grains':
        return Icons.grain_rounded;
      case 'Spices':
        return Icons.local_fire_department_rounded;
      case 'Dairy Products':
        return Icons.egg_alt_rounded;
      case 'Pulses':
        return Icons.spa_rounded;
      case 'Oils':
        return Icons.water_drop_rounded;
      case 'Other Ingredients':
      default:
        return Icons.kitchen_rounded;
    }
  }

  /// Suggested quick adjustment step based on measurement unit.
  static double stepForUnit(String unit) {
    switch (unit) {
      case 'Grams':
      case 'Millilitres':
        return 50;
      case 'Kilograms':
      case 'Litres':
        return 0.5;
      case 'Pieces':
      case 'Packets':
      default:
        return 1;
    }
  }

  static String formatQuantity(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
}
