import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_theme_type.dart';

class ThemePreferences {
  const ThemePreferences(this._preferences);

  static const key = 'appearance.theme';
  static const _keys = {
    AppThemeType.neonLime: 'neon-lime',
    AppThemeType.electricBlue: 'electric-blue',
    AppThemeType.cyberPurple: 'cyber-purple',
    AppThemeType.carbonWhite: 'carbon-white',
  };

  final SharedPreferences _preferences;

  AppThemeType read() {
    final value = _preferences.get(key);
    for (final entry in _keys.entries) {
      if (entry.value == value) return entry.key;
    }
    return AppThemeType.neonLime;
  }

  Future<void> write(AppThemeType theme) async {
    if (!await _preferences.setString(key, _keys[theme]!)) {
      throw StateError('Theme preference could not be saved.');
    }
  }
}
