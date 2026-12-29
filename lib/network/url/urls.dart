abstract final class Urls {
  /// Set in `config/dev.json` or `config/prod.json` at build time.
  static const baseUrl = String.fromEnvironment('KARRGO_API_BASE_URL');

  // Relative to the full gateway root, including /admin/api/v1.
  static const login = 'auth/admin/login';
  static const refresh = 'auth/token/refresh';
  static const logout = 'auth/logout';
  static const pendingDrivers = 'admin/drivers/pending';
  static const controls = 'admin/controls';
  static const languages = 'admin/languages';
  static String driverKyc(String id) => 'admin/drivers/${_id(id)}/kyc';
  static String rideRatings(String id) => 'admin/rides/${_id(id)}/ratings';

  static bool validId(String value) => RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  ).hasMatch(value);

  static String _id(String value) {
    if (!validId(value)) throw const FormatException('Invalid record ID');
    return value;
  }
}
