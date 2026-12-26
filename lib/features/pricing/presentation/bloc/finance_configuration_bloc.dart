import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_state.dart';

import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/features/pricing/domain/finance_configuration.dart';

sealed class FinanceConfigurationEvent extends RBlocEvent {
  const FinanceConfigurationEvent();
}

class PricingMasterSaved extends FinanceConfigurationEvent {
  const PricingMasterSaved(this.configuration);
  final PricingMasterConfiguration configuration;
}

class WaitingChargeSaved extends FinanceConfigurationEvent {
  const WaitingChargeSaved(this.configuration);
  final WaitingChargeConfiguration configuration;
}

class CouponSaved extends FinanceConfigurationEvent {
  const CouponSaved(this.configuration, {this.existingCode});
  final CouponConfiguration configuration;
  final String? existingCode;
}

class CouponStatusChanged extends FinanceConfigurationEvent {
  const CouponStatusChanged(this.code, this.active);
  final String code;
  final bool active;
}

class CancellationChargeSaved extends FinanceConfigurationEvent {
  const CancellationChargeSaved(this.configuration);
  final CancellationChargeConfiguration configuration;
}

class CommissionConfigurationSaved extends FinanceConfigurationEvent {
  const CommissionConfigurationSaved(this.configuration);
  final CommissionConfiguration configuration;
}

class SettlementConfigurationSaved extends FinanceConfigurationEvent {
  const SettlementConfigurationSaved(this.configuration);
  final SettlementConfiguration configuration;
}

class FinanceConfigurationState extends RBlocState<FinanceConfigurationEvent> {
  const FinanceConfigurationState({
    this.pricing = const PricingMasterConfiguration(),
    this.waiting = const WaitingChargeConfiguration(),
    this.coupons = const [],
    this.cancellationCharges = const [],
    this.commission = const CommissionConfiguration(),
    this.commissionHistory = const [],
    this.settlement = const SettlementConfiguration(),
    this.error,
    super.lastEvent,
    super.eventStatus,
  });

  final PricingMasterConfiguration pricing;
  final WaitingChargeConfiguration waiting;
  final List<CouponConfiguration> coupons;
  final List<CancellationChargeConfiguration> cancellationCharges;
  final CommissionConfiguration commission;
  final List<CommissionConfiguration> commissionHistory;
  final SettlementConfiguration settlement;
  final String? error;
}

