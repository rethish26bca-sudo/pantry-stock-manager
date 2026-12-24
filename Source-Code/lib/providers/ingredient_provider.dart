import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../models/ingredient.dart';
import '../utils/app_constants.dart';

enum StockFilter { all, inStock, lowStock }

enum SortOption { nameAsc, nameDesc, newestFirst, lowestStock }

class IngredientProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;

  static const String _themePrefKey = 'pantry_theme_mode';

  List<Ingredient> _ingredients = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedCategory = 'All';
  StockFilter _stockFilter = StockFilter.all;
  SortOption _sortOption = SortOption.newestFirst;
  ThemeMode _themeMode = ThemeMode.light;
  int _currentTabIndex = 0;

  // ---------- Getters ----------

  List<Ingredient> get allIngredients => List.unmodifiable(_ingredients);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  StockFilter get stockFilter => _stockFilter;
  SortOption get sortOption => _sortOption;
  ThemeMode get themeMode => _themeMode;
  int get currentTabIndex => _currentTabIndex;
  String get storageEngineLabel => _db.storageEngineLabel;

  int get totalCount => _ingredients.length;

  int get lowStockCount => _ingredients.where((item) => item.isLowStock).length;

  int get availableCount => _ingredients.where((item) => !item.isLowStock).length;

  int get expiringSoonCount =>
      _ingredients.where((item) => item.isExpiringSoon || item.isExpired).length;

  List<Ingredient> get lowStockIngredients {
    final list = _ingredients.where((item) => item.isLowStock).toList();
    list.sort((a, b) => a.stockRatio.compareTo(b.stockRatio));
    return list;
  }

  List<Ingredient> get recentlyAddedIngredients {
    final list = List<Ingredient>.from(_ingredients);
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list.take(5).toList();
  }

  Map<String, int> get categoryCounts {
    final counts = <String, int>{
      for (final category in AppConstants.categories) category: 0,
    };
    for (final item in _ingredients) {
      counts[item.category] = (counts[item.category] ?? 0) + 1;
    }
    return counts;
  }

  DateTime? get lastUpdatedAt {
    if (_ingredients.isEmpty) return null;
    return _ingredients
        .map((e) => e.updatedAt)
        .reduce((a, b) => a.isAfter(b) ? a : b);
  }

  List<Ingredient> get filteredIngredients {
    final query = _searchQuery.trim().toLowerCase();

    final list = _ingredients.where((item) {
      if (query.isNotEmpty) {
        final matchesName = item.name.toLowerCase().contains(query);
        final matchesCategory = item.category.toLowerCase().contains(query);
        final matchesNotes = (item.notes ?? '').toLowerCase().contains(query);
        if (!matchesName && !matchesCategory && !matchesNotes) {
          return false;
        }
      }

      if (_selectedCategory != 'All' && item.category != _selectedCategory) {
        return false;
      }

      switch (_stockFilter) {
        case StockFilter.inStock:
          if (item.isLowStock) return false;
          break;
        case StockFilter.lowStock:
          if (!item.isLowStock) return false;
          break;
        case StockFilter.all:
          break;
      }

      return true;
    }).toList();

    switch (_sortOption) {
      case SortOption.nameAsc:
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
        break;
      case SortOption.nameDesc:
        list.sort((a, b) => b.name.toLowerCase().compareTo(a.name.toLowerCase()));
        break;
      case SortOption.lowestStock:
        list.sort((a, b) => a.stockRatio.compareTo(b.stockRatio));
        break;
      case SortOption.newestFirst:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
    }

    return list;
  }

  // ---------- Initialization ----------

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _loadThemePreference();
      await _db.seedIfFirstLaunch();
      _ingredients = await _db.getAllIngredients();
    } catch (e) {
      _errorMessage = 'Failed to load pantry data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadIngredients() async {
    try {
      _ingredients = await _db.getAllIngredients();
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Could not refresh ingredients: $e';
      notifyListeners();
    }
  }

  Future<String> getDatabasePathLabel() => _db.getDatabasePathLabel();

  // ---------- Navigation & Filters ----------

  void setTabIndex(int index) {
    if (_currentTabIndex == index) return;
    _currentTabIndex = index;
    notifyListeners();
  }

  void openCategory(String category) {
    _selectedCategory = category;
    _stockFilter = StockFilter.all;
    _currentTabIndex = 1;
    notifyListeners();
  }

  void openLowStockFilter() {
    _currentTabIndex = 2;
    notifyListeners();
  }

  void openIngredientsWithQuery(String query) {
    _searchQuery = query;
    _selectedCategory = 'All';
    _stockFilter = StockFilter.all;
    _currentTabIndex = 1;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setStockFilter(StockFilter filter) {
    _stockFilter = filter;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = 'All';
    _stockFilter = StockFilter.all;
    _sortOption = SortOption.newestFirst;
    notifyListeners();
  }

  // ---------- Theme Persistence ----------

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_themePrefKey);
    switch (saved) {
      case 'dark':
        _themeMode = ThemeMode.dark;
        break;
      case 'system':
        _themeMode = ThemeMode.system;
        break;
      case 'light':
      default:
        _themeMode = ThemeMode.light;
        break;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    final value = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
    await prefs.setString(_themePrefKey, value);
  }

  // ---------- CRUD Operations ----------

  Future<Ingredient?> findDuplicate(String name, {int? excludeId}) async {
    final existing = await _db.findByName(name);
    if (existing == null) return null;
    if (excludeId != null && existing.id == excludeId) return null;
    return existing;
  }

  Future<bool> addIngredient(Ingredient ingredient) async {
    try {
      await _db.insertIngredient(ingredient);
      _ingredients = await _db.getAllIngredients();
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to add ingredient: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateIngredient(Ingredient ingredient) async {
    try {
      await _db.updateIngredient(ingredient);
      _ingredients = await _db.getAllIngredients();
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update ingredient: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateQuantity(Ingredient ingredient, double newQuantity) async {
    final clamped = newQuantity < 0 ? 0.0 : newQuantity;
    final rounded = double.parse(clamped.toStringAsFixed(2));
    return updateIngredient(ingredient.copyWith(quantity: rounded));
  }

  Future<bool> adjustQuantity(Ingredient ingredient, double delta) async {
    return updateQuantity(ingredient, ingredient.quantity + delta);
  }

  Future<bool> deleteIngredient(int id) async {
    try {
      await _db.deleteIngredient(id);
      _ingredients = await _db.getAllIngredients();
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete ingredient: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> clearAllIngredients() async {
    try {
      await _db.clearAllIngredients();
      _ingredients = [];
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to clear inventory: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> loadSampleData() async {
    try {
      await _db.insertSampleData();
      _ingredients = await _db.getAllIngredients();
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to load sample pantry items: $e';
      notifyListeners();
      return false;
    }
  }
}
