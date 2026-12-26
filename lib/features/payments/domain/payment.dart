import 'package:karrgo_admin_f/core/lan/lan_keys.dart';

class Payment {
  const Payment(
    this.number,
    this.rideNumber,
    this.rider,
    this.method,
    this.total,
    this.originalStatus,
    this.time,
  );
  final int number, rideNumber, total; // Monetary values are in paise.
  final String rider, method, originalStatus, time;
  String get id => 'KR-P$number';
  String get gatewayId => 'pay_Demo$number';
  String get orderId => 'order_Demo$rideNumber';
  String get ride => 'KR-$rideNumber';
  bool get captured =>
      originalStatus != LanKeys.awaiting && originalStatus != LanKeys.failed;
  int get fee => captured ? (total * 236 + 5000) ~/ 10000 : 0;
  String get failure =>
      number == 1082 ? LanKeys.bankDeclined : LanKeys.authTimeout;
}

class Refund {
  const Refund({
    required this.paymentId,
    required this.paise,
    required this.previous,
    required this.full,
    required this.reason,
    required this.note,
    required this.sequence,
  });
  final String paymentId, reason, note;
  final int paise, previous, sequence;
  final bool full;
  String get suffix => sequence.toString().padLeft(2, '0');
  String get id => 'RF-DEMO-${full ? 'F' : 'P'}$suffix';
  String get reference => 'rfnd_Demo${full ? 'Full' : 'Part'}$suffix';
}

int? parsePaise(String input) {
  final match = RegExp(r'^(\d{1,8})(?:\.(\d{1,2}))?$').firstMatch(input.trim());
  if (match == null) return null;
  return int.parse(match[1]!) * 100 +
      int.parse((match[2] ?? '').padRight(2, '0'));
}
