import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karrgo_admin_f/core/lan/lan_keys.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc.dart';

import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/features/session/domain/auth_repository.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_event.dart';
import 'package:karrgo_admin_f/features/session/presentation/bloc/session_state.dart';

class SessionBloc extends RBloc<SessionEvent, SessionState> {
  SessionBloc(this.auth) : super(const SessionState()) {
    on<SessionCheckRequested>(_check);
    on<SignIn>(_signIn);
    on<SignOut>(_signOut);
    on<SessionExpired>(_signOut);
    on<SessionRefreshRequested>((event, emit) async {
      if (!state.authenticated) return;
      try {
        await auth.refresh();
      } catch (_) {
        if (!isClosed) add(const SessionExpired());
      }
    });
    on<SessionLifetimeChanged>((event, emit) {
      if (!state.authenticated) return;
      if (event.lifetime == null) {
        add(const SessionExpired());
      } else {
        _scheduleRefresh(event.lifetime!);
      }
    });
    _subscription = auth.sessionChanges.listen((lifetime) {
      if (!isClosed) add(SessionLifetimeChanged(lifetime));
    });
  }
  final AuthRepository auth;
  Timer? _timer;
  late final StreamSubscription<Duration?> _subscription;
  int _generation = 0;

  void _scheduleRefresh(Duration lifetime) {
    _timer?.cancel();
    // Refresh just before expiry; short-lived test/server tokens use half-life.
    final delay = lifetime.inSeconds > 60
        ? lifetime - const Duration(seconds: 30)
        : Duration(milliseconds: lifetime.inMilliseconds ~/ 2);
    _timer = Timer(delay, () => add(const SessionRefreshRequested()));
  }

  Future<void> _check(
    SessionCheckRequested event,
    Emitter<SessionState> emit,
  ) async {
    try {
      final user = await auth.restore();
      if (user != null && auth.sessionLifetime != null) {
        _scheduleRefresh(auth.sessionLifetime!);
      }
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
      final generation = _generation;
      final lifetime = await auth.login(event.email.trim(), event.password);
      if (isClosed || generation != _generation) return;
      if (lifetime != null) {
        _scheduleRefresh(lifetime);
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
    _generation++;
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
    _subscription.cancel();
    return super.close();
  }
}
