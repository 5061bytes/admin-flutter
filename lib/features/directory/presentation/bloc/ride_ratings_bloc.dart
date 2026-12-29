import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/api_list_bloc.dart';
import 'package:karrgo_admin_f/features/directory/domain/backend_directory.dart';
import 'package:karrgo_admin_f/features/directory/domain/directory_repository.dart';

sealed class RideRatingsEvent extends RBlocEvent {
  const RideRatingsEvent();
}

class RideRatingsLoaded extends RideRatingsEvent {
  const RideRatingsLoaded(this.rideId);
  final String rideId;
}

class RideRatingsBloc extends ApiListBloc<RideRatingsEvent, RideRating> {
  RideRatingsBloc(DirectoryRepository repository) {
    on<RideRatingsLoaded>(
      (event, emit) => load(
        emit,
        () => repository.ratings(event.rideId.trim()),
        clear: true,
      ),
    );
  }
}
