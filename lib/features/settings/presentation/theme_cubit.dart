import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppThemeMode { light, dark }

final class ThemeState extends Equatable {
  const ThemeState(this.mode);
  final AppThemeMode mode;
  ThemeMode get themeMode =>
      mode == AppThemeMode.light ? ThemeMode.light : ThemeMode.dark;
  @override
  List<Object?> get props => [mode];
}

final class ThemeCubit extends Cubit<ThemeState> {
  ThemeCubit(this._preferences) : super(const ThemeState(AppThemeMode.dark));
  final SharedPreferences _preferences;
  static const _key = 'theme_mode';

  void load() {
    final value = _preferences.getString(_key);
    final mode =
        AppThemeMode.values.where((item) => item.name == value).firstOrNull ??
        AppThemeMode.dark;
    emit(ThemeState(mode));
  }

  Future<void> setMode(AppThemeMode mode) async {
    await _preferences.setString(_key, mode.name);
    emit(ThemeState(mode));
  }
}
