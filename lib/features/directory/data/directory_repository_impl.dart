import 'package:karrgo_admin_f/core/lan/lan_keys.dart';
import 'package:karrgo_admin_f/features/directory/domain/backend_directory.dart';
import 'package:karrgo_admin_f/features/directory/domain/directory_repository.dart';
import 'package:karrgo_admin_f/features/directory/data/directory_data_source.dart';
import 'package:karrgo_admin_f/network/api_failure.dart';
import 'package:karrgo_admin_f/network/url/urls.dart';

class DirectoryRepositoryImpl implements DirectoryRepository {
  const DirectoryRepositoryImpl(this._source);
  final DirectoryDataSource _source;
  @override
  Future<List<PendingDriver>> pendingDrivers() => _source.pendingDrivers();
  @override
  Future<PendingDriver> reviewKyc(
    String id,
    KycDecision decision,
    String reason,
  ) {
    if (!Urls.validId(id) ||
        (decision != KycDecision.approved && reason.trim().isEmpty)) {
      throw const ApiFailure(messageKey: LanKeys.reasonRequired);
    }
    return _source.reviewKyc(id, decision, reason.trim());
  }

  @override
  Future<List<RideRating>> ratings(String rideId) {
    if (!Urls.validId(rideId)) {
      throw const ApiFailure(messageKey: LanKeys.apiInvalidRideId);
    }
    return _source.ratings(rideId);
  }
}
