import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_state.dart';

const _kThemeKey = 'theme_mode';
const _kFontKey = 'font_scale';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(SharedPreferences prefs)
      : _prefs = prefs,
        super(SettingsState(
          themeMode: _loadTheme(prefs),
          fontScale: _loadFontScale(prefs),
        ));

  final SharedPreferences _prefs;

  void setThemeMode(ThemeMode mode) {
    _prefs.setString(_kThemeKey, mode.name);
    emit(state.copyWith(themeMode: mode));
  }

  void setFontScale(FontScale scale) {
    _prefs.setString(_kFontKey, scale.name);
    emit(state.copyWith(fontScale: scale));
  }

  static ThemeMode _loadTheme(SharedPreferences prefs) {
    final saved = prefs.getString(_kThemeKey);
    return ThemeMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => ThemeMode.system,
    );
  }

  static FontScale _loadFontScale(SharedPreferences prefs) {
    final saved = prefs.getString(_kFontKey);
    return FontScale.values.firstWhere(
      (s) => s.name == saved,
      orElse: () => FontScale.normal,
    );
  }
}
