import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ingredient.dart';
import '../providers/ingredient_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../widgets/ingredient_card.dart';
import '../widgets/ingredient_detail_sheet.dart';
import '../widgets/restock_dialog.dart';
import '../widgets/search_bar.dart';
import 'add_ingredient_screen.dart';

class IngredientsScreen extends StatefulWidget {
  const IngredientsScreen({super.key});

  @override
  State<IngredientsScreen> createState() => _IngredientsScreenState();
}

class _IngredientsScreenState extends State<IngredientsScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openEdit(Ingredient item) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddIngredientScreen(existingIngredient: item)),
    );
  }

  Future<void> _restock(Ingredient item) async {
    final newQty = await RestockDialog.show(context, item);
    if (newQty == null || !mounted) return;
    await context.read<IngredientProvider>().updateQuantity(item, newQty);
    if (!mounted) return;
    final isLow = newQty <= item.minStockLevel;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${item.name}: ${AppConstants.formatQuantity(newQty)} '
          '${AppConstants.unitShort(item.unit)} (${isLow ? 'LOW STOCK' : 'IN STOCK'}).',
        ),
        backgroundColor: isLow ? AppColors.lowStock : AppColors.primary,
      ),
    );
  }

  Future<void> _confirmDelete(Ingredient item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.lowStock, size: 32),
        title: const Text('Delete Ingredient?'),
        content: Text(
          'Are you sure you want to delete "${item.name}" from your pantry?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.lowStock),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && item.id != null && mounted) {
      await context.read<IngredientProvider>().deleteIngredient(item.id!);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Deleted "${item.name}".')),
        );
      }
    }
  }

  String _sortLabel(SortOption option) {
    return switch (option) {
      SortOption.newestFirst => 'Newest',
      SortOption.nameAsc => 'A–Z',
      SortOption.nameDesc => 'Z–A',
      SortOption.lowestStock => 'Lowest Stock',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<IngredientProvider>(
      builder: (context, provider, _) {
        if (_searchController.text != provider.searchQuery) {
          _searchController.value = TextEditingValue(
            text: provider.searchQuery,
            selection: TextSelection.collapsed(offset: provider.searchQuery.length),
          );
        }

        final items = provider.filteredIngredients;
        final categories = ['All', ...AppConstants.categories];

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 12, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Pantry Ingredients',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                '${items.length} of ${provider.totalCount} ingredient${provider.totalCount == 1 ? '' : 's'} shown',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        PopupMenuButton<SortOption>(
                          tooltip: 'Sort ingredients',
                          initialValue: provider.sortOption,
                          onSelected: provider.setSortOption,
                          itemBuilder: (_) => SortOption.values
                              .map(
                                (opt) => PopupMenuItem(
                                  value: opt,
                                  child: Row(
                                    children: [
                                      if (provider.sortOption == opt)
                                        const Icon(Icons.check_rounded, size: 18)
                                      else
                                        const SizedBox(width: 18),
                                      const SizedBox(width: 8),
                                      Text(_sortLabel(opt)),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                          child: Chip(
                            avatar: const Icon(Icons.sort_rounded, size: 16),
                            label: Text(_sortLabel(provider.sortOption)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Search Bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: PantrySearchBar(
                      controller: _searchController,
                      onChanged: provider.setSearchQuery,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Stock Status Chips
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Wrap(
                      spacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: provider.stockFilter == StockFilter.all,
                          onSelected: (_) => provider.setStockFilter(StockFilter.all),
                        ),
                        ChoiceChip(
                          label: Text('In Stock (${provider.availableCount})'),
                          selected: provider.stockFilter == StockFilter.inStock,
                          onSelected: (_) => provider.setStockFilter(StockFilter.inStock),
                        ),
                        ChoiceChip(
                          label: Text('Low Stock (${provider.lowStockCount})'),
                          selected: provider.stockFilter == StockFilter.lowStock,
                          selectedColor: AppColors.lowStock,
                          onSelected: (_) => provider.setStockFilter(StockFilter.lowStock),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Category Filter Strip
                  SizedBox(
                    height: 44,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        final selected = provider.selectedCategory == category;
                        return FilterChip(
                          label: Text(category),
                          selected: selected,
                          showCheckmark: false,
                          avatar: category == 'All'
                              ? null
                              : Icon(
                                  AppConstants.categoryIcon(category),
                                  size: 16,
                                  color: selected
                                      ? Colors.white
                                      : AppColors.categoryColor(category),
                                ),
                          onSelected: (_) => provider.setCategory(category),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),

                  // List
                  Expanded(
                    child: items.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(28),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.search_off_rounded,
                                    size: 56,
                                    color: theme.colorScheme.onSurface.withValues(alpha: 0.35),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    provider.totalCount == 0
                                        ? 'No ingredients yet'
                                        : 'No matching ingredients',
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    provider.totalCount == 0
                                        ? 'Add your first ingredient to start building your digital pantry.'
                                        : 'Try clearing your search or choosing another category.',
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  if (provider.totalCount > 0) ...[
                                    const SizedBox(height: 14),
                                    OutlinedButton.icon(
                                      onPressed: provider.resetFilters,
                                      icon: const Icon(Icons.filter_alt_off_rounded),
                                      label: const Text('Clear Filters'),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: provider.loadIngredients,
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                              itemCount: items.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                final step = AppConstants.stepForUnit(item.unit);
                                return IngredientCard(
                                  ingredient: item,
                                  onTap: () => IngredientDetailSheet.show(
                                    context,
                                    ingredient: item,
                                    onEdit: () => _openEdit(item),
                                    onUpdateStock: () => _restock(item),
                                    onDelete: () => _confirmDelete(item),
                                  ),
                                  onEdit: () => _openEdit(item),
                                  onDelete: () => _confirmDelete(item),
                                  onIncrement: () => provider.adjustQuantity(item, step),
                                  onDecrement: () => provider.adjustQuantity(item, -step),
                                );
                              },
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
