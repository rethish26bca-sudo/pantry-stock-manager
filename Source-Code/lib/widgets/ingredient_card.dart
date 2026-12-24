import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/ingredient.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class IngredientCard extends StatelessWidget {
  final Ingredient ingredient;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const IngredientCard({
    super.key,
    required this.ingredient,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isLow = ingredient.isLowStock;
    final catColor = AppColors.categoryColor(ingredient.category);
    final unitShort = AppConstants.unitShort(ingredient.unit);

    final statusColor = isLow ? AppColors.lowStock : AppColors.inStock;
    final statusBg = isLow
        ? (isDark ? AppColors.lowStock.withValues(alpha: 0.22) : AppColors.lowStockBg)
        : (isDark ? AppColors.inStock.withValues(alpha: 0.22) : AppColors.inStockBg);

    final borderColor = isLow
        ? (isDark ? AppColors.lowStock.withValues(alpha: 0.65) : AppColors.lowStockBorder)
        : (isDark ? AppColors.darkBorder : AppColors.border);

    return Card(
      color: isDark ? AppColors.darkSurface : AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: borderColor, width: isLow ? 1.4 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: catColor.withValues(alpha: isDark ? 0.22 : 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      AppConstants.categoryIcon(ingredient.category),
                      color: catColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ingredient.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              ingredient.category,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isLow
                                        ? Icons.warning_amber_rounded
                                        : Icons.check_circle_rounded,
                                    size: 12,
                                    color: statusColor,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    ingredient.stockStatusLabel,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: statusColor,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Edit ingredient',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.edit_outlined,
                          size: 20,
                          color: isDark ? AppColors.secondary : AppColors.primary,
                        ),
                        onPressed: onEdit,
                      ),
                      IconButton(
                        tooltip: 'Delete ingredient',
                        visualDensity: VisualDensity.compact,
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: AppColors.lowStock,
                        ),
                        onPressed: onDelete,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              AppConstants.formatQuantity(ingredient.quantity),
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: isLow
                                    ? AppColors.lowStock
                                    : (isDark ? AppColors.secondary : AppColors.primary),
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${ingredient.unit} ($unitShort)',
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: ingredient.stockRatio,
                            minHeight: 6,
                            backgroundColor: isDark
                                ? AppColors.darkSurfaceVariant
                                : AppColors.surfaceVariant,
                            valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Min level: ${AppConstants.formatQuantity(ingredient.minStockLevel)} $unitShort'
                          '${ingredient.expiryDate != null ? '  •  Exp: ${DateFormat('dd MMM yyyy').format(ingredient.expiryDate!)}' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: ingredient.isExpired
                                ? AppColors.lowStock
                                : ingredient.isExpiringSoon
                                    ? AppColors.warning
                                    : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                            fontWeight: (ingredient.isExpired || ingredient.isExpiringSoon)
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Decrease stock',
                          visualDensity: VisualDensity.compact,
                          onPressed: ingredient.quantity > 0 ? onDecrement : null,
                          icon: const Icon(Icons.remove_rounded, size: 18),
                        ),
                        IconButton(
                          tooltip: 'Increase stock',
                          visualDensity: VisualDensity.compact,
                          onPressed: onIncrement,
                          icon: Icon(
                            Icons.add_rounded,
                            size: 18,
                            color: isDark ? AppColors.secondary : AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
