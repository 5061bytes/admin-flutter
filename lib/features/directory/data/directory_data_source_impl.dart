import 'package:karrgo_core/http_util.dart';
import 'package:karrgo_admin_f/features/directory/domain/backend_directory.dart';
import 'package:karrgo_admin_f/features/directory/data/directory_data_source.dart';
import 'package:karrgo_admin_f/network/admin_api.dart';
import 'package:karrgo_admin_f/network/api_failure.dart';
import 'package:karrgo_admin_f/network/url/urls.dart';

class DirectoryDataSourceImpl implements DirectoryDataSource {
  const DirectoryDataSourceImpl(this._api);
  final AdminApi _api;
  PendingDriver _driver(Object? row) {
    if (row case {
      'id': String id,
      'userId': String userId,
      'status': String status,
    }) {
      if (!Urls.validId(id)) throw const ApiFailure();
      return PendingDriver(
        id: id,
        userId: userId,
        status: status,
        vehicleNumber: row['vehicleNumber'] as String? ?? '',
        vehicleModel: row['vehicleModel'] as String? ?? '',
        vehicleCategory: row['vehicleCategory'] as String? ?? '',
        licenseNumber: row['licenseNumber'] as String? ?? '',
        photoUrl: row['photoUrl'] as String?,
        licenseDocUrl: row['licenseDocUrl'] as String?,
        rcBookDocUrl: row['rcBookDocUrl'] as String?,
      );
    }
    throw const ApiFailure();
  }

  @override
  Future<List<PendingDriver>> pendingDrivers() async {
    final data = await _api.request(RequestType.get, Urls.pendingDrivers);
    if (data is! List) throw const ApiFailure();
    return List.unmodifiable(data.map(_driver));
  }

  @override
  Future<PendingDriver> reviewKyc(
    String id,
    KycDecision decision,
    String reason,
  ) async => _driver(
    await _api.request(
      RequestType.patch,
      Urls.driverKyc(id),
      body: {
        'status': decision.name.toUpperCase(),
        if (decision != KycDecision.approved) 'reason': reason,
      },
    ),
  );
  @override
  Future<List<RideRating>> ratings(String rideId) async {
    final data = await _api.request(RequestType.get, Urls.rideRatings(rideId));
    if (data is! List) throw const ApiFailure();
    return List.unmodifiable(
      data.map((row) {
        if (row case {
          'id': String id,
          'rideId': String ride,
          'ratingBy': String by,
          'ratingTo': String to,
          'rating': int rating,
          'createdAt': String created,
        }) {
          final date = DateTime.tryParse(created);
          if (date == null || rating < 1 || rating > 5 || ride != rideId) {
            throw const ApiFailure();
          }
          return RideRating(
            id: id,
            rideId: ride,
            ratingBy: by,
            ratingTo: to,
            rating: rating,
            remarks: row['remarks'] as String? ?? '',
            createdAt: date,
          );
        }
        throw const ApiFailure();
      }),
    );
  }
}
