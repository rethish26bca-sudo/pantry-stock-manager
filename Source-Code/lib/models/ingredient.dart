class Ingredient {
  final int? id;
  final String name;
  final String category;
  final double quantity;
  final String unit;
  final double minStockLevel;
  final DateTime? expiryDate;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  Ingredient({
    this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.minStockLevel,
    this.expiryDate,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// Automatic low-stock detection:
  /// If available quantity <= minimum stock level -> LOW STOCK.
  bool get isLowStock => quantity <= minStockLevel;

  bool get isOutOfStock => quantity <= 0;

  bool get isExpiringSoon {
    if (expiryDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(expiryDate!.year, expiryDate!.month, expiryDate!.day);
    final diff = expiry.difference(today).inDays;
    return diff >= 0 && diff <= 5;
  }

  bool get isExpired {
    if (expiryDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(expiryDate!.year, expiryDate!.month, expiryDate!.day);
    return expiry.isBefore(today);
  }

  String get stockStatusLabel {
    if (isOutOfStock) return 'OUT OF STOCK';
    if (isLowStock) return 'LOW STOCK';
    return 'IN STOCK';
  }

  double get stockRatio {
    if (minStockLevel <= 0) return quantity > 0 ? 1.0 : 0.0;
    final target = minStockLevel * 2;
    return (quantity / target).clamp(0.0, 1.0);
  }

  Ingredient copyWith({
    int? id,
    String? name,
    String? category,
    double? quantity,
    String? unit,
    double? minStockLevel,
    DateTime? expiryDate,
    bool clearExpiryDate = false,
    String? notes,
    bool clearNotes = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      expiryDate: clearExpiryDate ? null : (expiryDate ?? this.expiryDate),
      notes: clearNotes ? null : (notes ?? this.notes),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name.trim(),
      'category': category,
      'quantity': quantity,
      'unit': unit,
      'min_stock_level': minStockLevel,
      'expiry_date': expiryDate?.toIso8601String(),
      'notes': notes?.trim().isEmpty == true ? null : notes?.trim(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory Ingredient.fromMap(Map<String, dynamic> map) {
    return Ingredient(
      id: map['id'] as int?,
      name: (map['name'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Other Ingredients',
      quantity: (map['quantity'] as num?)?.toDouble() ?? 0.0,
      unit: (map['unit'] as String?) ?? 'Pieces',
      minStockLevel: (map['min_stock_level'] as num?)?.toDouble() ?? 0.0,
      expiryDate: map['expiry_date'] != null
          ? DateTime.tryParse(map['expiry_date'] as String)
          : null,
      notes: map['notes'] as String?,
      createdAt: map['created_at'] != null
          ? (DateTime.tryParse(map['created_at'] as String) ?? DateTime.now())
          : DateTime.now(),
      updatedAt: map['updated_at'] != null
          ? (DateTime.tryParse(map['updated_at'] as String) ?? DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => toMap();

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient.fromMap(json);

  @override
  String toString() =>
      'Ingredient(id: $id, name: $name, qty: $quantity $unit, min: $minStockLevel)';
}
