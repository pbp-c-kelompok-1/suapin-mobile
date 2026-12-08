import 'package:flutter_test/flutter_test.dart';
import 'package:suapin_mobile/modules/scanner/models/food_models.dart';

void main() {
  group('Scanner Models Tests', () {
    test('FoodItem parses correctly from JSON', () {
      final json = {
        'id': 10,
        'name': 'Gado-Gado Spesial',
        'name_en': 'Special Gado-Gado',
        'category': 'Sayuran',
        'co2_per_serving_grams': 340.5,
        'serving_size_description': '1 porsi (250g)',
        'is_indonesian': true,
      };

      final item = FoodItem.fromJson(json);

      expect(item.id, 10);
      expect(item.name, 'Gado-Gado Spesial');
      expect(item.category, 'Sayuran');
      expect(item.co2PerServingGrams, 340.5);
      expect(item.isIndonesian, true);
    });

    test('FoodLogEntry computes analogy correctly', () {
      final json = {
        'id': 101,
        'username': 'syahidarkan',
        'food_name': 'Nasi Goreng Telur',
        'custom_name': null,
        'co2_grams': 600.0,
        'scanned_at': '2026-11-30T12:00:00Z',
        'notes': 'Makan siang',
      };

      final log = FoodLogEntry.fromJson(json);

      expect(log.foodName, 'Nasi Goreng Telur');
      expect(log.co2Grams, 600.0);
      expect(log.analogy, '3.0 km motor');
    });

    test('CarbonBudgetModel computes remaining and percentage', () {
      final json = {
        'date': '2026-11-30',
        'budget_grams': 2000.0,
        'used_grams': 500.0,
        'remaining_grams': 1500.0,
        'percentage_used': 0.25,
      };

      final budget = CarbonBudgetModel.fromJson(json);

      expect(budget.budgetGrams, 2000.0);
      expect(budget.usedGrams, 500.0);
      expect(budget.remainingGrams, 1500.0);
      expect(budget.percentageUsed, 0.25);
    });

    test('ScanAnalysisResult parses AI scan response correctly', () {
      final json = {
        'status': true,
        'detected_items': [
          {
            'name': 'Nasi Putih',
            'co2_grams': 240,
            'confidence': 'high',
            'serving_description': '1 porsi sedang',
          },
          {
            'name': 'Tempe Goreng',
            'co2_grams': 285,
            'confidence': 'high',
            'serving_description': '2 potong',
          },
        ],
        'total_co2_grams': 525,
        'analogy': 'setara berkendara motor 2.6 km',
        'status_color': 'green',
        'status_label': 'Rendah Karbon',
        'xp_earned': 12,
        'alternative_suggestion': 'Pertahankan pilihan nabati seperti tempe.',
      };

      final result = ScanAnalysisResult.fromJson(json);

      expect(result.detectedItems.length, 2);
      expect(result.totalCo2Grams, 525);
      expect(result.xpEarned, 12);
      expect(result.statusLabel, 'Rendah Karbon');
    });
  });
}
