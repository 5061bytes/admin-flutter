import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:karrgo_core/core/enum/lan.dart' show Lan;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:karrgo_admin_f/core/lan/app_strings.dart';
import 'package:karrgo_admin_f/core/ui/style.dart';

class AppState {
  const AppState({
    required this.lan,
    required this.theme,
    required this.strings,
    this.darkBackground = false,
  });

  final Lan lan;
  final ThemeData theme;
  final AppStrings strings;
  final bool darkBackground;

  AppState copyWith({
    Lan? lan,
    ThemeData? theme,
    AppStrings? strings,
    bool? darkBackground,
  }) => AppState(
    lan: lan ?? this.lan,
    theme: theme ?? this.theme,
    strings: strings ?? this.strings,
    darkBackground: darkBackground ?? this.darkBackground,
  );
}

class AppCubit extends Cubit<AppState> {
  AppCubit({
    Lan initialLan = Lan.en,
    ThemeData? initialTheme,
    Map<String, String>? languageMap,
    SharedPreferences? preferences,
  }) : super(
         AppState(
           lan: initialLan,
           theme: initialTheme ?? consoleTheme,
           strings: AppStrings.initialize(
             lan: initialLan,
             languageMap: languageMap,
           ),
         ),
       ) {
    _preferences = preferences;
    _languageOverrides = {
      if (languageMap != null) initialLan: Map.of(languageMap),
    };
  }

  late final SharedPreferences? _preferences;
  late final Map<Lan, Map<String, String>> _languageOverrides;

  void setLanguage(Lan lan, {Map<String, String>? languageMap}) {
    if (languageMap != null) _languageOverrides[lan] = Map.of(languageMap);
    final strings = AppStrings.initialize(
      lan: lan,
      languageMap: _languageOverrides[lan],
    );
    emit(state.copyWith(lan: lan, strings: strings));
    _preferences?.setString('admin-language', lan.name);
  }

  void setTheme(ThemeData theme) => emit(state.copyWith(theme: theme));
  void setBackground(bool dark) => emit(state.copyWith(darkBackground: dark));
}

extension AdminLanguage on BuildContext {
  AppStrings get strings => watch<AppCubit>().state.strings;
  bool get darkBackground => watch<AppCubit>().state.darkBackground;
}
