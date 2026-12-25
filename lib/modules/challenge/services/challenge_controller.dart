import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../social/social_config.dart';
import '../models/challenge_models.dart';
import 'challenge_action_url.dart';

/// Hasil sebuah aksi (klaim, simpan, dst).
class ChResult {
  final bool ok;
  final String message;
  final Map<String, dynamic> data;
  const ChResult(this.ok, this.message, [this.data = const {}]);
}

/// Pengelola data & aksi modul challenge. Satu instance dipakai Misi, Laporan,
/// Notifikasi, dan Profil, jadi perubahan di satu halaman langsung terlihat di yang lain
/// (mirip objek `state` di state.js pada web).
class ChallengeController extends ChangeNotifier {
  final CookieRequest request;
  ChallengeController(this.request);

  ChallengeData? data;
  bool loading = true;
  String? error;

  // state tampilan (sama dengan state.filter / state.rankTab di web)
  String filter = 'all';
  String rankTab = 'kampus';
  int cheerTick = 0;

  String _url(String path) => '${SocialConfig.baseUrl}/challenge/$path';

  // ---------- muat data ----------

  Future<void> load({bool silent = false}) async {
    if (!silent) {
      loading = true;
      error = null;
      notifyListeners();
    }
    try {
      // CookieRequest.get() decodes the body before checking the HTTP response.
      // A proxy/server HTML error therefore becomes an unhelpful FormatException.
      // Keep the same session headers but inspect status and content type first.
      final response = await http.get(
        Uri.parse(_url('m/data/')),
        headers: request.headers,
      ).timeout(const Duration(seconds: 20));
      final contentType = response.headers['content-type'] ?? '';
      if (!contentType.toLowerCase().contains('application/json')) {
        final kind = response.statusCode == 401 || response.statusCode == 403
            ? 'Sesi login tidak diterima server (HTTP ${response.statusCode}).'
            : 'Server mengirim respons yang tidak valid (HTTP ${response.statusCode}, $contentType).';
        throw Exception(kind);
      }
      final dynamic res = jsonDecode(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(res is Map ? _s(res['message'], 'Gagal memuat data.') : 'Gagal memuat data.');
      }
      if (res is! Map || res['ok'] != true) {
        throw Exception(res is Map ? _s(res['message'], 'Gagal memuat data.') : 'Gagal memuat data.');
      }
      final d = ChallengeData.fromJson(Map<String, dynamic>.from(res));
      // seperti web: kalau belum pilih kampus, tab awal = nasional
      if (data == null) {
        rankTab = d.rank['kampus']!.empty == 'no_campus' ? 'nasional' : 'kampus';
      }
      data = d;
      error = null;
    } catch (e) {
      error = (e is FormatException)
          ? 'Data dari server tidak bisa dibaca. Coba lagi sebentar.'
          : (e is Exception && e.toString().contains('TimeoutException'))
              ? 'Server terlalu lama memuat data Misi. Coba lagi sebentar.'
          : e.toString().replaceFirst('Exception: ', '');
      if (silent && data != null) error = null; // pakai data lama saja
    }
    loading = false;
    notifyListeners();
  }

  String _s(dynamic v, String d) => v == null ? d : '$v';

  Future<ChResult> _post(String path, Map<String, dynamic> body) async {
    try {
      final dynamic res = await request.postJson(_url(path), jsonEncode(body));
      if (res is Map) {
        final ok = res['ok'] == true;
        return ChResult(ok, _s(res['message'], ok ? '' : 'Belum berhasil, coba lagi.'),
            Map<String, dynamic>.from(res));
      }
      return const ChResult(false, 'Respons server tidak dikenali.');
    } on FormatException {
      return const ChResult(false, 'Sesi login habis. Masuk lagi ya.');
    } catch (_) {
      return const ChResult(false, 'Tidak bisa terhubung ke server.');
    }
  }

  // ---------- misi ----------

