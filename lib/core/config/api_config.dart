import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;

/// Konfigurasi URL terpusat untuk komunikasi dengan backend Django.
class ApiConfig {
  static const String _override = String.fromEnvironment('SUAPIN_API');

  /// URL dasar backend Django.
  /// - Web / macOS: http://localhost:8000
  /// - Android Emulator: http://10.0.2.2:8000
  /// - Render: https://suapin-render-sp5t.onrender.com
  static String get baseUrl {
    if (_override.isNotEmpty) return _override.replaceAll(RegExp(r'/+$'), '');
    // APK rilis dipasang di perangkat sungguhan dan memakai backend Render.
    if (kReleaseMode) return renderBaseUrl;
    return kIsWeb ? 'http://localhost:8000' : 'http://10.0.2.2:8000';
  }

  /// Backend Render untuk APK rilis.
  static const String renderBaseUrl = 'https://suapin-render-sp5t.onrender.com';

  /// Backend PWS lama, dapat dipilih lewat SUAPIN_API bila diperlukan.
  static const String pwsBaseUrl = 'https://syahid-arkan-suapin.pws.cs.ui.ac.id';

  /// Helper untuk membangun URL endpoint yang rapi.
  static String endpoint(String path) {
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return '$baseUrl$cleanPath';
  }
}
