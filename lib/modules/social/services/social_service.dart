import 'dart:convert';

import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../models/social_models.dart';
import '../social_config.dart';

/// Error dari API Social yang pesannya aman ditampilkan ke user.
class SocialApiException implements Exception {
  final String message;
  final bool needsLogin; // true -> server membalas "belum login" (403 dari DRF)

  const SocialApiException(this.message, {this.needsLogin = false});

  @override
  String toString() => message;
}

/// Kemampuan HTTP yang dibutuhkan modul Social. Dipisah supaya bisa diganti versi palsu
/// saat widget test (tanpa internet).
abstract class SocialHttp {
  bool get loggedIn;
  Future<dynamic> get(String url);
  Future<dynamic> postJson(String url, String body);
}

/// SocialHttp yang memakai CookieRequest (pbp_django_auth) milik aplikasi.
class CookieRequestHttp implements SocialHttp {
  final CookieRequest request;

  const CookieRequestHttp(this.request);

  @override
  bool get loggedIn => request.loggedIn;

  @override
  Future<dynamic> get(String url) => request.get(url);

  @override
  Future<dynamic> postJson(String url, String body) => request.postJson(url, body);
}

/// Semua pemanggilan asinkron ke web service Django (Django REST Framework) modul Social.
///
/// Memakai CookieRequest (pbp_django_auth) yang sama dengan modul Autentikasi, jadi setelah
/// user login, cookie `sessionid` ikut terkirim otomatis dan server tahu siapa user-nya.
/// Halaman (screen) tidak memanggil URL langsung, cukup memanggil method di class ini.
class SocialService {
  final SocialHttp request;

  const SocialService(this.request);

  /// Dipakai halaman: `SocialService.fromRequest(context.read<CookieRequest>())`.
  factory SocialService.fromRequest(CookieRequest request) => SocialService(CookieRequestHttp(request));

  /// Sudah login? (diisi pbp_django_auth setelah login berhasil)
  bool get loggedIn => request.loggedIn;

  // ---------- Helper ----------

  /// GET lalu pastikan hasilnya Map JSON. CookieRequest.get sudah melakukan jsonDecode.
  /// loginRequired: endpoint ini wajib login, jadi balasan {"detail": ...} berarti belum login.
  Future<Map<String, dynamic>> _getMap(String path, {bool loginRequired = false}) async {
    final dynamic body = await _send(() => request.get(SocialConfig.api(path)));
    if (body is Map<String, dynamic>) {
      _throwIfDenied(body, loginRequired);
      return body;
    }
    throw const SocialApiException('Format data dari server tidak dikenali.');
  }

  /// GET yang hasilnya List JSON.
  Future<List<dynamic>> _getList(String path, {bool loginRequired = false}) async {
    final dynamic body = await _send(() => request.get(SocialConfig.api(path)));
    if (body is List) return body;
    if (body is Map<String, dynamic>) _throwIfDenied(body, loginRequired);
    throw const SocialApiException('Format data dari server tidak dikenali.');
  }

  /// POST JSON untuk aksi (kirim / terima / tolak / hapus / pilih kampus / bagikan foto).
  Future<Map<String, dynamic>> _postJson(
    String path, {
    Map<String, dynamic> data = const {},
    bool loginRequired = false,
  }) async {
    final dynamic body = await _send(
      () => request.postJson(SocialConfig.api(path), jsonEncode(data)),
    );
    if (body is! Map<String, dynamic>) {
      throw const SocialApiException('Format data dari server tidak dikenali.');
    }
    _throwIfDenied(body, loginRequired);
    return body;
  }

  /// POST aksi lalu ubah balasannya menjadi ActionResult {ok, message}.
  Future<ActionResult> _postAction(
    String path, {
    Map<String, dynamic> data = const {},
    bool loginRequired = false,
  }) async {
    final body = await _postJson(path, data: data, loginRequired: loginRequired);
    return ActionResult(body['ok'] == true, (body['message'] ?? 'Terjadi kesalahan.').toString());
  }

  /// Bungkus pemanggilan jaringan: server mati / balasan bukan JSON -> pesan yang jelas.
  Future<dynamic> _send(Future<dynamic> Function() call) async {
    try {
      return await call();
    } on SocialApiException {
      rethrow;
    } catch (_) {
      throw const SocialApiException(
        'Tidak bisa terhubung ke server Suap.in. Periksa koneksi internetmu lalu coba lagi.',
      );
    }
  }

