import 'package:karrgo_admin_f/core/lan/lan_keys.dart';
import 'package:karrgo_admin_f/features/administration/domain/backend_master.dart';
import 'package:karrgo_admin_f/features/administration/domain/master_repository.dart';
import 'package:karrgo_admin_f/features/administration/data/master_data_source.dart';
import 'package:karrgo_admin_f/network/api_failure.dart';

class MasterRepositoryImpl implements MasterRepository {
  const MasterRepositoryImpl(this._source);
  final MasterDataSource _source;
  @override
  Future<List<BackendControl>> controls() => _source.controls();
  @override
  Future<void> saveControl(BackendControl control) {
    if (!control.valid) {
      throw const ApiFailure(messageKey: LanKeys.invalidControlValue);
    }
    return _source.saveControl(control);
  }

  @override
  Future<List<BackendTranslation>> languages() => _source.languages();
  @override
  Future<void> saveTranslation(
    BackendTranslation translation,
    String version,
  ) async {
    if (!translation.valid || version.trim().isEmpty) {
      throw const ApiFailure(messageKey: LanKeys.apiInvalidFields);
    }
    final controls = await _source.controls();
    final previous = controls
        .where((item) => item.code == 'LAN_VERSION')
        .firstOrNull;
    if (previous?.value == version.trim()) {
      throw const ApiFailure(messageKey: LanKeys.apiNewVersionRequired);
    }
    await _source.saveTranslation(translation);
    try {
      await _source.saveControl(
        BackendControl(
          code: 'LAN_VERSION',
          type: 'TEXT',
          value: version.trim(),
          description: previous?.description ?? 'Translation bundle version',
        ),
      );
    } catch (_) {
      // The first write is durable even if the second fails. Do not report a
      // rollback or retry both writes automatically.
      throw const ApiFailure(messageKey: LanKeys.apiVersionPending);
    }
  }
}
