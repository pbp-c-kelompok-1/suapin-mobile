import 'dart:async';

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

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      loading = true;
      error = null;
      needsLogin = false;
      notifyListeners();
    }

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
          .get(ApiConfig.endpoint('/gamification/api/user/game_profile/'))
          .timeout(_timeout);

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
          .get(ApiConfig.endpoint('/gamification/api/user/badges/'))
          .timeout(_timeout);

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

  void _fail(String message, {bool needsLogin = false}) {
    error = message;
    this.needsLogin = needsLogin;
    loading = false;
    notifyListeners();
  }
}
