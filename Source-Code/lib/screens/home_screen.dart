import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/ingredient.dart';
import '../providers/ingredient_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import '../widgets/dashboard_card.dart';
import '../widgets/ingredient_detail_sheet.dart';
import '../widgets/restock_dialog.dart';
import '../widgets/search_bar.dart';
import 'add_ingredient_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _openAddScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AddIngredientScreen()),
    );
  }

  void _openEditScreen(Ingredient item) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AddIngredientScreen(existingIngredient: item)),
    );
  }

  Future<void> _restockItem(Ingredient item) async {
    final newQty = await RestockDialog.show(context, item);
    if (newQty == null || !mounted) return;
    final provider = context.read<IngredientProvider>();
    final ok = await provider.updateQuantity(item, newQty);
    if (!mounted) return;
    if (ok) {
      final isLow = newQty <= item.minStockLevel;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${item.name} updated to ${AppConstants.formatQuantity(newQty)} '
            '${AppConstants.unitShort(item.unit)} (${isLow ? 'LOW STOCK' : 'IN STOCK'}).',
          ),
          backgroundColor: isLow ? AppColors.lowStock : AppColors.primary,
        ),
      );
    }
  }

  Future<void> _confirmDelete(Ingredient item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Ingredient?'),
        content: Text(
          'Remove "${item.name}" from your pantry inventory? This action cannot be undone.',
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
          SnackBar(content: Text('Removed "${item.name}" from pantry.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Consumer<IngredientProvider>(
      builder: (context, provider, _) {
        final lowItems = provider.lowStockIngredients;
        final recentItems = provider.recentlyAddedIngredients;
        final catCounts = provider.categoryCounts;

        return SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 920),
              child: RefreshIndicator(
                onRefresh: provider.loadIngredients,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  children: [
                    // Hero Welcome Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: AppColors.heroGradient,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.25),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.eco_rounded,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${_greeting()}, Home Cook!',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      AppConstants.appTagline,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.85),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  lowItems.isEmpty
                                      ? 'All pantry staples are well stocked today.'
                                      : '${lowItems.length} item${lowItems.length == 1 ? '' : 's'} running low — avoid running out unexpectedly.',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: AppColors.primary,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                ),
                                onPressed: _openAddScreen,
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Quick Add'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Search bar
                    PantrySearchBar(
                      controller: _searchController,
                      hintText: 'Check if an ingredient is already in your pantry...',
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (query) {
                        provider.openIngredientsWithQuery(query);
                      },
                    ),
                    const SizedBox(height: 18),

                    // Dashboard Statistics
                    Row(
                      children: [
                        Expanded(
                          child: DashboardCard(
                            title: 'Total Items',
                            value: '${provider.totalCount}',
                            subtitle: 'Tracked in pantry',
                            icon: Icons.inventory_2_rounded,
                            accentColor: isDark ? AppColors.secondary : AppColors.primary,
                            onTap: () {
                              provider.resetFilters();
                              provider.setTabIndex(1);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DashboardCard(
                            title: 'Available',
                            value: '${provider.availableCount}',
                            subtitle: 'Healthy stock',
                            icon: Icons.check_circle_rounded,
                            accentColor: AppColors.inStock,
                            onTap: () {
                              provider.setCategory('All');
                              provider.setStockFilter(StockFilter.inStock);
                              provider.setTabIndex(1);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DashboardCard(
                            title: 'Low Stock',
                            value: '${provider.lowStockCount}',
                            subtitle: 'Needs restock',
                            icon: Icons.warning_amber_rounded,
                            accentColor: AppColors.lowStock,
                            backgroundColor: provider.lowStockCount > 0
                                ? (isDark
                                    ? AppColors.lowStock.withValues(alpha: 0.14)
                                    : AppColors.lowStockBg)
                                : null,
                            onTap: provider.openLowStockFilter,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Category Shortcuts
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Ingredient Categories',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            provider.resetFilters();
                            provider.setTabIndex(1);
                          },
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 104,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: AppConstants.categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 10),
                        itemBuilder: (context, index) {
                          final category = AppConstants.categories[index];
                          final color = AppColors.categoryColor(category);
                          final count = catCounts[category] ?? 0;

                          return InkWell(
                            onTap: () => provider.openCategory(category),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              width: 106,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkSurface : AppColors.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isDark ? AppColors.darkBorder : AppColors.border,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: isDark ? 0.22 : 0.12),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      AppConstants.categoryIcon(category),
                                      color: color,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(height: 7),
                                  Text(
                                    category.split(' ').first,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '$count item${count == 1 ? '' : 's'}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.58),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Low-Stock Warning Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.warning_amber_rounded,
                              color: AppColors.lowStock,
                              size: 20,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Low-Stock Warnings',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        if (lowItems.isNotEmpty)
                          TextButton(
                            onPressed: provider.openLowStockFilter,
                            child: const Text('See All'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (lowItems.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.inStock.withValues(alpha: 0.16)
                              : AppColors.inStockBg,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.verified_rounded,
                              color: AppColors.inStock,
                              size: 26,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'No low-stock alerts right now! Everything is above its minimum level.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.inStock,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      ...lowItems.take(3).map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Card(
                                color: isDark
                                    ? AppColors.lowStock.withValues(alpha: 0.12)
                                    : AppColors.lowStockBg,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  side: BorderSide(
                                    color: isDark
                                        ? AppColors.lowStock.withValues(alpha: 0.45)
                                        : AppColors.lowStockBorder,
                                  ),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 4,
                                  ),
                                  leading: Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: AppColors.lowStock.withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.priority_high_rounded,
                                      color: AppColors.lowStock,
                                      size: 20,
                                    ),
                                  ),
                                  title: Text(
                                    item.name,
                                    style: const TextStyle(fontWeight: FontWeight.w700),
                                  ),
                                  subtitle: Text(
                                    '${AppConstants.formatQuantity(item.quantity)} '
                                    '${AppConstants.unitShort(item.unit)} left '
                                    '(min ${AppConstants.formatQuantity(item.minStockLevel)})',
                                    style: const TextStyle(
                                      color: AppColors.lowStock,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  trailing: TextButton.icon(
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.lowStock,
                                    ),
                                    onPressed: () => _restockItem(item),
                                    icon: const Icon(Icons.add_circle_outline, size: 18),
                                    label: const Text('Restock'),
                                  ),
                                ),
                              ),
                            ),
                          ),
                    const SizedBox(height: 22),

                    // Recently Added Ingredients
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recently Added',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            provider.resetFilters();
                            provider.setTabIndex(1);
                          },
                          child: const Text('Manage All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (recentItems.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : AppColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isDark ? AppColors.darkBorder : AppColors.border,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.kitchen_outlined,
                              size: 46,
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Your pantry is empty',
                              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tap Quick Add to start tracking your kitchen ingredients.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      )
                    else
                      ...recentItems.map((item) {
                        final catColor = AppColors.categoryColor(item.category);
                        final isLow = item.isLowStock;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            child: ListTile(
                              onTap: () => IngredientDetailSheet.show(
                                context,
                                ingredient: item,
                                onEdit: () => _openEditScreen(item),
                                onUpdateStock: () => _restockItem(item),
                                onDelete: () => _confirmDelete(item),
                              ),
                              leading: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: catColor.withValues(alpha: isDark ? 0.22 : 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  AppConstants.categoryIcon(item.category),
                                  color: catColor,
                                ),
                              ),
                              title: Text(
                                item.name,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                              subtitle: Text(item.category),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${AppConstants.formatQuantity(item.quantity)} '
                                    '${AppConstants.unitShort(item.unit)}',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14,
                                      color: isLow
                                          ? AppColors.lowStock
                                          : (isDark
                                              ? AppColors.secondary
                                              : AppColors.primary),
                                    ),
                                  ),
                                  Text(
                                    item.stockStatusLabel,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: isLow
                                          ? AppColors.lowStock
                                          : AppColors.inStock,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
