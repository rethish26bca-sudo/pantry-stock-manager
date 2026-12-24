import 'package:flutter/material.dart';
import '../models/ingredient.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class RestockDialog {
  RestockDialog._();

  static Future<double?> show(BuildContext context, Ingredient ingredient) {
    final controller = TextEditingController(
      text: AppConstants.formatQuantity(ingredient.quantity),
    );
    final unitShort = AppConstants.unitShort(ingredient.unit);
    final step = AppConstants.stepForUnit(ingredient.unit);
    String? errorText;

    return showDialog<double>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            void bump(double delta) {
              final current = double.tryParse(controller.text.trim()) ?? ingredient.quantity;
              final next = (current + delta).clamp(0.0, 100000.0);
              controller.text = AppConstants.formatQuantity(next);
              setState(() => errorText = null);
            }

            final parsed = double.tryParse(controller.text.trim()) ?? ingredient.quantity;
            final willBeLow = parsed <= ingredient.minStockLevel;

            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                'Update Stock',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ingredient.name,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Minimum level: ${AppConstants.formatQuantity(ingredient.minStockLevel)} $unitShort',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    autofocus: true,
                    onChanged: (_) => setState(() => errorText = null),
                    decoration: InputDecoration(
                      labelText: 'New Quantity (${ingredient.unit})',
                      suffixText: unitShort,
                      errorText: errorText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ActionChip(
                        label: Text('-${AppConstants.formatQuantity(step)}'),
                        onPressed: () => bump(-step),
                      ),
                      ActionChip(
                        label: Text('+${AppConstants.formatQuantity(step)}'),
                        onPressed: () => bump(step),
                      ),
                      ActionChip(
                        label: Text('+${AppConstants.formatQuantity(step * 2)}'),
                        onPressed: () => bump(step * 2),
                      ),
                      ActionChip(
                        label: Text(
                          'Set above min',
                          style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                        ),
                        onPressed: () {
                          final target = ingredient.minStockLevel + step;
                          controller.text = AppConstants.formatQuantity(target);
                          setState(() => errorText = null);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: willBeLow ? AppColors.lowStockBg : AppColors.inStockBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          willBeLow ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                          size: 16,
                          color: willBeLow ? AppColors.lowStock : AppColors.inStock,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            willBeLow
                                ? 'Status will be LOW STOCK'
                                : 'Status will change to IN STOCK',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: willBeLow ? AppColors.lowStock : AppColors.inStock,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    final value = double.tryParse(controller.text.trim());
                    if (value == null || value < 0) {
                      setState(() => errorText = 'Enter a valid number (0 or greater)');
                      return;
                    }
                    Navigator.pop(dialogContext, value);
                  },
                  child: const Text('Save Stock'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
