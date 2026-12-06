import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'app_theme_type.dart';

class ThemeController extends ChangeNotifier {
  AppThemeType _currentTheme = AppThemeType.neonLime;

  final Map<AppThemeType, ThemeData> _themeCache = {};

  AppThemeType get currentTheme => _currentTheme;

  ThemeData get themeData {
    return _themeCache.putIfAbsent(
      _currentTheme,
      () => AppTheme.getTheme(_currentTheme),
    );
  }

  bool get isDarkMode => AppTheme.getPalette(_currentTheme).isDark;

  void changeTheme(AppThemeType theme) {
    if (_currentTheme == theme) return;

    _currentTheme = theme;

    notifyListeners();
  }

  @override
  void dispose() {
    _themeCache.clear();
    super.dispose();
  }
}
