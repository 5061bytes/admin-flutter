import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_state.dart';

abstract class RBloc<E extends RBlocEvent, S extends RBlocState<E>>
    extends Bloc<E, S> {
  RBloc(super.initialState);
}
