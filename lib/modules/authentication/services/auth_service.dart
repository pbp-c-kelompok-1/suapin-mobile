import 'package:pbp_django_auth/pbp_django_auth.dart';

import '../../../core/config/api_config.dart';
import '../models/user_profile.dart';

class AuthService {
  final CookieRequest request;

  AuthService(this.request);

  bool get isAuthenticated => request.loggedIn;

  Future<Map<String, dynamic>> _confirmLogin(dynamic response) async {
    if (response is! Map<String, dynamic> || response['status'] != true) {
      return response is Map<String, dynamic>
          ? response
          : {'status': false, 'message': 'Respons login tidak valid.'};
    }

    request.loggedIn = true;
    final profile = await getProfile();
    if (profile != null) return response;

    request.loggedIn = false;
    return {
      ...response,
      'status': false,
      'message':
          'Server menerima login, tetapi sesi belum terbaca. Coba masuk lagi.',
    };
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    await request.init();
    final url = ApiConfig.endpoint('/auth/api/login/');
    try {
      final response = await request.login(url, {
        'username': username,
        'password': password,
      });
      return await _confirmLogin(response);
    } catch (e) {
      final fallbackUrl = ApiConfig.endpoint('/auth/login/');
      try {
        final response = await request.login(fallbackUrl, {
          'username': username,
          'password': password,
        });
        return await _confirmLogin(response);
      } catch (err) {
        return {'status': false, 'message': 'Gagal terhubung ke server: $err'};
      }
    }
  }

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
  }) async {
    await request.init();
    final url = ApiConfig.endpoint('/auth/api/register/');
    try {
      final response = await request.post(url, {
        'username': username,
        'email': email,
        'password': password,
        'password_confirm': passwordConfirm,
      });
      return response is Map<String, dynamic>
          ? response
          : {'status': false, 'message': 'Respons daftar tidak valid.'};
    } catch (e) {
      return {'status': false, 'message': 'Gagal mendaftar: $e'};
    }
  }

  Future<bool> logout() async {
    await request.init();
    final url = ApiConfig.endpoint('/auth/api/logout/');
    bool ok = false;
    try {
      final response = await request.logout(url);
      ok = response is Map && response['status'] == true;
    } catch (_) {
      try {
        final fallbackUrl = ApiConfig.endpoint('/auth/logout/');
        final response = await request.logout(fallbackUrl);
        ok = response is Map && response['status'] == true;
      } catch (_) {
        ok = true;
      }
    } finally {
      // Pastikan seluruh cookie dan state lokal benar-benar bersih di pbp_django_auth.
      request.loggedIn = false;
      request.cookies.clear();
      request.headers.remove('cookie');
      request.jsonData = {};
      await request.persist('{}');
    }
    return ok;
  }

  Future<UserProfile?> getProfile([String? username]) async {
    await request.init();
    if (username == null && !request.loggedIn) {
      return null;
    }
    final path = username != null
        ? '/auth/api/profile/$username/'
        : '/auth/api/profile/';
    final url = ApiConfig.endpoint(path);

    try {
      final response = await request.get(url);
      if (response != null && response is Map<String, dynamic>) {
        if (response['status'] == true) {
          return UserProfile.fromJson(response);
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
