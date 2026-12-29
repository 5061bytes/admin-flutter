import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';

sealed class SessionEvent extends RBlocEvent {
  const SessionEvent();
}

final class SessionCheckRequested extends SessionEvent {
  const SessionCheckRequested();
}

final class SignIn extends SessionEvent {
  const SignIn(this.email, this.password);
  final String email, password;
}

final class SignOut extends SessionEvent {
  const SignOut();
}

final class SessionExpired extends SessionEvent {
  const SessionExpired();
}

final class SessionRefreshRequested extends SessionEvent {
  const SessionRefreshRequested();
}

final class SessionLifetimeChanged extends SessionEvent {
  const SessionLifetimeChanged(this.lifetime);
  final Duration? lifetime;
}
