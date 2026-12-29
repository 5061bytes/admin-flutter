import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:karrgo_core/http_util.dart';
import 'package:karrgo_admin_f/core/lan/lan_keys.dart';
import 'package:karrgo_admin_f/features/session/data/auth_data_source.dart';
import 'package:karrgo_admin_f/features/session/domain/auth_repository.dart';
import 'package:karrgo_admin_f/network/admin_api.dart';
import 'package:karrgo_admin_f/network/api_failure.dart';
import 'package:karrgo_admin_f/network/url/urls.dart';

class AuthDataSourceImpl implements AuthDataSource {
  AuthDataSourceImpl(this._api, {this.storage}) {
    _api.refreshAccessToken = () async {
      _transportRefreshing = true;
      try {
        await refresh();
        return _accessToken;
      } finally {
        _transportRefreshing = false;
      }
    };
    _api.onUnauthorized = _invalidate;
  }
  final AdminApi _api;
  final FlutterSecureStorage? storage;
  final _changes = StreamController<Duration?>.broadcast();
  String? _refreshToken;
  String? _accessToken;
  bool _transportRefreshing = false;
  String? _userName;
  Duration? _lifetime;
  static const _refreshKey = 'admin-refresh-token';
  Future<Duration?>? _refreshing;
  int _generation = 0;
  bool _disposed = false;
  @override
  bool get demo => _api.demo;
  @override
  String? get userName => _userName;
  @override
  Duration? get sessionLifetime => _lifetime;
  @override
  Stream<Duration?> get sessionChanges => _changes.stream;

  @override
  Future<String?> restore() async {
    if (demo) {
      if (storage == null || kIsWeb) return null;
      return _userName = await storage!.read(key: 'admin-session-user');
    }
    final token = await storage?.read(key: _refreshKey);
    if (token == null || token.isEmpty) return null;
    _refreshToken = token;
    try {
      await refresh();
      return _userName;
    } catch (_) {
      await storage?.delete(key: _refreshKey);
      return null;
    }
  }

  @override
  Future<Duration?> login(String email, String password) async {
    final generation = ++_generation;
    if (demo) {
      if (email != 'raj' || password != '123') {
        throw const AuthError(LanKeys.useDemo);
      }
      _userName = 'raj';
      await storage?.write(key: 'admin-session-user', value: _userName);
      return null;
    }
    try {
      final data = await _api.request(
        RequestType.post,
        Urls.login,
        body: {'email': email, 'password': password},
        authenticated: false,
      );
      final lifetime = _accept(data, generation);
      await storage?.write(key: _refreshKey, value: _refreshToken);
      return lifetime;
    } on ApiFailure catch (error) {
      throw AuthError(
        error.messageKey == LanKeys.secureService
            ? LanKeys.secureService
            : LanKeys.loginFailed,
      );
    }
  }

  Duration _accept(Object? data, int generation) {
    if (_disposed || generation != _generation) {
      throw const AuthError(LanKeys.expired);
    }
    if (data
        case {
          'accessToken': String access,
          'refreshToken': String refresh,
          'tokenType': 'Bearer',
          'expiresIn': int ms,
          'user': {'email': String email, 'role': 'ADMIN', 'active': true},
        }
        when access.trim().isNotEmpty && refresh.trim().isNotEmpty && ms > 0) {
      _accessToken = access;
      if (!_transportRefreshing) _api.client.token = access;
      _refreshToken = refresh;
      _userName = email;
      return _lifetime = Duration(milliseconds: ms);
    }
    throw const AuthError(LanKeys.incompleteSession);
  }

  @override
  Future<Duration?> refresh() {
    if (demo) return Future.value(null);
    return _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
  }

  Future<Duration?> _refresh() async {
    final token = _refreshToken;
    final generation = _generation;
    if (token == null) throw const AuthError(LanKeys.expired);
    try {
      final data = await _api.request(
        RequestType.post,
        Urls.refresh,
        body: {'refreshToken': token},
        authenticated: false,
      );
      final duration = _accept(data, generation);
      await storage?.write(key: _refreshKey, value: _refreshToken);
      if (!_disposed) _changes.add(duration);
      return duration;
    } catch (_) {
      if (generation == _generation) _invalidate();
      rethrow;
    }
  }

  void _invalidate() {
    _generation++;
    _refreshToken = null;
    _accessToken = null;
    _userName = null;
    _lifetime = null;
    unawaited(storage?.delete(key: _refreshKey) ?? Future<void>.value());
    _api.clearSession();
    if (!_disposed) _changes.add(null);
  }

  @override
  Future<void> logout() async {
    final token = _refreshToken;
    // HttpUtil captures the bearer synchronously before local invalidation.
    final request = token == null
        ? null
        : _api.request(
            RequestType.post,
            Urls.logout,
            body: {'refreshToken': token},
          );
    _invalidate();
    try {
      await request;
    } catch (_) {
      // Local sign-out is unconditional; server revocation may require retry
      // outside this now-ended session when the service is unavailable.
    }
    await storage?.delete(key: 'admin-session-user');
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _refreshToken = null;
    _accessToken = null;
    _userName = null;
    _lifetime = null;
    _api.clearSession();
    _api.refreshAccessToken = null;
    _api.onUnauthorized = null;
    _changes.close();
  }
}