  /// Error bawaan DRF berbentuk {"detail": "..."}: 403 belum login, atau 404 data tidak ada.
  /// Balasan buatan kita sendiri selalu punya key "ok", jadi tidak ikut ditangani di sini.
  void _throwIfDenied(Map<String, dynamic> body, bool loginRequired) {
    final detail = body['detail'];
    if (detail == null || body.containsKey('ok')) return;
    if (loginRequired) {
      throw const SocialApiException('Masuk dulu untuk membuka fitur ini.', needsLogin: true);
    }
    throw SocialApiException(detail.toString());
  }

  // ---------- Leaderboard & Campus War ----------

  /// tab: 'friends' | 'campus' | 'national'
  Future<LeaderboardData> fetchLeaderboard(String tab) async =>
      LeaderboardData.fromJson(await _getMap('leaderboard/?tab=$tab'));

  Future<CampusWarData> fetchCampusWar() async =>
      CampusWarData.fromJson(await _getMap('campus-war/'));

  Future<List<University>> fetchUniversities() async {
    final rows = await _getList('universities/');
    return rows.map((row) => University.fromJson(row as Map<String, dynamic>)).toList();
  }

  Future<ActionResult> chooseCampus(int universityId) =>
      _postAction('campus/', data: {'university': universityId}, loginRequired: true);

  // ---------- Teman ----------

  Future<FriendsData> fetchFriends({String query = ''}) async => FriendsData.fromJson(
        await _getMap('friends/?q=${Uri.encodeQueryComponent(query)}', loginRequired: true),
      );

  Future<ActionResult> sendRequest(String username) =>
      _postAction('friends/request/', data: {'username': username}, loginRequired: true);

  Future<ActionResult> respond(int friendshipId, {required bool accept}) =>
      _postAction('friends/$friendshipId/respond/', data: {'action': accept ? 'accept' : 'reject'});

  Future<ActionResult> removeFriendship(int friendshipId) =>
      _postAction('friends/$friendshipId/delete/');

  // ---------- Community (peta kantin) ----------

  /// range: 'today' | 'week' | 'all'; faculty: '' = semua fakultas.
  Future<CommunityMapData> fetchCanteens({String range = 'all', String faculty = ''}) async =>
      CommunityMapData.fromJson(
        await _getMap('community/canteens/?range=$range&faculty=${Uri.encodeQueryComponent(faculty)}'),
      );

  Future<CanteenPostsPage> fetchCanteenPosts(int canteenId, {String range = 'all', int page = 1}) async =>
      CanteenPostsPage.fromJson(await _getMap('community/canteens/$canteenId/posts/?range=$range&page=$page'));

  /// Koordinat hanya dipakai server untuk menghitung jarak, tidak disimpan.
  Future<NearestResult> fetchNearest(double lat, double lng, double? accuracy) async {
    final body = await _postJson('community/nearest/', data: {'lat': lat, 'lng': lng, 'accuracy': accuracy});
    if (body['ok'] == false) throw SocialApiException((body['message'] ?? 'Lokasi tidak valid.').toString());
    return NearestResult.fromJson(body);
  }

  Future<List<ShareableLog>> fetchShareableLogs() async {
    final rows = await _getList('community/my-logs/', loginRequired: true);
    return rows.map((row) => ShareableLog.fromJson(row as Map<String, dynamic>)).toList();
  }

  /// Bagikan foto makanan. canteen: id kantin (sebagai teks) atau 'other'.
  Future<ActionResult> sharePost({
    required List<int> photoBytes,
    required List<int> logIds,
    required String canteen,
    String customLocation = '',
    String foodName = '',
    int? price,
  }) =>
      _postAction('community/share/', loginRequired: true, data: {
        'photo': base64Encode(photoBytes),
        'log_ids': logIds,
        'canteen': canteen,
        'custom_location': customLocation,
        'food_name': foodName,
        'price': price,
      });

  Future<ActionResult> deletePost(int postId) =>
      _postAction('community/posts/$postId/delete/', loginRequired: true);
}
