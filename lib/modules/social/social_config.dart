import '../../core/config/api_config.dart';

/// Alamat API modul Social. Alamat server mengikuti konfigurasi bersama aplikasi
/// (lib/core/config/api_config.dart), jadi modul Social selalu memanggil server yang sama
/// dengan modul lain (lokal saat pengembangan, PWS di APK rilis).
class SocialConfig {
  /// Alamat server (dipakai juga oleh modul lain, jadi tetap disediakan di sini).
  static String get baseUrl => ApiConfig.baseUrl;

  /// Semua endpoint modul Social diawali /social/api/ (lihat social/urls.py di repo web).
  static String api(String path) => ApiConfig.endpoint('/social/api/$path');
}
