import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../models/story_models.dart';
import '../story_config.dart';
import '../models/story_reward_models.dart';
import '../models/story_challenge_models.dart';

class StoryApiException implements Exception {
  final String message;
  final bool needsLogin;

  const StoryApiException(this.message, {this.needsLogin = false});

  @override
  String toString() => message;
}

class StoryService {
  final CookieRequest request;

  const StoryService(this.request);

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    throw const FormatException('Expected a JSON object');
  }

  Future<dynamic> _get(String url) async {
    try {
      final dynamic body = await request
          .get(url)
          .timeout(const Duration(seconds: 15));

      if (body is Map && body['detail'] != null) {
        final message = body['detail'].toString();
        final lower = message.toLowerCase();

        final needsLogin =
            lower.contains('authentication') ||
            lower.contains('autentikasi') ||
            lower.contains('kredensial') ||
            lower.contains('not authenticated');

        throw StoryApiException(
          needsLogin
              ? 'Sesi login belum tersedia atau sudah berakhir.'
              : message,
          needsLogin: needsLogin,
        );
      }

      return body;
    } on StoryApiException {
      rethrow;
    } on TimeoutException {
      throw const StoryApiException(
        'Server terlalu lama merespons. Silakan coba lagi.',
      );
    } on FormatException {
      throw const StoryApiException('Respons server bukan JSON yang valid.');
    } catch (error) {
      debugPrint('[Story API] Request gagal: $url');
      debugPrint('[Story API] ${error.runtimeType}');

      throw const StoryApiException(
        'Tidak dapat menghubungi server. '
        'Periksa koneksi, lalu coba lagi.',
      );
    }
  }

  Map<String, dynamic> _normalizeComic(dynamic raw) {
    final comic = _asMap(raw);
    final pages = comic['pages'];

    return {
      ...comic,
      'page_count':
          comic['page_count'] ??
          (pages is List ? pages.length : comic['total_pages']),
    };
  }

  Map<String, dynamic> _normalizeDuel(dynamic raw) {
    final duel = _asMap(raw);

    return {
      ...duel,
      'challenger': duel['challenger'] ?? duel['challenger_name'],
      'opponent': duel['opponent'] ?? duel['opponent_name'],
      'winner': duel['winner'] ?? duel['winner_name'],
      'result_snapshot': duel['result_snapshot'] ?? <String, dynamic>{},
      'error':
          duel['error'] ??
          (duel['scores'] == null && duel['status'] != 'pending'
              ? 'Rincian skor belum tersedia dari server.'
              : ''),
    };
  }

  void _requireLogin() {
    if (!request.loggedIn) {
      throw const StoryApiException(
        'Masuk ke akun Anda untuk membuka Story.',
        needsLogin: true,
      );
    }
  }

  Future<int> _fetchUserLevel() async {
    final gp = _asMap(
      await _get('${StoryConfig.baseUrl}/api/user/game_profile/'),
    );
    final gpLevel = gp['level'];
    if (gpLevel is Map && gpLevel['current'] is num) {
      return (gpLevel['current'] as num).toInt();
    }
    if (gpLevel is num) {
      return gpLevel.toInt();
    }

    final profile = _asMap(
      await _get('${StoryConfig.baseUrl}/auth/api/profile/'),
    );
    final profLevel = profile['level'];
    if (profile['status'] == true && profLevel is num) {
      return profLevel.toInt();
    }
    if (profLevel is Map && profLevel['current'] is num) {
      return (profLevel['current'] as num).toInt();
    }

    throw const StoryApiException(
      'Level pengguna belum tersedia dari server.',
    );
  }

  Future<StoryCatalog> fetchComics() async {
    _requireLogin();

    final body = await _get(StoryConfig.api('comics/'));

    final Map<String, dynamic> catalog;

    if (body is List) {
      catalog = {'user_level': await _fetchUserLevel(), 'comics': body};
    } else {
      catalog = _asMap(body);
    }

    return StoryCatalog.fromJson({
      ...catalog,
      'comics': (catalog['comics'] as List).map(_normalizeComic).toList(),
    });
  }

  Future<StoryDetail> fetchChapter(int bab) async {
    _requireLogin();

    final body = _asMap(await _get(StoryConfig.api('comics/$bab/')));

    final isWrapped = body.containsKey('comic');

    final comic = _normalizeComic(isWrapped ? body['comic'] : body);

    if (comic['is_unlocked'] != true) {
      throw StoryApiException(
        'Bab ini baru terbuka di Level '
        '${comic['unlock_level']}.',
      );
    }

    return StoryDetail.fromJson({
      'user_level': isWrapped ? body['user_level'] : await _fetchUserLevel(),
      'comic': comic,
    });
  }

  Future<StoryProgress> fetchProgress({
    required String expectedUsername,
  }) async {
    _requireLogin();

    final body = _asMap(
      await _get('${StoryConfig.baseUrl}/api/user/game_profile/'),
    );

    final progress = StoryProgress.fromJson(body);

    if (expectedUsername.isNotEmpty &&
        progress.username.isNotEmpty &&
        progress.username.toLowerCase() != expectedUsername.toLowerCase()) {
      throw const StoryApiException(
        'Identitas pengguna tidak sesuai dengan sesi login.',
        needsLogin: true,
      );
    }

    return progress;
  }

  Future<StoryRewardCatalog> fetchRewards() async {
    _requireLogin();

    final body = _asMap(await _get(StoryConfig.api('rewards/')));

    return StoryRewardCatalog.fromJson(body);
  }

  Future<String> claimReward(int rewardId, String csrfToken) async {
    _requireLogin();

    try {
      final body = _asMap(
        await request
            .post(StoryConfig.api('rewards/$rewardId/claim/'), {
              'csrfmiddlewaretoken': csrfToken,
            })
            .timeout(const Duration(seconds: 15)),
      );

      if (body['ok'] != true) {
        throw StoryApiException(
          body['message']?.toString() ??
              body['detail']?.toString() ??
              'Reward gagal diklaim.',
        );
      }

      return body['message']?.toString() ?? 'Reward berhasil diproses.';
    } on StoryApiException {
      rethrow;
    } catch (_) {
      throw const StoryApiException(
        'Gagal mengklaim reward. '
        'Muat ulang halaman sebelum mencoba lagi.',
      );
    }
  }

  Future<StoryChallengeCatalog> fetchChallengeCatalog() async {
    _requireLogin();

    final body = _asMap(await _get(StoryConfig.api('challenges/')));

    return StoryChallengeCatalog.fromJson(body);
  }

  Future<String> _challengePost(
    String path,
    Map<String, String> fields,
    String csrfToken,
  ) async {
    _requireLogin();

    try {
      final body = _asMap(
        await request
            .post(StoryConfig.api(path), {
              ...fields,
              'csrfmiddlewaretoken': csrfToken,
            })
            .timeout(const Duration(seconds: 15)),
      );

      if (body['ok'] != true) {
        throw StoryApiException(
          body['message']?.toString() ??
              body['detail']?.toString() ??
              'Tantangan gagal diproses.',
        );
      }

      return body['message']?.toString() ?? 'Tantangan berhasil diproses.';
    } on StoryApiException {
      rethrow;
    } catch (_) {
      throw const StoryApiException(
        'Request tantangan gagal. '
        'Muat ulang halaman sebelum mencoba lagi.',
      );
    }
  }

  Future<String> createChallenge({
    required int opponentId,
    required String metric,
    required int durationDays,
    required String csrfToken,
  }) {
    return _challengePost('challenges/create/', {
      'opponent': opponentId.toString(),
      'metric': metric,
      'duration_days': durationDays.toString(),
    }, csrfToken);
  }

  Future<String> acceptChallenge(String id, String csrfToken) {
    return _challengePost('challenges/$id/accept/', {}, csrfToken);
  }

  Future<String> cancelChallenge(String id, String csrfToken) {
    return _challengePost('challenges/$id/cancel/', {}, csrfToken);
  }

  Future<String> refreshChallenge(String id, String csrfToken) {
    return _challengePost('challenges/$id/refresh/', {}, csrfToken);
  }

  Future<List<StoryDuel>> fetchDuels() async {
    _requireLogin();

    final body = await _get(StoryConfig.api('challenges/'));

    final List<dynamic> duels = body is List
        ? body
        : _asMap(body)['challenges'] as List;

    return duels.map(_normalizeDuel).map(StoryDuel.fromJson).toList();
  }
}
