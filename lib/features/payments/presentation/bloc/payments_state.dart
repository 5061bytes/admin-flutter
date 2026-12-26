import 'package:karrgo_admin_f/core/lan/lan_keys.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_state.dart';

import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/features/payments/domain/payment.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_event.dart';

final class PaymentsState extends RBlocState<PaymentsEvent> {
  const PaymentsState({
    this.refunds = const [],
    this.evidence,
    this.dispute = LanKeys.notSubmitted,
    super.lastEvent,
    super.eventStatus,
  });
  final List<Refund> refunds;
  final ({String name, int size})? evidence;
  final String dispute;
  int get newRefunds => refunds.fold(0, (n, r) => n + r.paise);
  int refunded(Payment p) => p.originalStatus == LanKeys.refunded
      ? p.total
      : refunds
            .where((r) => r.paymentId == p.id)
            .fold(0, (n, r) => n + r.paise);
  int available(Payment p) =>
      p.originalStatus == LanKeys.succeeded ? p.total - refunded(p) : 0;
  String status(Payment p) =>
      refunded(p) > 0 ? LanKeys.refunded : p.originalStatus;
  PaymentsState copyWith({
    List<Refund>? refunds,
    ({String name, int size})? evidence,
    String? dispute,
    required PaymentsEvent event,
    bool failed = false,
  }) => PaymentsState(
    refunds: refunds ?? this.refunds,
    evidence: evidence ?? this.evidence,
    dispute: dispute ?? this.dispute,
    lastEvent: event,
    eventStatus: failed ? EventStatus.error : EventStatus.done,
  );
}
