import 'package:pbp_django_auth/pbp_django_auth.dart';
import '../../../core/config/api_config.dart';
import '../models/food_models.dart';

class ScannerService {
  final CookieRequest request;

  ScannerService(this.request);

  Future<CarbonBudgetModel> getCarbonBudget() async {
    final url = ApiConfig.endpoint('/scanner/api/budget/');
    try {
      final res = await request.get(url);
      if (res is Map<String, dynamic>) {
        return CarbonBudgetModel.fromJson(res);
      }
    } catch (_) {}
    return CarbonBudgetModel.fallback();
  }

  Future<List<FoodItem>> getFoodItems() async {
    final url = ApiConfig.endpoint('/scanner/api/items/');
    try {
      final res = await request.get(url);
      if (res is List) {
        return res
            .map((e) => FoodItem.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [
      FoodItem(
        id: 1,
        name: 'Nasi Goreng Telur',
        category: 'Nasi',
        co2PerServingGrams: 680,
        isIndonesian: true,
      ),
      FoodItem(
        id: 2,
        name: 'Gado-Gado Spesial',
        category: 'Sayuran',
        co2PerServingGrams: 340,
        isIndonesian: true,
      ),
      FoodItem(
        id: 3,
        name: 'Sate Ayam (5 tusuk)',
        category: 'Daging',
        co2PerServingGrams: 720,
        isIndonesian: true,
      ),
      FoodItem(
        id: 4,
        name: 'Tempe Goreng (2 potong)',
        category: 'Nabati',
        co2PerServingGrams: 180,
        isIndonesian: true,
      ),
      FoodItem(
        id: 5,
        name: 'Rendang Daging Sapi',
        category: 'Daging',
        co2PerServingGrams: 1450,
        isIndonesian: true,
      ),
    ];
  }

  Future<List<FoodLogEntry>> getFoodLogs() async {
    final url = ApiConfig.endpoint('/scanner/api/logs/');
    try {
      final res = await request.get(url);
      if (res is List) {
        return res
            .map((e) => FoodLogEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  Future<Map<String, dynamic>> saveFoodLog({
    required String name,
    required double co2Grams,
    String notes = '',
  }) async {
    final url = ApiConfig.endpoint('/scanner/api/save/');
    try {
      final res = await request.post(url, {
        'name': name,
        'co2_grams': co2Grams.toString(),
        'notes': notes,
      });
      return res is Map<String, dynamic>
          ? res
          : {'status': true, 'message': 'Log berhasil disimpan.'};
    } catch (e) {
      // Fallback endpoint jika /scanner/save/
      try {
        final fallbackUrl = ApiConfig.endpoint('/scanner/save/');
        final res = await request.post(fallbackUrl, {
          'name': name,
          'co2_grams': co2Grams.toString(),
          'notes': notes,
        });
        return res is Map<String, dynamic>
            ? res
            : {'status': true, 'message': 'Log berhasil disimpan.'};
      } catch (err) {
        return {'status': false, 'message': 'Gagal mencatat makanan: $err'};
      }
    }
  }

  Future<bool> deleteFoodLog(int logId) async {
    final url = ApiConfig.endpoint('/scanner/api/logs/$logId/delete/');
    try {
      final res = await request.post(url, {});
      return res['status'] == true;
    } catch (_) {
      try {
        final fallbackUrl = ApiConfig.endpoint('/scanner/log/delete/$logId/');
        final res = await request.post(fallbackUrl, {});
        return res['status'] == true;
      } catch (_) {
        return false;
      }
    }
  }
}
