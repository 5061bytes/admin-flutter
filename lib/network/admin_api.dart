import 'package:karrgo_core/http_util.dart';
import 'package:karrgo_admin_f/core/lan/app_strings.dart';
import 'package:karrgo_admin_f/core/lan/lan_keys.dart';
import 'package:karrgo_admin_f/network/api_failure.dart';
import 'package:karrgo_admin_f/network/url/urls.dart';

/// Admin envelope adapter. Transport, bearer headers and single-flight 401
/// refresh/replay are supplied by karrgo_core's HttpUtil.
class AdminApi {
  AdminApi({this.baseUrl = Urls.baseUrl, this.interceptors = const []});
  final String baseUrl;
  final List<Interceptor> interceptors;
  HttpUtil? _client;
  Future<String?> Function()? refreshAccessToken;
  void Function()? onUnauthorized;
  bool get demo => baseUrl.isEmpty;
  int _generation = 0;

  HttpUtil get client {
    final uri = Uri.tryParse(baseUrl);
    if (uri == null ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        !(uri.scheme == 'https' ||
            (uri.scheme == 'http' &&
                const [
                  'localhost',
                  '127.0.0.1',
                  '::1',
                  '10.0.2.2',
                ].contains(uri.host)))) {
      throw const ApiFailure(messageKey: LanKeys.secureService);
    }
    return _client ??= HttpUtil.initialize(
      baseUrl: baseUrl,
      refreshToken: () async => refreshAccessToken?.call(),
      interceptors: interceptors,
    );
  }

  void clearSession() {
    _generation++;
    _client?.token = null;
  }

  Future<Object?> request(
    RequestType method,
    String path, {
    Map<String, Object?>? body,
    bool authenticated = true,
  }) async {
    final generation = _generation;
    try {
      final response = await client.request<Object?>(
        reqType: method,
        url: path,
        body: body,
        requiresAuth: authenticated,
        usePayloadEncryption: false,
        extraHeaders: {
          'Content-Type': 'application/json',
          'Accept-Language': AppStrings.instance.language.name,
        },
      );
      if (authenticated && generation != _generation) {
        throw const ApiFailure(messageKey: LanKeys.expired);
      }
      if (response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300) {
        if (response.data case {
          'status': true,
          'data': final data,
          'err': null,
        }) {
          return data;
        }
      }
      throw ApiFailure.fromEnvelope(response.data);
    } on DioException catch (error) {
      if (authenticated &&
          error.response?.statusCode == 401 &&
          generation == _generation) {
        onUnauthorized?.call();
      }
      throw ApiFailure.fromEnvelope(error.response?.data);
    }
  }
}
