import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/api_list_bloc.dart';
import 'package:karrgo_admin_f/features/directory/domain/backend_directory.dart';
import 'package:karrgo_admin_f/features/directory/domain/directory_repository.dart';

sealed class KycEvent extends RBlocEvent {
  const KycEvent();
}

class KycLoaded extends KycEvent {
  const KycLoaded();
}

class KycReviewed extends KycEvent {
  const KycReviewed(this.id, this.decision, this.reason);
  final String id, reason;
  final KycDecision decision;
}

class KycBloc extends ApiListBloc<KycEvent, PendingDriver> {
  KycBloc(DirectoryRepository repository) {
    on<KycLoaded>((event, emit) => load(emit, repository.pendingDrivers));
    on<KycReviewed>(
      (event, emit) => load(
        emit,
        repository.pendingDrivers,
        write: () async {
          await repository.reviewKyc(event.id, event.decision, event.reason);
        },
      ),
    );
  }
}
