import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karrgo_admin_f/core/lan/lan_keys.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc.dart';

import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/features/session/data/auth_repository.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_event.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_state.dart';

class SessionBloc extends RBloc<SessionEvent, SessionState> {
  SessionBloc(this.auth) : super(const SessionState()) {
    on<SessionCheckRequested>(_check);
    on<SignIn>(_signIn);
    on<SignOut>(_signOut);
    on<SessionExpired>(_signOut);
  }
  final AuthRepository auth;
  Timer? _timer;

  Future<void> _check(
    SessionCheckRequested event,
    Emitter<SessionState> emit,
  ) async {
    try {
      final user = await auth.restore();
      emit(
        SessionState(
          checking: false,
          authenticated: user != null,
          userName: user,
        ),
      );
    } on Exception {
      emit(const SessionState(checking: false));
    }
  }

  Future<void> _signIn(SignIn event, Emitter<SessionState> emit) async {
    if (state.authenticated || state.eventStatus == EventStatus.processing) {
      return;
    }
    // Never retain a credential-bearing event in the session state.
    emit(
      const SessionState(checking: false, eventStatus: EventStatus.processing),
    );
    try {
      final lifetime = await auth.login(event.email.trim(), event.password);
      if (isClosed) return;
      if (lifetime != null) {
        _timer = Timer(lifetime, () => add(const SessionExpired()));
      }
      emit(
        SessionState(
          checking: false,
          authenticated: true,
          userName: auth.userName,
          eventStatus: EventStatus.done,
        ),
      );
    } on Exception catch (error) {
      emit(
        SessionState(
          checking: false,
          error: error is AuthError
              ? error.messageKey
              : LanKeys.serviceUnavailable,
          eventStatus: EventStatus.error,
        ),
      );
    }
  }

  Future<void> _signOut(SessionEvent event, Emitter<SessionState> emit) async {
    _timer?.cancel();
    emit(
      SessionState(
        checking: false,
        lastEvent: event,
        eventStatus: EventStatus.done,
        error: event is SessionExpired ? LanKeys.expired : null,
      ),
    );
    await auth.logout();
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
