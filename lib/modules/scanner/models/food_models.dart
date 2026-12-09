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

class DetectedFoodItem {
  final String name;
  final String nameEn;
  final double co2Grams;
  final String confidence;
  final String servingDescription;
  final String category;
  final String analogy;

  DetectedFoodItem({
    required this.name,
    this.nameEn = '',
    required this.co2Grams,
    this.confidence = 'medium',
    this.servingDescription = '',
    this.category = '',
    this.analogy = '',
  });

  factory DetectedFoodItem.fromJson(Map<String, dynamic> json) {
    final co2 = (json['co2_grams'] as num?)?.toDouble() ?? 0.0;
    return DetectedFoodItem(
      name: json['name'] as String? ?? 'Makanan',
      nameEn: json['name_en'] as String? ?? '',
      co2Grams: co2,
      confidence: json['confidence'] as String? ?? 'medium',
      servingDescription: json['serving_description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      analogy: json['analogy'] as String? ?? '${(co2 / 200.0).toStringAsFixed(1)} km motor',
    );
  }

  Map<String, dynamic> toSaveJson() => {
        'name': name,
        'co2_grams': co2Grams,
      };
}

class ScanAnalysisResult {
  final List<DetectedFoodItem> detectedItems;
  final double totalCo2Grams;
  final String analogy;
  final String statusColor;
  final String statusLabel;
  final int xpEarned;
  final String mealType;
  final String notes;
  final String alternativeSuggestion;
  final String rawResponse;

  ScanAnalysisResult({
    required this.detectedItems,
    required this.totalCo2Grams,
    required this.analogy,
    required this.statusColor,
    required this.statusLabel,
    required this.xpEarned,
    required this.mealType,
    required this.notes,
    required this.alternativeSuggestion,
    required this.rawResponse,
  });

  factory ScanAnalysisResult.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['detected_items'] as List?) ?? const [];
    final items = rawItems
        .whereType<Map<String, dynamic>>()
        .map(DetectedFoodItem.fromJson)
        .toList();
    final total = (json['total_co2_grams'] as num?)?.toDouble() ??
        items.fold<double>(0.0, (acc, e) => acc + e.co2Grams);
    return ScanAnalysisResult(
      detectedItems: items,
      totalCo2Grams: total,
      analogy: json['analogy'] as String? ??
          'setara berkendara motor ${(total / 200.0).toStringAsFixed(1)} km',
      statusColor: json['status_color'] as String? ?? 'green',
      statusLabel: json['status_label'] as String? ?? 'Rendah Karbon',
      xpEarned: (json['xp_earned'] as num?)?.toInt() ?? (10 + items.length),
      mealType: json['meal_type'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      alternativeSuggestion: json['alternative_suggestion'] as String? ?? '',
      rawResponse: json['raw_response'] as String? ?? '',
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
      parsedDate = DateTime.parse(json['scanned_at'] as String)
          .toUtc()
          .add(const Duration(hours: 7));
    } catch (_) {
      parsedDate = DateTime.now().toUtc().add(const Duration(hours: 7));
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
      usedGrams: 0.0,
      remainingGrams: 2000.0,
      percentageUsed: 0.0,
    );
  }
}
