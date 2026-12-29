import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/api_list_bloc.dart';
import 'package:karrgo_admin_f/features/administration/domain/backend_master.dart';
import 'package:karrgo_admin_f/features/administration/domain/master_repository.dart';

sealed class BackendLanguagesEvent extends RBlocEvent {
  const BackendLanguagesEvent();
}

class BackendLanguagesLoaded extends BackendLanguagesEvent {
  const BackendLanguagesLoaded();
}

class BackendTranslationSaved extends BackendLanguagesEvent {
  const BackendTranslationSaved(this.translation, this.version);
  final BackendTranslation translation;
  final String version;
}

class BackendLanguagesBloc
    extends ApiListBloc<BackendLanguagesEvent, BackendTranslation> {
  BackendLanguagesBloc(MasterRepository repository) {
    on<BackendLanguagesLoaded>(
      (event, emit) => load(emit, repository.languages),
    );
    on<BackendTranslationSaved>(
      (event, emit) => load(
        emit,
        repository.languages,
        write: () =>
            repository.saveTranslation(event.translation, event.version),
      ),
    );
  }
}