class FinanceConfigurationBloc
    extends RBloc<FinanceConfigurationEvent, FinanceConfigurationState> {
  FinanceConfigurationBloc() : super(const FinanceConfigurationState()) {
    on<PricingMasterSaved>((event, emit) {
      final value = event.configuration;
      if (value.baseFarePaise < 0 ||
          value.includedDistanceMeters < 0 ||
          value.additionalKmPaise < 0 ||
          value.minimumFarePaise < 0 ||
          value.additionalChargePaise < 0) {
        emit(_next(event: event, error: 'invalidPricing'));
        return;
      }
      emit(_next(event: event, pricing: value, status: EventStatus.done));
    });
    on<WaitingChargeSaved>((event, emit) {
      final value = event.configuration;
      if (value.freeSeconds < 0 ||
          value.chargePaise < 0 ||
          value.intervalSeconds <= 0 ||
          (value.maximumPaise != null && value.maximumPaise! < 0)) {
        emit(_next(event: event, error: 'invalidWaiting'));
        return;
      }
      emit(_next(event: event, waiting: value, status: EventStatus.done));
    });
    on<CouponSaved>((event, emit) {
      final coupon = event.configuration;
      final invalidDiscount =
          coupon.discountValue <= 0 ||
          (coupon.discountKind == DiscountKind.percentage &&
              coupon.discountValue > 10000);
      final duplicate = state.coupons.any(
        (current) =>
            current.code.toUpperCase() == coupon.code.toUpperCase() &&
            current.code.toUpperCase() != event.existingCode?.toUpperCase(),
      );
      final missingOriginal =
          event.existingCode != null &&
          !state.coupons.any((current) => current.code == event.existingCode);
      if (coupon.code.trim().isEmpty ||
          coupon.name.trim().isEmpty ||
          coupon.validUntil.isBefore(coupon.validFrom) ||
          invalidDiscount ||
          duplicate ||
          missingOriginal ||
          (coupon.maximumDiscountPaise ?? 0) < 0 ||
          (coupon.minimumFarePaise ?? 0) < 0 ||
          (coupon.usageLimit != null && coupon.usageLimit! < 1) ||
          (coupon.perUserLimit != null && coupon.perUserLimit! < 1)) {
        emit(
          _next(
            event: event,
            error: duplicate ? 'duplicateCoupon' : 'invalidCoupon',
          ),
        );
        return;
      }
      emit(
        _next(
          event: event,
          coupons: event.existingCode == null
              ? [...state.coupons, coupon]
              : [
                  for (final current in state.coupons)
                    current.code == event.existingCode ? coupon : current,
                ],
          status: EventStatus.done,
        ),
      );
    });
    on<CouponStatusChanged>((event, emit) {
      emit(
        _next(
          event: event,
          coupons: [
            for (final coupon in state.coupons)
              coupon.code == event.code
                  ? CouponConfiguration(
                      code: coupon.code,
                      name: coupon.name,
                      description: coupon.description,
                      discountKind: coupon.discountKind,
                      discountValue: coupon.discountValue,
                      maximumDiscountPaise: coupon.maximumDiscountPaise,
                      minimumFarePaise: coupon.minimumFarePaise,
                      validFrom: coupon.validFrom,
                      validUntil: coupon.validUntil,
                      usageLimit: coupon.usageLimit,
                      perUserLimit: coupon.perUserLimit,
                      active: event.active,
                    )
                  : coupon,
          ],
          status: EventStatus.done,
        ),
      );
    });
    on<CancellationChargeSaved>((event, emit) {
      final value = event.configuration;
      if (value.chargePaise < 0 ||
          value.freeDurationSeconds < 0 ||
          value.conditions.trim().isEmpty ||
          value.rideStatus.trim().isEmpty) {
        emit(_next(event: event, error: 'invalidCancellation'));
        return;
      }
      emit(
        _next(
          event: event,
          cancellationCharges: [
            for (final old in state.cancellationCharges)
              if (old.party != value.party) old,
            value,
          ],
          status: EventStatus.done,
        ),
      );
    });
    on<CommissionConfigurationSaved>((event, emit) {
      final value = event.configuration;
      if (value.initialPeriodDays < 0 ||
          value.initialFixedPaise < 0 ||
          value.regularBasisPoints < 0 ||
          value.regularBasisPoints > 10000) {
        emit(_next(event: event, error: 'invalidCommission'));
        return;
      }
      final next = CommissionConfiguration(
        initialPeriodDays: value.initialPeriodDays,
        initialFixedPaise: value.initialFixedPaise,
        regularBasisPoints: value.regularBasisPoints,
        effectiveDate: value.effectiveDate ?? DateTime.now(),
        active: value.active,
        version: state.commission.version + 1,
      );
      emit(
        _next(
          event: event,
          commission: next,
          commissionHistory: [...state.commissionHistory, state.commission],
          status: EventStatus.done,
        ),
      );
    });
    on<SettlementConfigurationSaved>((event, emit) {
      final value = event.configuration;
      if (value.weekday < 1 ||
          value.weekday > 7 ||
          value.graceDays < 0 ||
          value.maximumOutstandingPaise < 0 ||
          value.rideBlockThresholdPaise < 0) {
        emit(_next(event: event, error: 'invalidSettlement'));
        return;
      }
      emit(_next(event: event, settlement: value, status: EventStatus.done));
    });
  }

  FinanceConfigurationState _next({
    FinanceConfigurationEvent? event,
    PricingMasterConfiguration? pricing,
    WaitingChargeConfiguration? waiting,
    List<CouponConfiguration>? coupons,
    List<CancellationChargeConfiguration>? cancellationCharges,
    CommissionConfiguration? commission,
    List<CommissionConfiguration>? commissionHistory,
    SettlementConfiguration? settlement,
    String? error,
    EventStatus status = EventStatus.none,
  }) => FinanceConfigurationState(
    pricing: pricing ?? state.pricing,
    waiting: waiting ?? state.waiting,
    coupons: List.unmodifiable(coupons ?? state.coupons),
    cancellationCharges: List.unmodifiable(
      cancellationCharges ?? state.cancellationCharges,
    ),
    commission: commission ?? state.commission,
    commissionHistory: List.unmodifiable(
      commissionHistory ?? state.commissionHistory,
    ),
    settlement: settlement ?? state.settlement,
    error: error,
    lastEvent: event,
    eventStatus: status,
  );
}
