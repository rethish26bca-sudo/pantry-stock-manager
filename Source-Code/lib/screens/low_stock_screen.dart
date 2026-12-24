import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ingredient.dart';
import '../providers/ingredient_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../widgets/restock_dialog.dart';

class LowStockScreen extends StatelessWidget {
  const LowStockScreen({super.key});

  Future<void> _updateStock(BuildContext context, Ingredient item) async {
    final newQty = await RestockDialog.show(context, item);
    if (newQty == null || !context.mounted) return;
    final ok = await context.read<IngredientProvider>().updateQuantity(item, newQty);
    if (!context.mounted) return;
    if (ok) {
      final isLow = newQty <= item.minStockLevel;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isLow
                ? '${item.name} updated, still LOW STOCK.'
                : '${item.name} restocked — status changed to IN STOCK!',
          ),
          backgroundColor: isLow ? AppColors.lowStock : AppColors.primary,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Consumer<IngredientProvider>(
      builder: (context, provider, _) {
        final lowItems = provider.lowStockIngredients;

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 100),
                children: [
                  Text(
                    'Low-Stock Alerts',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Ingredients where available quantity is at or below minimum stock level.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),

                  if (lowItems.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 44),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.inStock.withValues(alpha: 0.14)
                            : AppColors.inStockBg,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.inStock.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_circle_rounded,
                              size: 56,
                              color: AppColors.inStock,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Your Pantry Is Well Stocked!',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.inStock,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'There are no low-stock ingredients right now. We will alert you automatically as soon as any item drops to or below its minimum threshold.',
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.lowStock.withValues(alpha: 0.18)
                            : AppColors.lowStockBg,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: isDark
                              ? AppColors.lowStock.withValues(alpha: 0.5)
                              : AppColors.lowStockBorder,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.lowStock.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.warning_amber_rounded,
                              color: AppColors.lowStock,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${lowItems.length} Ingredient${lowItems.length == 1 ? '' : 's'} Need Restocking',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: AppColors.lowStock,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Tap Update Stock after purchasing to restore status to IN STOCK.',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...lowItems.map((item) {
                      final unitShort = AppConstants.unitShort(item.unit);
                      final shortage = (item.minStockLevel - item.quantity)
                          .clamp(0.0, double.infinity);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          color: isDark ? AppColors.darkSurface : AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                            side: BorderSide(
                              color: isDark
                                  ? AppColors.lowStock.withValues(alpha: 0.55)
                                  : AppColors.lowStockBorder,
                              width: 1.3,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppColors.lowStock.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        AppConstants.categoryIcon(item.category),
                                        color: AppColors.lowStock,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.name,
                                            style: theme.textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          Text(
                                            item.category,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.lowStock.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        item.stockStatusLabel,
                                        style: const TextStyle(
                                          color: AppColors.lowStock,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 10.5,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: item.stockRatio,
                                    minHeight: 8,
                                    backgroundColor: isDark
                                        ? AppColors.darkSurfaceVariant
                                        : AppColors.lowStockBg,
                                    valueColor: const AlwaysStoppedAnimation<Color>(
                                      AppColors.lowStock,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Current: ${AppConstants.formatQuantity(item.quantity)} $unitShort',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.lowStock,
                                            ),
                                          ),
                                          Text(
                                            'Minimum: ${AppConstants.formatQuantity(item.minStockLevel)} $unitShort'
                                            '${shortage > 0 ? '  •  Short by ${AppConstants.formatQuantity(shortage)} $unitShort' : '  •  At threshold'}',
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    FilledButton.icon(
                                      onPressed: () => _updateStock(context, item),
                                      icon: const Icon(Icons.add_shopping_cart_rounded, size: 17),
                                      label: const Text('Update Stock'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
