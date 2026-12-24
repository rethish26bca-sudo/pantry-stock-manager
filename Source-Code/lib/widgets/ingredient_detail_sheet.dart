import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/ingredient.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class IngredientDetailSheet extends StatelessWidget {
  final Ingredient ingredient;
  final VoidCallback onEdit;
  final VoidCallback onUpdateStock;
  final VoidCallback onDelete;

  const IngredientDetailSheet({
    super.key,
    required this.ingredient,
    required this.onEdit,
    required this.onUpdateStock,
    required this.onDelete,
  });

  static Future<void> show(
    BuildContext context, {
    required Ingredient ingredient,
    required VoidCallback onEdit,
    required VoidCallback onUpdateStock,
    required VoidCallback onDelete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => IngredientDetailSheet(
        ingredient: ingredient,
        onEdit: onEdit,
        onUpdateStock: onUpdateStock,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final catColor = AppColors.categoryColor(ingredient.category);
    final isLow = ingredient.isLowStock;
    final statusColor = isLow ? AppColors.lowStock : AppColors.inStock;
    final unitShort = AppConstants.unitShort(ingredient.unit);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: catColor.withValues(alpha: isDark ? 0.25 : 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  AppConstants.categoryIcon(ingredient.category),
                  color: catColor,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ingredient.name,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          ingredient.category,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            ingredient.stockStatusLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: statusColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceVariant : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.inventory_2_outlined,
                  label: 'Available Quantity',
                  value:
                      '${AppConstants.formatQuantity(ingredient.quantity)} ${ingredient.unit} ($unitShort)',
                  valueColor: isLow ? AppColors.lowStock : AppColors.inStock,
                ),
                const Divider(height: 20),
                _DetailRow(
                  icon: Icons.notifications_active_outlined,
                  label: 'Minimum Stock Level',
                  value:
                      '${AppConstants.formatQuantity(ingredient.minStockLevel)} ${ingredient.unit} ($unitShort)',
                ),
                const Divider(height: 20),
                _DetailRow(
                  icon: Icons.event_outlined,
                  label: 'Expiry Date',
                  value: ingredient.expiryDate != null
                      ? DateFormat('dd MMM yyyy').format(ingredient.expiryDate!)
                      : 'Not set',
                  valueColor: ingredient.isExpired
                      ? AppColors.lowStock
                      : ingredient.isExpiringSoon
                          ? AppColors.warning
                          : null,
                ),
                const Divider(height: 20),
                _DetailRow(
                  icon: Icons.schedule_rounded,
                  label: 'Last Updated',
                  value: DateFormat('dd MMM yyyy, hh:mm a').format(ingredient.updatedAt),
                ),
                if (ingredient.notes != null && ingredient.notes!.isNotEmpty) ...[
                  const Divider(height: 20),
                  _DetailRow(
                    icon: Icons.sticky_note_2_outlined,
                    label: 'Notes',
                    value: ingredient.notes!,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    onUpdateStock();
                  },
                  icon: const Icon(Icons.exposure_plus_1_rounded),
                  label: const Text('Update Stock'),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  onEdit();
                },
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('Edit'),
              ),
              const SizedBox(width: 8),
              IconButton.outlined(
                tooltip: 'Delete',
                style: IconButton.styleFrom(
                  foregroundColor: AppColors.lowStock,
                  side: const BorderSide(color: AppColors.lowStock),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  onDelete();
                },
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ),
      ],
    );
  }
}
