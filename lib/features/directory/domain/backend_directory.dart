enum KycDecision { approved, rejected, blocked }

class PendingDriver {
  const PendingDriver({
    required this.id,
    required this.userId,
    required this.status,
    required this.vehicleNumber,
    required this.vehicleModel,
    required this.vehicleCategory,
    required this.licenseNumber,
    this.photoUrl,
    this.licenseDocUrl,
    this.rcBookDocUrl,
  });
  final String id,
      userId,
      status,
      vehicleNumber,
      vehicleModel,
      vehicleCategory,
      licenseNumber;
  final String? photoUrl, licenseDocUrl, rcBookDocUrl;
}

class RideRating {
  const RideRating({
    required this.id,
    required this.rideId,
    required this.ratingBy,
    required this.ratingTo,
    required this.rating,
    required this.remarks,
    required this.createdAt,
  });
  final String id, rideId, ratingBy, ratingTo, remarks;
  final int rating;
  final DateTime createdAt;
}
