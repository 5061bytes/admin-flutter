import 'package:karrgo_core/http_util.dart';
import 'package:karrgo_admin_f/features/administration/domain/backend_master.dart';
import 'package:karrgo_admin_f/features/administration/data/master_data_source.dart';
import 'package:karrgo_admin_f/network/admin_api.dart';
import 'package:karrgo_admin_f/network/api_failure.dart';
import 'package:karrgo_admin_f/network/url/urls.dart';

class MasterDataSourceImpl implements MasterDataSource {
  const MasterDataSourceImpl(this._api);
  final AdminApi _api;
  @override
  Future<List<BackendControl>> controls() async {
    final data = await _api.request(RequestType.get, Urls.controls);
    if (data is! List) throw const ApiFailure();
    return List.unmodifiable(
      data.map((row) {
        if (row case {
          'ctrlCode': String code,
          'ctrlType': String type,
          'ctrlValue': String value,
        }) {
          return BackendControl(
            code: code,
            type: type,
            value: value,
            description: row['description'] as String? ?? '',
          );
        }
        throw const ApiFailure();
      }),
    );
  }

  @override
  Future<void> saveControl(BackendControl control) async {
    await _api.request(
      RequestType.put,
      Urls.controls,
      body: {
        'ctrlCode': control.code,
        'ctrlType': control.type,
        'ctrlValue': control.value,
        'description': control.description,
      },
    );
  }

  @override
  Future<List<BackendTranslation>> languages() async {
    final data = await _api.request(RequestType.get, Urls.languages);
    if (data is! List) throw const ApiFailure();
    return List.unmodifiable(
      data.map((row) {
        if (row case {'key': String key, 'en': String en, 'ta': String ta}) {
          return BackendTranslation(key: key, en: en, ta: ta);
        }
        throw const ApiFailure();
      }),
    );
  }

  @override
  Future<void> saveTranslation(BackendTranslation translation) async {
    await _api.request(
      RequestType.put,
      Urls.languages,
      body: {
        'key': translation.key,
        'en': translation.en,
        'ta': translation.ta,
      },
    );
  }
}
