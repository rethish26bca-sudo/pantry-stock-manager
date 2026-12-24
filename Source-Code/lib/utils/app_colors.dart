import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Forest Green & Light Green Palette
  static const Color primary = Color(0xFF1B5E20);
  static const Color primaryMedium = Color(0xFF2E7D32);
  static const Color primaryLight = Color(0xFF4CAF50);
  static const Color secondary = Color(0xFF66BB6A);
  static const Color secondarySoft = Color(0xFFE8F5E9);
  static const Color accent = Color(0xFF81C784);

  // Neutrals (Light)
  static const Color background = Color(0xFFF5F7F5);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFEDF2ED);
  static const Color border = Color(0xFFDCE4DC);
  static const Color textPrimary = Color(0xFF1A241B);
  static const Color textSecondary = Color(0xFF5A6B5C);
  static const Color textMuted = Color(0xFF88968A);

  // Neutrals (Dark)
  static const Color darkBackground = Color(0xFF0F1710);
  static const Color darkSurface = Color(0xFF182419);
  static const Color darkSurfaceVariant = Color(0xFF223124);
  static const Color darkBorder = Color(0xFF2E4230);
  static const Color darkTextPrimary = Color(0xFFF0F5F0);
  static const Color darkTextSecondary = Color(0xFFADC0AF);

  // Semantic Status Colors
  static const Color inStock = Color(0xFF2E7D32);
  static const Color inStockBg = Color(0xFFE8F5E9);
  static const Color lowStock = Color(0xFFD32F2F);
  static const Color lowStockBg = Color(0xFFFFEBEE);
  static const Color lowStockBorder = Color(0xFFEF9A9A);
  static const Color warning = Color(0xFFEF6C00);
  static const Color warningBg = Color(0xFFFFF3E0);
  static const Color info = Color(0xFF1565C0);
  static const Color infoBg = Color(0xFFE3F2FD);

  // Category Accent Colors
  static const Map<String, Color> categoryColors = {
    'Vegetables': Color(0xFF2E7D32),
    'Fruits': Color(0xFFE65100),
    'Grains': Color(0xFF8D6E63),
    'Spices': Color(0xFFC62828),
    'Dairy Products': Color(0xFF1565C0),
    'Pulses': Color(0xFF6D4C41),
    'Oils': Color(0xFFF9A825),
    'Other Ingredients': Color(0xFF546E7A),
  };

  static Color categoryColor(String category) {
    return categoryColors[category] ?? primaryMedium;
  }

  // Brand Gradients
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32), Color(0xFF43A047)],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF144718), Color(0xFF1B5E20), Color(0xFF2E7D32)],
  );
}
