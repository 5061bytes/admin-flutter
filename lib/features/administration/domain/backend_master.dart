class BackendControl {
  const BackendControl({
    required this.code,
    required this.type,
    required this.value,
    required this.description,
  });
  final String code, type, value, description;
  static const codes = [
    'LAN_VERSION',
    'RIDE_REQUEST_EXPIRATION_MINUTES',
    'OTP_EXPIRATION_MINUTES',
    'OTP_RETRY_LIMIT',
    'OTP_LENGTH',
  ];
  bool get valid {
    if (!codes.contains(code) || value.trim().isEmpty) return false;
    if (code == 'LAN_VERSION') return type == 'TEXT';
    final number = BigInt.tryParse(value);
    return type == 'INTEGER' &&
        number != null &&
        number > BigInt.zero &&
        (code != 'OTP_LENGTH' ||
            (number >= BigInt.from(4) && number <= BigInt.from(10)));
  }
}

class BackendTranslation {
  const BackendTranslation({
    required this.key,
    required this.en,
    required this.ta,
  });
  final String key, en, ta;
  bool get valid =>
      key.trim().isNotEmpty && en.trim().isNotEmpty && ta.trim().isNotEmpty;
}
