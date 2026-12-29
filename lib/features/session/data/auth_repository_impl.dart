import 'package:karrgo_admin_f/features/session/domain/auth_repository.dart';
import 'package:karrgo_admin_f/features/session/data/auth_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._source);
  final AuthDataSource _source;
  @override
  bool get demo => _source.demo;
  @override
  String? get userName => _source.userName;
  @override
  Duration? get sessionLifetime => _source.sessionLifetime;
  @override
  Stream<Duration?> get sessionChanges => _source.sessionChanges;
  @override
  Future<String?> restore() => _source.restore();
  @override
  Future<Duration?> login(String email, String password) =>
      _source.login(email.trim(), password);
  @override
  Future<Duration?> refresh() => _source.refresh();
  @override
  Future<void> logout() => _source.logout();
  @override
  void dispose() => _source.dispose();
}
