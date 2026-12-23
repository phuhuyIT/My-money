import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/utils/cycle_date_utils.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

class AppSettings {
  const AppSettings({
    this.localeCode,
    this.themeMode = ThemeMode.system,
    this.monthStartDay = 1,
  });

  /// `null` follows system locale (with EN/VI fallback), `'en'` or `'vi'` overrides it.
  final String? localeCode;
  final ThemeMode themeMode;
  final int monthStartDay;

  Locale? get locale => localeCode != null ? Locale(localeCode!) : null;

  AppSettings copyWith({
    String? Function()? localeCode,
    ThemeMode? themeMode,
    int? monthStartDay,
  }) {
    return AppSettings(
      localeCode: localeCode != null ? localeCode() : this.localeCode,
      themeMode: themeMode ?? this.themeMode,
      monthStartDay: monthStartDay ?? this.monthStartDay,
    );
  }
}

class AppSettingsNotifier extends StateNotifier<AppSettings> {
  AppSettingsNotifier(this._prefs) : super(_load(_prefs));

  final SharedPreferences _prefs;

  static const _kLocaleKey = 'settings.locale';
  static const _kThemeModeKey = 'settings.theme_mode';
  static const _kMonthStartDayKey = 'settings.month_start_day';

  static AppSettings _load(SharedPreferences prefs) {
    final locale = prefs.getString(_kLocaleKey);
    final themeIndex = prefs.getInt(_kThemeModeKey);
    final rawStartDay = prefs.getInt(_kMonthStartDayKey) ?? 1;
    final themeMode = (themeIndex != null &&
            themeIndex >= 0 &&
            themeIndex < ThemeMode.values.length)
        ? ThemeMode.values[themeIndex]
        : ThemeMode.system;

    return AppSettings(
      localeCode: (locale == 'en' || locale == 'vi') ? locale : null,
      themeMode: themeMode,
      monthStartDay: CycleDateUtils.normalizeStartDay(rawStartDay),
    );
  }

  Future<void> setLocale(String? code) async {
    if (code == null) {
      await _prefs.remove(_kLocaleKey);
    } else {
      await _prefs.setString(_kLocaleKey, code);
    }
    state = state.copyWith(localeCode: () => code);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    await _prefs.setInt(_kThemeModeKey, mode.index);
    state = state.copyWith(themeMode: mode);
  }

  Future<void> setMonthStartDay(int day) async {
    final normalized = CycleDateUtils.normalizeStartDay(day);
    await _prefs.setInt(_kMonthStartDayKey, normalized);
    state = state.copyWith(monthStartDay: normalized);
  }
}

final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return AppSettingsNotifier(prefs);
});
