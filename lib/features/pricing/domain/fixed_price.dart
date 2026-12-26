typedef Fare = ({int mini, int suv});

class PriceRecord {
  const PriceRecord(
    this.id,
    this.route,
    this.fare, {
    this.active = true,
    this.baseIndex,
    this.vehicleCode = '',
    this.startLatitude,
    this.startLongitude,
    this.endLatitude,
    this.endLongitude,
  });

  final String id, route, vehicleCode;
  final Fare fare;
  final bool active;
  final int? baseIndex;
  final double? startLatitude, startLongitude, endLatitude, endLongitude;

  PriceRecord withActive(bool value) => PriceRecord(
    id,
    route,
    fare,
    active: value,
    baseIndex: baseIndex,
    vehicleCode: vehicleCode,
    startLatitude: startLatitude,
    startLongitude: startLongitude,
    endLatitude: endLatitude,
    endLongitude: endLongitude,
  );
}
