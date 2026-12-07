import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;

/// Konfigurasi URL terpusat untuk komunikasi dengan backend Django (PWS / lokal).
class ApiConfig {
  static const String _override = String.fromEnvironment('SUAPIN_API');

  /// URL dasar backend Django.
  /// - Web / macOS: http://localhost:8000
  /// - Android Emulator: http://10.0.2.2:8000
  /// - Live PWS: https://syahid-arkan-suapin.pws.cs.ui.ac.id
  static String get baseUrl {
    if (_override.isNotEmpty) return _override.replaceAll(RegExp(r'/+$'), '');
    // APK rilis (flutter build apk) dipasang di HP sungguhan, jadi harus ke server PWS,
    // bukan ke laptop pengembang.
    if (kReleaseMode) return pwsBaseUrl;
    return kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';
  }

  /// PWS live URL jika ingin memanggil langsung ke server deploy.
  static const String pwsBaseUrl = 'https://syahid-arkan-suapin.pws.cs.ui.ac.id';

  /// Helper untuk membangun URL endpoint yang rapi.
  static String endpoint(String path) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$baseUrl$cleanPath';
  }
}
