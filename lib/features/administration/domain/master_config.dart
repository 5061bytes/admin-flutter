class SupportConfiguration {
  const SupportConfiguration({
    this.displayName = '',
    this.customerPhone = '',
    this.driverPhone = '',
    this.email = '',
    this.whatsApp = '',
    this.workingHours = '',
    this.active = true,
  });

  final String displayName;
  final String customerPhone;
  final String driverPhone;
  final String email;
  final String whatsApp;
  final String workingHours;
  final bool active;
}

class RideRequestConfiguration {
  const RideRequestConfiguration({
    this.timeoutSeconds = 15,
    this.active = true,
    this.updatedAt,
  });

  final int timeoutSeconds;
  final bool active;
  final DateTime? updatedAt;
}

enum ServiceBoundaryType { circle, polygon }

class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);
  final double latitude;
  final double longitude;
}

class ServiceAreaConfiguration {
  const ServiceAreaConfiguration({
    required this.id,
    required this.name,
    required this.code,
    required this.state,
    required this.country,
    required this.boundaryType,
    this.center,
    this.radiusKm,
    this.polygon = const [],
    this.vehicleCodes = const [],
    this.active = true,
  });

  final String id;
  final String name;
  final String code;
  final String state;
  final String country;
  final ServiceBoundaryType boundaryType;
  final GeoPoint? center;
  final double? radiusKm;
  final List<GeoPoint> polygon;
  final List<String> vehicleCodes;
  final bool active;
}
