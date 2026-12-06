class FoodItem {
  final int id;
  final String name;
  final String? nameEn;
  final String category;
  final double co2PerServingGrams;
  final String? servingSizeDescription;
  final bool isIndonesian;

  FoodItem({
    required this.id,
    required this.name,
    this.nameEn,
    required this.category,
    required this.co2PerServingGrams,
    this.servingSizeDescription,
    required this.isIndonesian,
  });

  factory FoodItem.fromJson(Map<String, dynamic> json) {
    return FoodItem(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? 'Makanan',
      nameEn: json['name_en'] as String?,
      category: json['category'] as String? ?? 'Umum',
      co2PerServingGrams: (json['co2_per_serving_grams'] as num?)?.toDouble() ?? 500.0,
      servingSizeDescription: json['serving_size_description'] as String?,
      isIndonesian: json['is_indonesian'] as bool? ?? true,
    );
  }
}

class FoodLogEntry {
  final int id;
  final String username;
  final String foodName;
  final String? customName;
  final double co2Grams;
  final DateTime scannedAt;
  final String notes;

  FoodLogEntry({
    required this.id,
    required this.username,
    required this.foodName,
    this.customName,
    required this.co2Grams,
    required this.scannedAt,
    required this.notes,
  });

  factory FoodLogEntry.fromJson(Map<String, dynamic> json) {
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(json['scanned_at'] as String);
    } catch (_) {
      parsedDate = DateTime.now();
    }

    return FoodLogEntry(
      id: (json['id'] as num?)?.toInt() ?? 0,
      username: json['username'] as String? ?? '',
      foodName: json['food_name'] as String? ?? (json['custom_name'] as String? ?? 'Makanan'),
      customName: json['custom_name'] as String?,
      co2Grams: (json['co2_grams'] as num?)?.toDouble() ?? 0.0,
      scannedAt: parsedDate,
      notes: json['notes'] as String? ?? '',
    );
  }

  String get analogy {
    final km = co2Grams / 200.0;
    return '${km.toStringAsFixed(1)} km motor';
  }
}

class CarbonBudgetModel {
  final String date;
  final double budgetGrams;
  final double usedGrams;
  final double remainingGrams;
  final double percentageUsed;

  CarbonBudgetModel({
    required this.date,
    required this.budgetGrams,
    required this.usedGrams,
    required this.remainingGrams,
    required this.percentageUsed,
  });

  factory CarbonBudgetModel.fromJson(Map<String, dynamic> json) {
    final bg = (json['budget_grams'] as num?)?.toDouble() ?? 2000.0;
    final ug = (json['used_grams'] as num?)?.toDouble() ?? 0.0;
    final rg = (json['remaining_grams'] as num?)?.toDouble() ?? (bg - ug).clamp(0.0, bg);
    final pct = (json['percentage_used'] as num?)?.toDouble() ?? (bg > 0 ? (ug / bg) : 0.0);

    return CarbonBudgetModel(
      date: json['date'] as String? ?? '',
      budgetGrams: bg,
      usedGrams: ug,
      remainingGrams: rg,
      percentageUsed: pct,
    );
  }

  factory CarbonBudgetModel.fallback() {
    return CarbonBudgetModel(
      date: DateTime.now().toIso8601String().split('T').first,
      budgetGrams: 2000.0,
      usedGrams: 580.0,
      remainingGrams: 1420.0,
      percentageUsed: 0.29,
    );
  }
}
