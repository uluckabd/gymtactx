import 'package:flutter/material.dart';
import '../theme/app_theme_palette.dart';

class AppColors {
  const AppColors();

  final Color neonGreen = const Color(0xFFDFFF00);
  final Color backgroundBlack = const Color(0xFF090909);
  final Color primaryText = const Color(0xFFFFFFFF);
  final Color secondaryText = const Color(0xFFA1A1AA);
  final Color inputBorder = const Color(0xFF555555);
  final Color disabledButton = const Color(0xFF454545);
  final Color errorRed = const Color(0xFFFF5252);
  // Neon Lime Theme

  static const neonLimePalette = AppThemePalette(
    brightness: Brightness.dark,
    primary: Color(0xFFDFFF00),
    secondary: Color(0xFF9ACC00),
    background: Color(0xFF090909),
    surface: Color(0xFF181C10),
    primaryText: Color(0xFFFFFFFF),
    secondaryText: Color(0xFFA1A1AA),
    border: Color(0xFF393E2A),
    onPrimary: Color(0xFF090909),
    disabled: Color(0xFF454545),
    error: Color(0xFFFF5252),
  );

  // Electric Blue Theme

  static const electricBluePalette = AppThemePalette(
    brightness: Brightness.dark,
    primary: Color(0xFF2F80FF),
    secondary: Color(0xFF63B3FF),
    background: Color(0xFF07111F),
    surface: Color(0xFF0E1B2E),
    primaryText: Color(0xFFF5F9FF),
    secondaryText: Color(0xFFA0B2CC),
    border: Color(0xFF263D59),
    onPrimary: Color(0xFF07111F),
    disabled: Color(0xFF344358),
    error: Color(0xFFFF5252),
  );

  // Cyber Purple Theme

  static const cyberPurplePalette = AppThemePalette(
    brightness: Brightness.dark,
    primary: Color(0xFF9B5CFF),
    secondary: Color(0xFFC084FF),
    background: Color(0xFF120A1F),
    surface: Color(0xFF1C1330),
    primaryText: Color(0xFFF8F4FF),
    secondaryText: Color(0xFFB8A9CF),
    border: Color(0xFF3A2957),
    onPrimary: Color(0xFF120A1F),
    disabled: Color(0xFF413552),
    error: Color(0xFFFF5252),
  );

  // Carbon White Theme

  static const carbonWhitePalette = AppThemePalette(
    brightness: Brightness.light,
    primary: Color(0xFF1F1F1F),
    secondary: Color(0xFF555555),
    background: Color(0xFFFFFFFF),
    surface: Color(0xFFF5F5F5),
    primaryText: Color(0xFF111111),
    secondaryText: Color(0xFF666666),
    border: Color(0xFFD4D4D8),
    onPrimary: Color(0xFFFFFFFF),
    disabled: Color(0xFFDDDDDD),
    error: Color(0xFFDC2626),
  );
}
