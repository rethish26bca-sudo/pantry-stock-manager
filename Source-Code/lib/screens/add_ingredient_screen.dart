import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/ingredient.dart';
import '../providers/ingredient_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';

class AddIngredientScreen extends StatefulWidget {
  final Ingredient? existingIngredient;

  const AddIngredientScreen({super.key, this.existingIngredient});

  bool get isEditing => existingIngredient != null;

  @override
  State<AddIngredientScreen> createState() => _AddIngredientScreenState();
}

class _AddIngredientScreenState extends State<AddIngredientScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _minStockController;
  late final TextEditingController _notesController;

  late String _selectedCategory;
  late String _selectedUnit;
  DateTime? _expiryDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final item = widget.existingIngredient;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(
      text: item != null ? AppConstants.formatQuantity(item.quantity) : '',
    );
    _minStockController = TextEditingController(
      text: item != null ? AppConstants.formatQuantity(item.minStockLevel) : '',
    );
    _notesController = TextEditingController(text: item?.notes ?? '');
    _selectedCategory = item?.category ?? AppConstants.categories.first;
    _selectedUnit = item?.unit ?? AppConstants.units.first;
    _expiryDate = item?.expiryDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _minStockController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final initial = _expiryDate ?? now.add(const Duration(days: 30));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now.subtract(const Duration(days: 365)))
          ? now
          : initial,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
      helpText: 'Select expiry date (optional)',
    );
    if (picked != null && mounted) {
      setState(() => _expiryDate = picked);
    }
  }

  Future<void> _saveIngredient() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final provider = context.read<IngredientProvider>();
    final name = _nameController.text.trim();
    final qty = double.parse(_quantityController.text.trim());
    final minStock = double.parse(_minStockController.text.trim());
    final notes = _notesController.text.trim();

    // Prevent duplicate ingredient entries while allowing quantity updates
    final duplicate = await provider.findDuplicate(
      name,
      excludeId: widget.existingIngredient?.id,
    );

    if (duplicate != null && mounted) {
      setState(() => _isSaving = false);
      final action = await showDialog<String>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          icon: const Icon(Icons.inventory_rounded, color: AppColors.warning, size: 34),
          title: const Text('Ingredient Already Exists'),
          content: Text(
            '"${duplicate.name}" is already in your pantry with '
            '${AppConstants.formatQuantity(duplicate.quantity)} ${duplicate.unit}.\n\n'
            'Would you like to add ${AppConstants.formatQuantity(qty)} '
            '${AppConstants.unitShort(_selectedUnit)} to the existing stock instead?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, 'cancel'),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'merge'),
              child: const Text('Update Existing'),
            ),
          ],
        ),
      );

      if (action == 'merge' && mounted) {
        final ok = await provider.updateIngredient(
          duplicate.copyWith(
            quantity: double.parse((duplicate.quantity + qty).toStringAsFixed(2)),
            minStockLevel: minStock,
            expiryDate: _expiryDate ?? duplicate.expiryDate,
            notes: notes.isNotEmpty ? notes : duplicate.notes,
          ),
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Updated "${duplicate.name}" stock quantity.'
                  : 'Failed to update existing ingredient.',
            ),
          ),
        );
        if (ok) Navigator.pop(context, true);
      }
      return;
    }

    bool success;
    if (widget.isEditing) {
      final updated = widget.existingIngredient!.copyWith(
        name: name,
        category: _selectedCategory,
        quantity: qty,
        unit: _selectedUnit,
        minStockLevel: minStock,
        expiryDate: _expiryDate,
        clearExpiryDate: _expiryDate == null,
        notes: notes.isEmpty ? null : notes,
        clearNotes: notes.isEmpty,
      );
      success = await provider.updateIngredient(updated);
    } else {
      final created = Ingredient(
        name: name,
        category: _selectedCategory,
        quantity: qty,
        unit: _selectedUnit,
        minStockLevel: minStock,
        expiryDate: _expiryDate,
        notes: notes.isEmpty ? null : notes,
      );
      success = await provider.addIngredient(created);
    }

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (success) {
      final isLow = qty <= minStock;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? '"$name" updated (${isLow ? 'LOW STOCK' : 'IN STOCK'}).'
                : '"$name" added to pantry (${isLow ? 'LOW STOCK' : 'IN STOCK'}).',
          ),
          backgroundColor: isLow ? AppColors.lowStock : AppColors.primary,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Could not save ingredient.'),
          backgroundColor: AppColors.lowStock,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qtyVal = double.tryParse(_quantityController.text.trim());
    final minVal = double.tryParse(_minStockController.text.trim());
    final showPreview = qtyVal != null && minVal != null && qtyVal >= 0 && minVal >= 0;
    final willBeLow = showPreview && qtyVal <= minVal;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Ingredient' : 'Add Ingredient'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: [
                  // Header banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppColors.heroGradient,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            widget.isEditing
                                ? Icons.edit_note_rounded
                                : Icons.add_shopping_cart_rounded,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.isEditing
                                    ? 'Update Pantry Item'
                                    : 'New Pantry Ingredient',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Low-stock alerts trigger automatically when quantity ≤ minimum.',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Ingredient Name
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Ingredient Name *',
                      hintText: 'e.g., Basmati Rice, Tomatoes, Olive Oil',
                      prefixIcon: Icon(Icons.restaurant_menu_rounded),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter the ingredient name';
                      }
                      if (value.trim().length < 2) {
                        return 'Ingredient name must be at least 2 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Category Dropdown
                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Category *',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                    items: AppConstants.categories.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Row(
                          children: [
                            Icon(
                              AppConstants.categoryIcon(category),
                              size: 18,
                              color: AppColors.categoryColor(category),
                            ),
                            const SizedBox(width: 10),
                            Text(category),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedCategory = value);
                      }
                    },
                  ),
                  const SizedBox(height: 16),

                  // Quantity & Measurement Unit
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: TextFormField(
                          controller: _quantityController,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          onChanged: (_) => setState(() {}),
                          decoration: const InputDecoration(
                            labelText: 'Quantity *',
                            hintText: 'e.g., 2.5',
                            prefixIcon: Icon(Icons.scale_outlined),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Required';
                            }
                            final parsed = double.tryParse(value.trim());
                            if (parsed == null || parsed < 0) {
                              return 'Enter ≥ 0';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 5,
                        child: DropdownButtonFormField<String>(
                          initialValue: _selectedUnit,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Unit *',
                            prefixIcon: Icon(Icons.straighten_rounded),
                          ),
                          items: AppConstants.units.map((unit) {
                            return DropdownMenuItem(
                              value: unit,
                              child: Text(
                                '$unit (${AppConstants.unitShort(unit)})',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedUnit = value);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Minimum Stock Level
                  TextFormField(
                    controller: _minStockController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Minimum Stock Level *',
                      hintText: 'e.g., 1',
                      suffixText: AppConstants.unitShort(_selectedUnit),
                      prefixIcon: const Icon(Icons.notifications_active_outlined),
                      helperText: 'Alert triggers when available stock ≤ this level.',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a minimum stock level';
                      }
                      final parsed = double.tryParse(value.trim());
                      if (parsed == null || parsed < 0) {
                        return 'Enter a valid number (0 or greater)';
                      }
                      return null;
                    },
                  ),

                  if (showPreview) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: willBeLow ? AppColors.lowStockBg : AppColors.inStockBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: willBeLow ? AppColors.lowStockBorder : AppColors.accent,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            willBeLow
                                ? Icons.warning_amber_rounded
                                : Icons.check_circle_rounded,
                            color: willBeLow ? AppColors.lowStock : AppColors.inStock,
                            size: 20,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              willBeLow
                                  ? 'Automatic Status: LOW STOCK — will appear in Low Stock alerts.'
                                  : 'Automatic Status: IN STOCK — sufficient quantity available.',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: willBeLow ? AppColors.lowStock : AppColors.inStock,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Expiry Date (Optional)
                  InkWell(
                    onTap: _pickExpiryDate,
                    borderRadius: BorderRadius.circular(14),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'Expiry Date (Optional)',
                        prefixIcon: const Icon(Icons.event_outlined),
                        suffixIcon: _expiryDate != null
                            ? IconButton(
                                tooltip: 'Clear expiry date',
                                icon: const Icon(Icons.close_rounded),
                                onPressed: () => setState(() => _expiryDate = null),
                              )
                            : const Icon(Icons.calendar_today_outlined, size: 18),
                      ),
                      child: Text(
                        _expiryDate != null
                            ? DateFormat('dd MMM yyyy').format(_expiryDate!)
                            : 'Tap to select expiry date',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: _expiryDate != null
                              ? theme.colorScheme.onSurface
                              : theme.hintColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Notes (Optional)
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Notes (Optional)',
                      hintText: 'Storage shelf, brand preference, or reminders...',
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 42),
                        child: Icon(Icons.sticky_note_2_outlined),
                      ),
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Save and Cancel Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _isSaving ? null : () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          onPressed: _isSaving ? null : _saveIngredient,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Icon(
                                  widget.isEditing ? Icons.save_rounded : Icons.check_rounded,
                                ),
                          label: Text(
                            widget.isEditing ? 'Save Changes' : 'Save Ingredient',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
