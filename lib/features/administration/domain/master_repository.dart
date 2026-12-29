import 'package:karrgo_admin_f/features/administration/domain/backend_master.dart';

abstract interface class MasterRepository {
  Future<List<BackendControl>> controls();
  Future<void> saveControl(BackendControl control);
  Future<List<BackendTranslation>> languages();
  Future<void> saveTranslation(BackendTranslation translation, String version);
}
