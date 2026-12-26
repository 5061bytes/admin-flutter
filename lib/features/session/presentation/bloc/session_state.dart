import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_state.dart';

import 'package:karrgo_admin_f/features/session/presentation/bloc/session_event.dart';

final class SessionState extends RBlocState<SessionEvent> {
  const SessionState({
    this.authenticated = false,
    this.checking = true,
    this.userName,
    this.error,
    super.eventStatus,
    super.lastEvent,
  });
  final bool authenticated;
  final bool checking;
  final String? userName;
  final String? error;
}
