import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';
import 'package:suapin_mobile/core/config/api_config.dart';
import 'package:suapin_mobile/modules/gamification/models/badge_info.dart';
import 'package:suapin_mobile/modules/gamification/models/game_profile.dart';

class DashboardController extends ChangeNotifier {
  static const Duration _timeout = Duration(seconds: 15);

  final CookieRequest request;
  DashboardController(this.request);

  GameProfile? profile;
  List<BadgeInfo> badges = [];
  List<BadgeInfo> lockedBadges = [];
  int totalBadges = 0;
  bool loading = true;
  bool badgesFailed = false;

  String? error;
  bool needsLogin = false;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (_disposed) return;
    super.notifyListeners();
  }

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      loading = true;
      error = null;
      needsLogin = false;
      notifyListeners();
    }

    await request.init();
    if (_disposed) return;

    if (!request.loggedIn) {
      profile = null;
      badges = [];
      _fail(
        'Masuk ke akunmu untuk melihat level, streak, dan lencana.',
        needsLogin: true,
      );
      return;
    }

    try {
      final dynamic res = await request
          .get(ApiConfig.endpoint('/api/user/game_profile/'))
          .timeout(_timeout);
      if (_disposed) return;

      if (res is! Map<String, dynamic>) {
        throw const FormatException('unexpected shape');
      }
      if (res.containsKey('detail')) {
        // DRF contains {"detail": ...}
        profile = null;
        badges = [];
        _fail(
          'Sesi login habis. Masuk lagi untuk melanjutkan.',
          needsLogin: true,
        );
        return;
      }

      profile = GameProfile.fromJson(res);
      await _loadBadges();
      if (_disposed) return;

      error = null;
      needsLogin = false;
      loading = false;
      notifyListeners();
    } on TimeoutException {
      _fail('Server terlalu lama merespons. Coba lagi.');
    } on FormatException {
      _fail(
        'Respons server tidak valid. Server mungkin belum siap, coba lagi.',
      );
    } on TypeError {
      _fail('Format data dari server tidak dikenali.');
    } catch (_) {
      _fail('Tidak dapat menghubungi server. Periksa koneksi, lalu coba lagi.');
    }
  }

  Future<void> _loadBadges() async {
    try {
      final dynamic res = await request
          .get(ApiConfig.endpoint('/api/user/badges/'))
          .timeout(_timeout);

      if (res is List) {
        badges = [
          for (final x in res)
            if (x is Map<String, dynamic>)
              BadgeInfo.fromApi(x, unlocked: true),
        ];
        final unlockedCodes = badges.map((b) => b.code).toSet();
        try {
          final dynamic allRes = await request
              .get(ApiConfig.endpoint('/api/badges/'))
              .timeout(_timeout);
          if (allRes is List) {
            lockedBadges = [
              for (final x in allRes)
                if (x is Map<String, dynamic> &&
                    !unlockedCodes.contains(x['code']?.toString() ?? ''))
                  BadgeInfo.fromApi(x, unlocked: false),
            ];
          } else {
            lockedBadges = [];
          }
        } catch (_) {
          lockedBadges = [];
        }
        totalBadges = badges.length + lockedBadges.length;
        badgesFailed = false;
        return;
      }

      if (res is! Map<String, dynamic> || res.containsKey('detail')) {
        throw const FormatException('unexpected shape');
      }

      badges = [
        for (final x in (res['unlocked'] as List))
          BadgeInfo.fromApi(x as Map<String, dynamic>, unlocked: true),
      ];

      lockedBadges = [
        for (final x in (res['locked'] as List))
          BadgeInfo.fromApi(x as Map<String, dynamic>, unlocked: false),
      ];

      totalBadges = badges.length + lockedBadges.length;

      badgesFailed = false;
    } catch (_) {
      badges = [];
      badgesFailed = true;
    }
  }

  Future<void> deleteBadge(String code) async {
    try {
      // CookieRequest tidak punya delete(); backend menyediakan hapus lewat POST.
      final dynamic res = await request
          .post(ApiConfig.endpoint('/api/badges/$code/delete/'), {})
          .timeout(_timeout);

      if (res is! Map<String, dynamic> || res['success'] != true) {
        _fail('Gagal menghapus lencana');
      }
    } on TimeoutException {
      _fail('Server terlalu lama merespons. Coba lagi.');
    } on FormatException {
      _fail(
        'Respons server tidak valid. Server mungkin belum siap, coba lagi.',
      );
    } on TypeError {
      _fail('Format data dari server tidak dikenali.');
    } catch (_) {
      _fail('Tidak dapat menghubungi server. Periksa koneksi, lalu coba lagi.');
    }
  }

  Future<void> postJson({
    Map<String, dynamic> data = const {},
    bool loginRequired = false,
  }) async {
    try {
      final dynamic body = await request.postJson(
        ApiConfig.endpoint('/api/badges/'),
        jsonEncode(data),
      );

      if (body is! Map<String, dynamic>) {
        _fail('Format data dari server tidak dikenali.');
      }
      _throwIfDenied(body, loginRequired);
      return;
    } on TimeoutException {
      _fail('Server terlalu lama merespons. Coba lagi.');
    } on FormatException {
      _fail(
        'Respons server tidak valid. Server mungkin belum siap, coba lagi.',
      );
    } on TypeError {
      _fail('Format data dari server tidak dikenali.');
    } catch (_) {
      _fail('Tidak dapat menghubungi server. Periksa koneksi, lalu coba lagi.');
    }
  }

  void _throwIfDenied(Map<String, dynamic> body, bool loginRequired) {
    final detail = body['detail'];
    if (detail == null || body.containsKey('ok')) return;
    if (loginRequired) {}
  }

  void _fail(String message, {bool needsLogin = false}) {
    error = message;
    this.needsLogin = needsLogin;
    loading = false;
    notifyListeners();
  }
}
