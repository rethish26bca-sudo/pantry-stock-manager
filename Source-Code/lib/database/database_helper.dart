import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/ingredient.dart';
import '../utils/app_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static const String tableIngredients = 'ingredients';
  static const String _webStorageKey = 'pantry_ingredients_store_v1';
  static const String _webIdCounterKey = 'pantry_ingredients_next_id_v1';
  static const String _seededKey = 'pantry_has_seeded_v1';

  Database? _database;

  DatabaseHelper._internal();

  String get storageEngineLabel =>
      kIsWeb ? 'Local Browser Storage (Web adapter for SQLite schema)' : 'SQLite (sqflite)';

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('Direct SQLite Database object is not used on Web.');
    }
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, AppConstants.databaseName);

    return openDatabase(
      fullPath,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableIngredients (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        quantity REAL NOT NULL DEFAULT 0,
        unit TEXT NOT NULL,
        min_stock_level REAL NOT NULL DEFAULT 0,
        expiry_date TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  Future<String> getDatabasePathLabel() async {
    if (kIsWeb) return 'SharedPreferences (Web LocalStorage)';
    try {
      final dbPath = await getDatabasesPath();
      return p.join(dbPath, AppConstants.databaseName);
    } catch (_) {
      return AppConstants.databaseName;
    }
  }

  // ---------- Seed starter pantry items on first launch ----------

  Future<void> seedIfFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeeded = prefs.getBool(_seededKey) ?? false;
    if (hasSeeded) return;

    final existing = await getAllIngredients();
    if (existing.isEmpty) {
      await insertSampleData();
    }
    await prefs.setBool(_seededKey, true);
  }

  Future<void> insertSampleData() async {
    final now = DateTime.now();
    final samples = <Ingredient>[
      Ingredient(
        name: 'Basmati Rice',
        category: 'Grains',
        quantity: 4.5,
        unit: 'Kilograms',
        minStockLevel: 2.0,
        expiryDate: now.add(const Duration(days: 180)),
        notes: 'Aged long-grain rice in airtight container',
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Ingredient(
        name: 'Tomatoes',
        category: 'Vegetables',
        quantity: 0.5,
        unit: 'Kilograms',
        minStockLevel: 1.0,
        expiryDate: now.add(const Duration(days: 3)),
        notes: 'Need fresh tomatoes for curry base',
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
      Ingredient(
        name: 'Olive Oil',
        category: 'Oils',
        quantity: 300,
        unit: 'Millilitres',
        minStockLevel: 500,
        expiryDate: now.add(const Duration(days: 120)),
        notes: 'Extra virgin cold-pressed bottle',
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(hours: 12)),
      ),
      Ingredient(
        name: 'Toor Dal',
        category: 'Pulses',
        quantity: 2.0,
        unit: 'Kilograms',
        minStockLevel: 1.0,
        expiryDate: now.add(const Duration(days: 150)),
        notes: 'Top shelf pantry jar',
        createdAt: now.subtract(const Duration(days: 3)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      Ingredient(
        name: 'Fresh Milk',
        category: 'Dairy Products',
        quantity: 1,
        unit: 'Litres',
        minStockLevel: 1.5,
        expiryDate: now.add(const Duration(days: 2)),
        notes: 'Refrigerator door shelf',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 4)),
      ),
      Ingredient(
        name: 'Turmeric Powder',
        category: 'Spices',
        quantity: 250,
        unit: 'Grams',
        minStockLevel: 100,
        expiryDate: now.add(const Duration(days: 240)),
        notes: 'Organic spice tin',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Ingredient(
        name: 'Apples',
        category: 'Fruits',
        quantity: 6,
        unit: 'Pieces',
        minStockLevel: 4,
        expiryDate: now.add(const Duration(days: 7)),
        notes: 'Crisper drawer',
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 8)),
      ),
      Ingredient(
        name: 'Onions',
        category: 'Vegetables',
        quantity: 3.0,
        unit: 'Kilograms',
        minStockLevel: 1.5,
        expiryDate: now.add(const Duration(days: 20)),
        notes: 'Store in cool dry basket',
        createdAt: now.subtract(const Duration(hours: 18)),
        updatedAt: now.subtract(const Duration(hours: 18)),
      ),
      Ingredient(
        name: 'Red Chilli Powder',
        category: 'Spices',
        quantity: 80,
        unit: 'Grams',
        minStockLevel: 100,
        expiryDate: now.add(const Duration(days: 190)),
        notes: 'Running low — add to grocery list',
        createdAt: now.subtract(const Duration(hours: 10)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      Ingredient(
        name: 'Whole Wheat Pasta',
        category: 'Other Ingredients',
        quantity: 3,
        unit: 'Packets',
        minStockLevel: 1,
        expiryDate: now.add(const Duration(days: 210)),
        notes: '500g packets',
        createdAt: now.subtract(const Duration(hours: 5)),
        updatedAt: now.subtract(const Duration(hours: 5)),
      ),
    ];

    for (final item in samples) {
      await insertIngredient(item);
    }
  }

  // ---------- Web SharedPreferences Helpers ----------

  Future<List<Ingredient>> _readWebList() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_webStorageKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => Ingredient.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> _writeWebList(List<Ingredient> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(list.map((e) => e.toMap()).toList());
    await prefs.setString(_webStorageKey, encoded);
  }

  Future<int> _nextWebId() async {
    final prefs = await SharedPreferences.getInstance();
    final nextId = (prefs.getInt(_webIdCounterKey) ?? 0) + 1;
    await prefs.setInt(_webIdCounterKey, nextId);
    return nextId;
  }

  // ---------- CRUD Operations ----------

  Future<int> insertIngredient(Ingredient ingredient) async {
    final now = DateTime.now();
    final entry = ingredient.copyWith(createdAt: ingredient.createdAt, updatedAt: now);

    if (kIsWeb) {
      final list = await _readWebList();
      final newId = await _nextWebId();
      list.add(entry.copyWith(id: newId));
      await _writeWebList(list);
      return newId;
    }

    final db = await database;
    return db.insert(
      tableIngredients,
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Ingredient>> getAllIngredients() async {
    if (kIsWeb) {
      final list = await _readWebList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    }

    final db = await database;
    final maps = await db.query(
      tableIngredients,
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Ingredient.fromMap(map)).toList();
  }

  Future<Ingredient?> getIngredientById(int id) async {
    if (kIsWeb) {
      final list = await _readWebList();
      for (final item in list) {
        if (item.id == id) return item;
      }
      return null;
    }

    final db = await database;
    final maps = await db.query(
      tableIngredients,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Ingredient.fromMap(maps.first);
  }

  Future<Ingredient?> findByName(String name) async {
    final target = name.trim().toLowerCase();
    if (target.isEmpty) return null;

    if (kIsWeb) {
      final list = await _readWebList();
      for (final item in list) {
        if (item.name.trim().toLowerCase() == target) return item;
      }
      return null;
    }

    final db = await database;
    final maps = await db.query(
      tableIngredients,
      where: 'LOWER(TRIM(name)) = ?',
      whereArgs: [target],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Ingredient.fromMap(maps.first);
  }

  Future<int> updateIngredient(Ingredient ingredient) async {
    if (ingredient.id == null) {
      throw ArgumentError('Cannot update an ingredient without an id.');
    }
    final updated = ingredient.copyWith(updatedAt: DateTime.now());

    if (kIsWeb) {
      final list = await _readWebList();
      final idx = list.indexWhere((item) => item.id == updated.id);
      if (idx == -1) return 0;
      list[idx] = updated;
      await _writeWebList(list);
      return 1;
    }

    final db = await database;
    return db.update(
      tableIngredients,
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [updated.id],
    );
  }

  Future<int> deleteIngredient(int id) async {
    if (kIsWeb) {
      final list = await _readWebList();
      final initialLen = list.length;
      list.removeWhere((item) => item.id == id);
      await _writeWebList(list);
      return initialLen - list.length;
    }

    final db = await database;
    return db.delete(
      tableIngredients,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> clearAllIngredients() async {
    if (kIsWeb) {
      final list = await _readWebList();
      final count = list.length;
      await _writeWebList([]);
      return count;
    }

    final db = await database;
    return db.delete(tableIngredients);
  }

  Future<int> getIngredientCount() async {
    if (kIsWeb) {
      return (await _readWebList()).length;
    }

    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM $tableIngredients');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
