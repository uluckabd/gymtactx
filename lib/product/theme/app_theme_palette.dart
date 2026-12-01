import 'package:flutter/material.dart';

class AppThemePalette {
  const AppThemePalette({
    required this.brightness,
    required this.primary,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.primaryText,
    required this.secondaryText,
    required this.border,
    required this.onPrimary,
    required this.disabled,
    required this.error,
  });

  final Brightness brightness;

  final Color primary;
  final Color secondary;
  final Color background;
  final Color surface;

  final Color primaryText;
  final Color secondaryText;

  final Color border;
  final Color onPrimary;
  final Color disabled;
  final Color error;

  bool get isDark => brightness == Brightness.dark;
}
