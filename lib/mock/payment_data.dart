import 'package:karrgo_admin_f/core/lan/lan_keys.dart';

import 'package:karrgo_admin_f/features/payments/domain/payment.dart';
import 'package:karrgo_admin_f/mock/directory_data.dart';

/// Surface one example of each status on the compact first page.
final mobilePayments = _prioritizeStatuses(payments);

List<Payment> _prioritizeStatuses(List<Payment> source) {
  final seen = <String>{};
  final first = <Payment>[], rest = <Payment>[];
  for (final payment in source) {
    (seen.add(payment.originalStatus) ? first : rest).add(payment);
  }
  return List.unmodifiable([...first, ...rest]);
}

/// The seven transactions from the design plus sample captures for the remaining pages.
/// The full list reconciles to the UPI and card totals in the performance report.
final payments = List<Payment>.unmodifiable([
  const Payment(
    1084,
    1038,
    'Anitha Selvi',
    LanKeys.upi,
    35000,
    LanKeys.succeeded,
    '11:42 AM',
  ),
  const Payment(
    1083,
    1037,
    'R. Karthik',
    LanKeys.upi,
    65000,
    LanKeys.awaiting,
    '11:36 AM',
  ),
  const Payment(
    1082,
    1036,
    'Nila Raman',
    LanKeys.card,
    45000,
    LanKeys.failed,
    '11:31 AM',
  ),
  const Payment(
    1081,
    1035,
    'S. Prakash',
    LanKeys.upi,
    40000,
    LanKeys.refunded,
    '11:24 AM',
  ),
  const Payment(
    1080,
    1034,
    'Divya Kumar',
    LanKeys.upi,
    25000,
    LanKeys.awaiting,
    '11:10 AM',
  ),
  const Payment(
    1079,
    1033,
    'Muthu Raj',
    LanKeys.card,
    60000,
    LanKeys.failed,
    '10:58 AM',
  ),
  const Payment(
    1078,
    1032,
    'Anitha Selvi',
    LanKeys.card,
    55000,
    LanKeys.disputed,
    '10:46 AM',
  ),
  for (int i = 0; i < 103; i++)
    Payment(
      1077 - i,
      1031 - i,
      customers[i % customers.length].name,
      i < 17 ? LanKeys.card : LanKeys.upi,
      i < 16
          ? 6000
          : i == 16
          ? 9000
          : i == 102
          ? 8500
          : 7300,
      LanKeys.succeeded,
      paymentTime(645 - i * 4),
    ),
]);

String paymentTime(int minutes) =>
    '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')} AM';
Payment? paymentById(String? id) =>
    payments.where((p) => p.id == id).firstOrNull;
