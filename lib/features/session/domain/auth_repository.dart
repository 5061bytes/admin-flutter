abstract interface class AuthRepository {
  bool get demo;
  String? get userName;
  Duration? get sessionLifetime;
  Stream<Duration?> get sessionChanges;
  Future<String?> restore();
  Future<Duration?> login(String email, String password);
  Future<Duration?> refresh();
  Future<void> logout();
  void dispose();
}

class AuthError implements Exception {
  const AuthError(this.messageKey);
  final String messageKey;
}
