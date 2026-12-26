import 'package:karrgo_core/http_util.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:karrgo_admin_f/core/lan/app_strings.dart';
import 'package:karrgo_admin_f/core/lan/lan_keys.dart';

class AuthError implements Exception {
  const AuthError(this.messageKey);
  final String messageKey;
}

class AuthRepository {
  AuthRepository({
    this.baseUrl = const String.fromEnvironment('KARRGO_API_BASE_URL'),
    this._client,
    this.storage,
  });

  final String baseUrl;
  HttpUtil? _client;
  String? _refresh;
  final FlutterSecureStorage? storage;
  String? userName;
  bool get demo => baseUrl.isEmpty;

  Future<String?> restore() async {
    if (storage == null) return null;
    if (kIsWeb || !demo) {
      await storage!.delete(key: 'admin-session-user');
      return null;
    }
    return userName = await storage!.read(key: 'admin-session-user');
  }

  HttpUtil get _api {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        !(uri.scheme == 'https' ||
            (uri.scheme == 'http' &&
                const ['localhost', '127.0.0.1', '::1'].contains(uri.host)))) {
      throw const AuthError(LanKeys.secureService);
    }
    return _client ??= HttpUtil.initialize(baseUrl: uri.origin);
  }

  Future<Response<dynamic>> _post(
    String path,
    Map<String, String> body, {
    bool requiresAuth = false,
  }) => _api
      .request<dynamic>(
        reqType: RequestType.post,
        url: 'api/v1/auth/$path',
        requiresAuth: requiresAuth,
        usePayloadEncryption: false,
        extraHeaders: {'Accept-Language': AppStrings.instance.language.name},
        body: body,
      )
      .timeout(const Duration(seconds: 15));

  Future<Duration?> login(String email, String password) async {
    if (demo) {
      if (email != 'raj' || password != '123') {
        throw const AuthError(LanKeys.useDemo);
      }
      userName = 'raj';
      await storage?.write(key: 'admin-session-user', value: userName);
      return null;
    }
    final Response<dynamic> response;
    try {
      response = await _post('admin/login', {
        'email': email,
        'password': password,
      });
    } on DioException catch (error) {
      if (error.response == null) rethrow;
      throw _loginFailure(error.response?.statusCode);
    }
    if (response.statusCode != 200) throw _loginFailure(response.statusCode);
    if (response.data
        case {
          'success': true,
          'data': {
            'accessToken': String access,
            'refreshToken': String refresh,
            'expiresIn': int ms,
          },
        }
        when access.isNotEmpty && refresh.isNotEmpty && ms > 0) {
      _api.token = access;
      _refresh = refresh;
      userName = email;
      await storage?.write(key: 'admin-session-user', value: userName);
      return Duration(milliseconds: ms);
    }
    throw const AuthError(LanKeys.incompleteSession);
  }

  AuthError _loginFailure(int? status) => AuthError(
    status == 401 || status == 403
        ? LanKeys.invalidCredentials
        : LanKeys.loginFailed,
  );

  Future<void> logout() async {
    userName = null;
    await storage?.delete(key: 'admin-session-user');
    final refresh = _refresh;
    if (refresh == null) return;
    // HttpUtil captures the current token when starting the logout request.
    final request = _post('logout', {
      'refreshToken': refresh,
    }, requiresAuth: true);
    dispose();
    try {
      await request;
    } on Exception {
      // The local session is cleared even if the service is offline.
    }
  }

  void dispose() {
    _refresh = null;
    _client?.token = null;
  }
}
