import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'app_theme_type.dart';

class ThemeController extends ChangeNotifier {
  ThemeController({
    AppThemeType initialTheme = AppThemeType.neonLime,
    Future<void> Function(AppThemeType)? persist,
  }) : _currentTheme = initialTheme,
       _persist = persist;

  AppThemeType _currentTheme;
  final Future<void> Function(AppThemeType)? _persist;
  Future<void> _pendingWrite = Future<void>.value();

  final Map<AppThemeType, ThemeData> _themeCache = {};

  AppThemeType get currentTheme => _currentTheme;

  ThemeData get themeData {
    return _themeCache.putIfAbsent(
      _currentTheme,
      () => AppTheme.getTheme(_currentTheme),
    );
  }

  bool get isDarkMode => AppTheme.getPalette(_currentTheme).isDark;

  Future<void> changeTheme(AppThemeType theme) {
    if (_currentTheme == theme) return _pendingWrite;

    _currentTheme = theme;
    final persist = _persist;
    if (persist != null) {
      _pendingWrite = _pendingWrite.then((_) async {
        try {
          await persist(theme);
        } catch (_) {
          debugPrint('Theme preference could not be saved.');
        }
      });
    }
    notifyListeners();
    return _pendingWrite;
  }

  @override
  void dispose() {
    _themeCache.clear();
    super.dispose();
  }
}
