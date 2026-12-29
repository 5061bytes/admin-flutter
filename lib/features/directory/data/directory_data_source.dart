import 'package:karrgo_admin_f/features/directory/domain/backend_directory.dart';

abstract interface class DirectoryDataSource {
  Future<List<PendingDriver>> pendingDrivers();
  Future<PendingDriver> reviewKyc(
    String id,
    KycDecision decision,
    String reason,
  );
  Future<List<RideRating>> ratings(String rideId);
}