  Future<ChResult> claimQuest(ChQuest q) async {
    final r = await _post('m/claim-quest/', {'quest_id': q.id});
    final d = data;
    if (r.ok && d != null) {
      q.claimed = true;
      final j = r.data;
      d.game.xp = (j['xpCurrent'] as num?)?.toInt() ?? d.game.xp;
      d.game.cap = (j['cap'] as num?)?.toInt() ?? d.game.cap;
      d.game.level = (j['level'] as num?)?.toInt() ?? d.game.level;
      d.game.tier = j['tier'] != null ? '${j['tier']}' : d.game.tier;
      if (j['notif'] is Map) {
        final n = ChNotif.fromJson(Map<String, dynamic>.from(j['notif'] as Map));
        final i = d.notifs.indexWhere((x) => x.id == n.id);
        if (i >= 0) d.notifs[i] = n;
      }
      cheerTick++;
    } else if (!r.ok && r.message.contains('sudah diklaim')) {
      q.claimed = true;
    }
    notifyListeners();
    return r;
  }

  Future<ChResult> openChest() async {
    final r = await _post('m/claim-freeze/', {});
    final d = data;
    if (r.ok && d != null) {
      d.chestClaimed = true;
      d.game.freezes = (r.data['freezes'] as num?)?.toInt() ?? d.game.freezes;
      cheerTick++;
    } else if (!r.ok && r.message.contains('minggu ini sudah habis') && d != null) {
      d.chestCanClaim = false;
      d.chestMessage = 'Kamu bisa klaim peti hadiah lagi minggu depan.';
    }
    notifyListeners();
    return r;
  }

  // ---------- notifikasi ----------

  List<ChNotif> get filteredNotifs {
    final d = data;
    if (d == null) return const [];
    return d.notifs.where((n) => filter == 'all' || n.type == filter).toList();
  }

  void setFilter(String f) {
    filter = f;
    notifyListeners();
  }

  void markRead(ChNotif n) {
    if (n.read) return;
    n.read = true;
    notifyListeners();
    _post('m/notifications/read/', {'ids': [n.id]});
  }

  void readAll() {
    final d = data;
    if (d == null) return;
    for (final n in d.notifs) {
      n.read = true;
    }
    notifyListeners();
    _post('m/notifications/read/', {'all': true});
  }

  void dismiss(ChNotif n) {
    data?.notifs.removeWhere((x) => x.id == n.id);
    notifyListeners();
    _post('m/notifications/dismiss/', {'id': n.id});
  }

  /// Terima / tolak tantangan teman langsung dari notifikasi.
  Future<ChResult> respondToChallenge(ChNotif n, ChNotifAction a) async {
    if (n.busy) return const ChResult(false, '');
    n.busy = true;
    notifyListeners();
    ChResult r;
    try {
      // Payload aksi dibagi dengan website. Petakan ke endpoint mobile agar
      // aksi "terima" tidak terkena CSRF view web.
      final path = mobileChallengeActionPath(a.url, a.id);
      final dynamic res = await request.postJson('${SocialConfig.baseUrl}$path', '{}');
      if (res is Map && res['ok'] != false) {
        r = ChResult(true, _s(res['message'], ''));
        n.t = a.id == 'accept' ? 'Tantangan diterima' : 'Tantangan ditolak';
        n.p = r.message;
        n.actions = [];
        n.read = true;
      } else {
        r = ChResult(false, res is Map ? _s(res['message'], 'Belum berhasil, coba lagi.') : 'Belum berhasil.');
      }
    } catch (_) {
      r = const ChResult(false, 'Belum berhasil, coba lagi.');
    }
    n.busy = false;
    notifyListeners();
    return r;
  }

  // ---------- peringkat ----------

  void setRankTab(String t) {
    rankTab = t;
    notifyListeners();
  }

  // ---------- profil ----------

  Future<ChResult> saveProfile({required int avatar, required String name, required String bio}) async {
    final r = await _post('m/profile/save/', {'avatar': avatar, 'name': name, 'bio': bio});
    final d = data;
    if (r.ok && d != null) {
      d.user.avatar = avatar;
      d.user.name = '${r.data['name'] ?? name}';
      d.user.bio = '${r.data['bio'] ?? bio}';
      cheerTick++;
    }
    notifyListeners();
    return r;
  }

  /// Angka "hemat hari ini" terbaru (berubah tiap scan), dipanggil saat Profil dibuka.
  Future<void> refreshStats() async {
    final d = data;
    if (d == null) return;
    try {
      final dynamic res = await request.get(_url('api/stats/'));
      if (res is Map && res['ok'] == true && res['avoidedKg'] is num) {
        final v = (res['avoidedKg'] as num).toDouble();
        if (v != d.stats.avoidedKg) {
          d.stats.avoidedKg = v;
          notifyListeners();
        }
      }
    } catch (_) {/* pakai angka yang sudah ada */}
  }
}
