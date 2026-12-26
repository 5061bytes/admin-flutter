import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_event.dart';

sealed class ThemesEvent extends RBlocEvent {
  const ThemesEvent();
}

final class TargetChanged extends ThemesEvent {
  const TargetChanged(this.driver);
  final bool driver;
}

final class ThemeSelected extends ThemesEvent {
  const ThemeSelected(this.choice);
  final int choice;
}

final class ThemeApplied extends ThemesEvent {
  const ThemeApplied();
}
