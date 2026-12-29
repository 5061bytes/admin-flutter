import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/api_list_bloc.dart';
import 'package:karrgo_admin_f/features/administration/domain/backend_master.dart';
import 'package:karrgo_admin_f/features/administration/domain/master_repository.dart';

sealed class BackendControlsEvent extends RBlocEvent {
  const BackendControlsEvent();
}

class BackendControlsLoaded extends BackendControlsEvent {
  const BackendControlsLoaded();
}

class BackendControlSaved extends BackendControlsEvent {
  const BackendControlSaved(this.control);
  final BackendControl control;
}

class BackendControlsBloc
    extends ApiListBloc<BackendControlsEvent, BackendControl> {
  BackendControlsBloc(MasterRepository repository) {
    on<BackendControlsLoaded>((event, emit) => load(emit, repository.controls));
    on<BackendControlSaved>(
      (event, emit) => load(
        emit,
        repository.controls,
        write: () => repository.saveControl(event.control),
      ),
    );
  }
}
