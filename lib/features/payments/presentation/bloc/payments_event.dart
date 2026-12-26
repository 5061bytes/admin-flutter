import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';

import 'package:karrgo_admin_f/features/payments/domain/payment.dart';

sealed class PaymentsEvent extends RBlocEvent {
  const PaymentsEvent();
}

final class RefundSubmitted extends PaymentsEvent {
  const RefundSubmitted(this.refund);
  final Refund refund;
}

final class EvidenceAdded extends PaymentsEvent {
  const EvidenceAdded(this.filename, this.size);
  final String filename;
  final int size;
}

final class UpdateDispute extends PaymentsEvent {
  const UpdateDispute({this.submit = false});
  final bool submit;
}
