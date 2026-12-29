import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:karrgo_core/http_util.dart';
import 'package:karrgo_admin_f/features/administration/data/master_data_source_impl.dart';
import 'package:karrgo_admin_f/features/administration/data/master_repository_impl.dart';
import 'package:karrgo_admin_f/features/administration/domain/backend_master.dart';
import 'package:karrgo_admin_f/features/directory/data/directory_data_source_impl.dart';
import 'package:karrgo_admin_f/features/directory/data/directory_repository_impl.dart';
import 'package:karrgo_admin_f/features/directory/domain/backend_directory.dart';
import 'package:karrgo_admin_f/features/session/data/auth_data_source_impl.dart';
import 'package:karrgo_admin_f/features/session/data/auth_repository_impl.dart';
import 'package:karrgo_admin_f/network/admin_api.dart';
import 'package:karrgo_admin_f/network/api_failure.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const uuid = '12345678-1234-1234-1234-123456789abc';
  test(
    'login, secure restore, refresh and logout use gateway contract',
    () async {
      FlutterSecureStorage.setMockInitialValues({});
      final paths = <String>[];
      final api = AdminApi(
        baseUrl: 'https://example.com/admin/api/v1',
        interceptors: [
          InterceptorsWrapper(
            onRequest: (r, h) {
              paths.add(r.uri.path);
              h.resolve(
                Response(
                  requestOptions: r,
                  statusCode: 200,
                  data: {
                    'status': true,
                    'err': null,
                    'data': r.uri.path.endsWith('/logout')
                        ? null
                        : {
                            'accessToken': 'access',
                            'refreshToken': 'refresh',
                            'tokenType': 'Bearer',
                            'expiresIn': 900000,
                            'user': {
                              'email': 'admin@example.com',
                              'role': 'ADMIN',
                              'active': true,
                            },
                          },
                  },
                ),
              );
            },
          ),
        ],
      );
      const storage = FlutterSecureStorage();
      final first = AuthRepositoryImpl(
        AuthDataSourceImpl(api, storage: storage),
      );
      await first.login('admin@example.com', 'secret');
      expect(await storage.read(key: 'admin-refresh-token'), 'refresh');
      first.dispose();
      // Disposing a provider represents app shutdown, not user sign-out.
      // The refresh credential remains available for the next launch.
      expect(await storage.read(key: 'admin-refresh-token'), 'refresh');
      final second = AuthRepositoryImpl(
        AuthDataSourceImpl(api, storage: storage),
      );
      expect(await second.restore(), 'admin@example.com');
      expect(second.sessionLifetime, const Duration(minutes: 15));
      await second.logout();
      expect(await storage.read(key: 'admin-refresh-token'), isNull);
      expect(paths, [
        '/admin/api/v1/auth/admin/login',
        '/admin/api/v1/auth/token/refresh',
        '/admin/api/v1/auth/logout',
      ]);
      second.dispose();
    },
  );

  test('masters use declared codes and translation/version writes', () async {
    final requests = <({String path, String method, Object? body})>[];
    final api = AdminApi(
      baseUrl: 'https://example.com/admin/api/v1',
      interceptors: [
        InterceptorsWrapper(
          onRequest: (r, h) {
            requests.add((path: r.uri.path, method: r.method, body: r.data));
            h.resolve(
              Response(
                requestOptions: r,
                statusCode: 200,
                data: {
                  'status': true,
                  'err': null,
                  'data': r.method == 'GET' && r.uri.path.endsWith('/controls')
                      ? [
                          {
                            'ctrlCode': 'LAN_VERSION',
                            'ctrlType': 'TEXT',
                            'ctrlValue': '1',
                            'description': 'Version',
                          },
                        ]
                      : r.method == 'GET'
                      ? []
                      : null,
                },
              ),
            );
          },
        ),
      ],
    );
    api.client.token = 'access';
    final repo = MasterRepositoryImpl(MasterDataSourceImpl(api));
    expect(
      () => repo.saveControl(
        const BackendControl(
          code: 'BASE_FARE',
          type: 'INTEGER',
          value: '1',
          description: '',
        ),
      ),
      throwsA(isA<ApiFailure>()),
    );
    await repo.saveTranslation(
      const BackendTranslation(
        key: 'ride.request',
        en: 'Request',
        ta: 'கோரிக்கை',
      ),
      '2',
    );
    expect(requests.map((r) => r.path), [
      '/admin/api/v1/admin/controls',
      '/admin/api/v1/admin/languages',
      '/admin/api/v1/admin/controls',
    ]);
    expect(requests.last.method, 'PUT');
    expect(requests.last.body, containsPair('ctrlCode', 'LAN_VERSION'));
  });

  test('KYC requires reason and ratings validate UUID', () async {
    final requests = <String>[];
    final api = AdminApi(
      baseUrl: 'https://example.com/admin/api/v1',
      interceptors: [
        InterceptorsWrapper(
          onRequest: (r, h) {
            requests.add(r.uri.path);
            h.resolve(
              Response(
                requestOptions: r,
                statusCode: 200,
                data: {
                  'status': true,
                  'err': null,
                  'data': r.method == 'PATCH'
                      ? {'id': uuid, 'userId': uuid, 'status': 'REJECTED'}
                      : [],
                },
              ),
            );
          },
        ),
      ],
    );
    api.client.token = 'access';
    final repo = DirectoryRepositoryImpl(DirectoryDataSourceImpl(api));
    expect(
      () => repo.reviewKyc(uuid, KycDecision.rejected, ''),
      throwsA(isA<ApiFailure>()),
    );
    expect(() => repo.ratings('bad/id'), throwsA(isA<ApiFailure>()));
    expect(requests, isEmpty);
    expect(
      (await repo.reviewKyc(uuid, KycDecision.rejected, 'Unreadable')).status,
      'REJECTED',
    );
    expect(await repo.ratings(uuid), isEmpty);
    expect(requests, [
      '/admin/api/v1/admin/drivers/$uuid/kyc',
      '/admin/api/v1/admin/rides/$uuid/ratings',
    ]);
  });
}
