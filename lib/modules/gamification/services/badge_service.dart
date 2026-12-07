import 'dart:async';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:suapin_mobile/core/config/api_config.dart';
import 'package:suapin_mobile/modules/gamification/models/badge_info.dart';

/// Error dari API lencana yang pesannya aman ditampilkan ke user.
class BadgeApiException implements Exception {
  final String message;
  final bool needsLogin;

  const BadgeApiException(this.message, {this.needsLogin = false});

  @override
  String toString() => message;
}

class BadgeCatalog {
  final List<BadgeInfo> unlocked;
  final List<BadgeInfo> locked;

  const BadgeCatalog({required this.unlocked, required this.locked});
}

/// Semua pemanggilan ke endpoint lencana Django ada di sini.
///
/// - GET dipakai lewat CookieRequest (sama seperti halaman lain).
/// - POST dan DELETE memakai package:http langsung, karena CookieRequest tidak punya
///   method delete dan tidak memberi akses ke status code. Cookie login (sessionid)
///   tetap dikirim lewat `request.headers`.
class BadgeService {
  static const Duration _timeout = Duration(seconds: 15);

  final CookieRequest request;

  const BadgeService(this.request);

  Future<BadgeCatalog> fetchBadges() async {
    dynamic body;
    try {
      body = await request
          .get(ApiConfig.endpoint('/gamification/api/user/badges/'))
          .timeout(_timeout);
    } catch (_) {
      throw const BadgeApiException(
        'Tidak dapat menghubungi server. Periksa koneksi, lalu coba lagi.',
      );
    }

    if (body is! Map<String, dynamic>) {
      throw const BadgeApiException('Format data lencana tidak dikenali.');
    }
    if (body.containsKey('detail')) {
      throw const BadgeApiException(
        'Masuk ke akunmu untuk melihat lencana.',
        needsLogin: true,
      );
    }

    try {
      return BadgeCatalog(
        unlocked: [
          for (final item in body['unlocked'] as List)
            BadgeInfo.fromApi(item as Map<String, dynamic>, unlocked: true),
        ],
        locked: [
          for (final item in body['locked'] as List)
            BadgeInfo.fromApi(item as Map<String, dynamic>, unlocked: false),
        ],
      );
    } catch (_) {
      throw const BadgeApiException('Format data lencana tidak dikenali.');
    }
  }
}
