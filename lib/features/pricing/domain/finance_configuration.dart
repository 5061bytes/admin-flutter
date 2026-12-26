enum DiscountKind { fixed, percentage }

enum CancellationParty { passenger, driver }

class PricingMasterConfiguration {
  const PricingMasterConfiguration({
    this.baseFarePaise = 0,
    this.includedDistanceMeters = 0,
    this.additionalKmPaise = 0,
    this.minimumFarePaise = 0,
    this.additionalChargePaise = 0,
    this.vehicleCode = '',
    this.serviceAreaCode = '',
    this.active = true,
  });

  final int baseFarePaise;
  final int includedDistanceMeters;
  final int additionalKmPaise;
  final int minimumFarePaise;
  final int additionalChargePaise;
  final String vehicleCode;
  final String serviceAreaCode;
  final bool active;
}

class WaitingChargeConfiguration {
  const WaitingChargeConfiguration({
    this.freeSeconds = 0,
    this.chargePaise = 0,
    this.intervalSeconds = 60,
    this.vehicleCode = '',
    this.maximumPaise,
    this.active = true,
  });

  final int freeSeconds;
  final int chargePaise;
  final int intervalSeconds;
  final String vehicleCode;
  final int? maximumPaise;
  final bool active;
}

class CouponConfiguration {
  const CouponConfiguration({
    required this.code,
    required this.name,
    required this.description,
    required this.discountKind,
    required this.discountValue,
    this.maximumDiscountPaise,
    this.minimumFarePaise,
    required this.validFrom,
    required this.validUntil,
    this.usageLimit,
    this.perUserLimit,
    this.active = true,
  });

  final String code;
  final String name;
  final String description;
  final DiscountKind discountKind;

  /// Paise for fixed discounts, basis points for percentage discounts.
  final int discountValue;
  final int? maximumDiscountPaise;
  final int? minimumFarePaise;
  final DateTime validFrom;
  final DateTime validUntil;
  final int? usageLimit;
  final int? perUserLimit;
  final bool active;
}

class CancellationChargeConfiguration {
  const CancellationChargeConfiguration({
    required this.party,
    required this.chargePaise,
    required this.conditions,
    required this.rideStatus,
    required this.freeDurationSeconds,
    this.active = true,
  });

  final CancellationParty party;
  final int chargePaise;
  final String conditions;
  final String rideStatus;
  final int freeDurationSeconds;
  final bool active;
}

class CommissionConfiguration {
  const CommissionConfiguration({
    this.initialPeriodDays = 30,
    this.initialFixedPaise = 1000,
    this.regularBasisPoints = 1500,
    this.effectiveDate,
    this.active = true,
    this.version = 1,
  });

  final int initialPeriodDays;
  final int initialFixedPaise;
  final int regularBasisPoints;
  final DateTime? effectiveDate;
  final bool active;
  final int version;
}

class SettlementConfiguration {
  const SettlementConfiguration({
    this.weekday = DateTime.friday,
    this.graceDays = 2,
    this.maximumOutstandingPaise = 0,
    this.automaticRideBlock = false,
    this.rideBlockThresholdPaise = 0,
  });

  final int weekday;
  final int graceDays;
  final int maximumOutstandingPaise;
  final bool automaticRideBlock;
  final int rideBlockThresholdPaise;
}
