import 'package:flutter_test/flutter_test.dart';
import 'package:suapin_mobile/modules/authentication/models/user_profile.dart';

void main() {
  group('UserProfile Model Tests', () {
    test('UserProfile parses from complete JSON correctly', () {
      final json = {
        'status': true,
        'username': 'syahidarkan',
        'email': 'syahid.arkan@ui.ac.id',
        'campus': 'Universitas Indonesia',
        'scan_count': 14,
        'total_co2_grams': 8400,
        'active_days': 5,
        'level': 3,
        'streak': 4,
        'total_xp': 240,
      };

      final profile = UserProfile.fromJson(json);

      expect(profile.username, 'syahidarkan');
      expect(profile.email, 'syahid.arkan@ui.ac.id');
      expect(profile.campus, 'Universitas Indonesia');
      expect(profile.scanCount, 14);
      expect(profile.totalCo2Grams, 8400);
      expect(profile.activeDays, 5);
      expect(profile.level, 3);
      expect(profile.streak, 4);
      expect(profile.totalXp, 240);
    });

    test('UserProfile handles missing/null values with robust defaults', () {
      final json = <String, dynamic>{};
      final profile = UserProfile.fromJson(json);

      expect(profile.username, 'Pengguna');
      expect(profile.email, '');
      expect(profile.campus, isNull);
      expect(profile.scanCount, 0);
      expect(profile.totalCo2Grams, 0);
      expect(profile.level, 1);
      expect(profile.streak, 0);
      expect(profile.totalXp, 0);
    });
  });
}
