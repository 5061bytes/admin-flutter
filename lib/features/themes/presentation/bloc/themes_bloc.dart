import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karrgo_admin_f/core/wrappers/r_bloc/r_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:karrgo_admin_f/core/enum/ui/event_status.dart';
import 'package:karrgo_admin_f/features/themes/presentation/bloc/themes_event.dart';
import 'package:karrgo_admin_f/features/themes/presentation/bloc/themes_state.dart';

class ThemesBloc extends RBloc<ThemesEvent, ThemesState> {
  ThemesBloc(this.store)
    : super(
        ThemesState(
          riderTheme: (store.getInt('rider') ?? 0).clamp(0, 2),
          driverTheme: (store.getInt('driver') ?? 2).clamp(0, 2),
        ),
      ) {
    on<TargetChanged>(
      (e, emit) => emit(state.select(e.driver, e.driver ? 0 : 1, e)),
    );
    on<ThemeSelected>(
      (e, emit) => emit(state.select(state.driver, e.choice, e)),
    );
    on<ThemeApplied>(_apply);
  }
  final SharedPreferences store;
  Future<void> _apply(ThemeApplied event, Emitter<ThemesState> emit) async {
    final s = state;
    if (s.active == s.selected) return;
    try {
      if (!await store.setInt(s.target, s.selected)) throw Exception();
      emit(
        ThemesState(
          driver: state.driver,
          selected: state.selected,
          riderTheme: s.driver ? state.riderTheme : s.selected,
          driverTheme: s.driver ? s.selected : state.driverTheme,
          lastEvent: event,
          eventStatus: EventStatus.done,
        ),
      );
    } on Exception {
      emit(
        ThemesState(
          driver: state.driver,
          selected: state.selected,
          riderTheme: state.riderTheme,
          driverTheme: state.driverTheme,
          lastEvent: event,
          eventStatus: EventStatus.error,
        ),
      );
    }
  }
}
