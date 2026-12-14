import 'package:flutter/widgets.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppLanguage {
  const AppLanguage(this.code, this.name);
  final String code;
  final String name;
  Locale get locale => Locale(code);
  static const all = <AppLanguage>[
    AppLanguage('en', 'English'),
    AppLanguage('bg', 'Български'),
    AppLanguage('cs', 'Čeština'),
    AppLanguage('da', 'Dansk'),
    AppLanguage('de', 'Deutsch'),
    AppLanguage('el', 'Ελληνικά'),
    AppLanguage('es', 'Español'),
    AppLanguage('et', 'Eesti'),
    AppLanguage('fi', 'Suomi'),
    AppLanguage('fr', 'Français'),
    AppLanguage('ga', 'Gaeilge'),
    AppLanguage('hr', 'Hrvatski'),
    AppLanguage('hu', 'Magyar'),
    AppLanguage('it', 'Italiano'),
    AppLanguage('lt', 'Lietuvių'),
    AppLanguage('lv', 'Latviešu'),
    AppLanguage('mt', 'Malti'),
    AppLanguage('nl', 'Nederlands'),
    AppLanguage('pl', 'Polski'),
    AppLanguage('pt', 'Português'),
    AppLanguage('ro', 'Română'),
    AppLanguage('sk', 'Slovenčina'),
    AppLanguage('sl', 'Slovenščina'),
    AppLanguage('sv', 'Svenska'),
  ];
  static AppLanguage byCode(String? code) => all.firstWhere(
    (language) => language.code == code,
    orElse: () => all.first,
  );
}

class LocaleState extends Equatable {
  const LocaleState(this.language);
  final AppLanguage language;
  Locale get locale => language.locale;
  @override
  List<Object?> get props => [language.code];
}

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit(this._preferences) : super(LocaleState(AppLanguage.all.first));
  final SharedPreferences _preferences;
  static const _key = 'app_language_code';
  void load() =>
      emit(LocaleState(AppLanguage.byCode(_preferences.getString(_key))));
  Future<void> setLanguage(AppLanguage language) async {
    await _preferences.setString(_key, language.code);
    emit(LocaleState(language));
  }
}
