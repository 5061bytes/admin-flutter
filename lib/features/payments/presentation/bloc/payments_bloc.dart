import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karrgo_admin_f/core/lan/lan_keys.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc.dart';

import 'package:karrgo_admin_f/mock/payment_data.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_event.dart';
import 'package:karrgo_admin_f/features/payments/presentation/bloc/payments_state.dart';

class PaymentsBloc extends RBloc<PaymentsEvent, PaymentsState> {
  PaymentsBloc() : super(const PaymentsState()) {
    on<RefundSubmitted>(_submitRefund);
    on<EvidenceAdded>((e, emit) {
      if (state.dispute != LanKeys.submitted) {
        emit(
          state.copyWith(evidence: (name: e.filename, size: e.size), event: e),
        );
      }
    });
    on<UpdateDispute>(_updateDispute);
  }
  void _submitRefund(RefundSubmitted event, Emitter<PaymentsState> emit) {
    final r = event.refund, p = paymentById(r.paymentId);
    // Validate against the latest balance even if a review was left open.
    if (p == null ||
        r.paise <= 0 ||
        r.paise > state.available(p) ||
        r.previous != state.refunded(p) ||
        r.full != (r.paise == state.available(p)) ||
        r.reason.trim().isEmpty ||
        state.refunds.any((item) => item.id == r.id)) {
      emit(state.copyWith(event: event, failed: true));
      return;
    }
    emit(
      state.copyWith(
        refunds: List.unmodifiable([...state.refunds, r]),
        event: event,
      ),
    );
  }

  void _updateDispute(UpdateDispute e, Emitter<PaymentsState> emit) {
    if (state.dispute == LanKeys.submitted ||
        (e.submit && state.evidence == null)) {
      return;
    }
    emit(
      state.copyWith(
        dispute: e.submit ? LanKeys.submitted : LanKeys.draftSaved,
        event: e,
      ),
    );
  }
}
