import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc_state.dart';

import 'package:karrgo_admin_f/features/themes/presentation/bloc/themes_event.dart';

final class ThemesState extends RBlocState<ThemesEvent> {
  const ThemesState({
    this.driver = false,
    this.riderTheme = 0,
    this.driverTheme = 2,
    this.selected = 1,
    super.eventStatus,
    super.lastEvent,
  });
  final bool driver;
  final int riderTheme, driverTheme, selected;
  int get active => driver ? driverTheme : riderTheme;
  String get target => driver ? 'driver' : 'rider';
  ThemesState select(bool isDriver, int choice, ThemesEvent event) =>
      ThemesState(
        driver: isDriver,
        riderTheme: riderTheme,
        driverTheme: driverTheme,
        selected: choice,
        lastEvent: event,
      );
}
