import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../constants/app_colors.dart';
import 'app_semantic_colors.dart';
import 'app_theme_palette.dart';
import 'app_theme_type.dart';

class AppTheme {
  const AppTheme._();

  static AppThemePalette getPalette(AppThemeType type) {
    switch (type) {
      case AppThemeType.neonLime:
        return AppColors.neonLimePalette;

      case AppThemeType.electricBlue:
        return AppColors.electricBluePalette;

      case AppThemeType.cyberPurple:
        return AppColors.cyberPurplePalette;

      case AppThemeType.carbonWhite:
        return AppColors.carbonWhitePalette;
    }
  }

  static ThemeData getTheme(AppThemeType type) {
    final palette = getPalette(type);

    final baseTheme = palette.isDark
        ? ThemeData.dark(useMaterial3: true)
        : ThemeData.light(useMaterial3: true);

    return baseTheme.copyWith(
      colorScheme: _buildColorScheme(palette),
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      cardColor: palette.surface,
      disabledColor: palette.disabled,
      dividerColor: palette.border,
      textTheme: _buildTextTheme(baseTheme, palette),
      appBarTheme: _buildAppBarTheme(palette),
      cardTheme: _buildCardTheme(palette),
      inputDecorationTheme: _buildInputTheme(palette, baseTheme.controlOutline),
      elevatedButtonTheme: _buildElevatedButtonTheme(palette),
      outlinedButtonTheme: _buildOutlinedButtonTheme(palette),
      textButtonTheme: _buildTextButtonTheme(palette),
      bottomNavigationBarTheme: _buildNavigationTheme(palette),
      bottomSheetTheme: _buildBottomSheetTheme(palette),
      dialogTheme: _buildDialogTheme(palette),
      progressIndicatorTheme: _buildProgressTheme(palette),
      iconTheme: IconThemeData(color: palette.primary),
      dividerTheme: DividerThemeData(color: palette.border, thickness: 1),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.primary,
        foregroundColor: palette.onPrimary,
      ),
    );
  }

  // Genel renk şeması

  static ColorScheme _buildColorScheme(AppThemePalette palette) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: palette.brightness,
    );

    return baseScheme.copyWith(
      primary: palette.primary,
      onPrimary: palette.onPrimary,
      secondary: palette.secondary,
      surface: palette.surface,
      onSurface: palette.primaryText,
      onSurfaceVariant: palette.secondaryText,
      outline: palette.border,
      error: palette.error,
      onError: palette.isDark ? palette.onPrimary : null,
    );
  }

  // Metin teması

  static TextTheme _buildTextTheme(
    ThemeData baseTheme,
    AppThemePalette palette,
  ) {
    final textTheme = baseTheme.textTheme.apply(
      bodyColor: palette.primaryText,
      displayColor: palette.primaryText,
    );

    return textTheme.copyWith(
      headlineLarge: textTheme.headlineLarge?.copyWith(
        color: palette.primary,
        fontWeight: FontWeight.bold,
      ),
      headlineMedium: textTheme.headlineMedium?.copyWith(
        color: palette.primary,
        fontWeight: FontWeight.bold,
      ),
      headlineSmall: textTheme.headlineSmall?.copyWith(
        color: palette.primary,
        fontWeight: FontWeight.bold,
      ),
      titleLarge: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      titleMedium: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      bodyMedium: textTheme.bodyMedium?.copyWith(color: palette.secondaryText),
      bodySmall: textTheme.bodySmall?.copyWith(color: palette.secondaryText),
    );
  }

  // AppBar teması

  static AppBarTheme _buildAppBarTheme(AppThemePalette palette) {
    return AppBarTheme(
      backgroundColor: palette.background,
      foregroundColor: palette.primary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      systemOverlayStyle: palette.isDark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    );
  }

  // Kart teması

  static CardThemeData _buildCardTheme(AppThemePalette palette) {
    return CardThemeData(
      color: palette.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: palette.border),
      ),
    );
  }

  // TextField teması

  static InputDecorationTheme _buildInputTheme(
    AppThemePalette palette,
    Color controlOutline,
  ) {
    return InputDecorationTheme(
      filled: true,
      fillColor: palette.surface,
      hintStyle: TextStyle(color: palette.secondaryText),
      labelStyle: TextStyle(color: palette.secondaryText),
      prefixIconColor: palette.secondaryText,
      suffixIconColor: palette.secondaryText,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: _buildInputBorder(palette.border),
      enabledBorder: _buildInputBorder(controlOutline),
      focusedBorder: _buildInputBorder(palette.primary, width: 1.5),
      errorBorder: _buildInputBorder(palette.error),
      focusedErrorBorder: _buildInputBorder(palette.error, width: 1.5),
    );
  }

  static OutlineInputBorder _buildInputBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  // ElevatedButton teması

  static ElevatedButtonThemeData _buildElevatedButtonTheme(
    AppThemePalette palette,
  ) {
    return ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: palette.onPrimary,
        disabledBackgroundColor: palette.disabled,
        disabledForegroundColor: palette.secondaryText,
        elevation: 0,
        minimumSize: const Size(0, 48),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  // OutlinedButton teması

  static OutlinedButtonThemeData _buildOutlinedButtonTheme(
    AppThemePalette palette,
  ) {
    return OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.primary,
        side: BorderSide(color: palette.primary),
        shape: const StadiumBorder(),
      ),
    );
  }

  // TextButton teması

  static TextButtonThemeData _buildTextButtonTheme(AppThemePalette palette) {
    return TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: palette.primary,
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  // Navigasyon çubuğu teması

  static BottomNavigationBarThemeData _buildNavigationTheme(
    AppThemePalette palette,
  ) {
    return BottomNavigationBarThemeData(
      backgroundColor: palette.background,
      selectedItemColor: palette.primary,
      unselectedItemColor: palette.secondaryText,
      type: BottomNavigationBarType.fixed,
      elevation: 0,
    );
  }

  // BottomSheet teması

  static BottomSheetThemeData _buildBottomSheetTheme(AppThemePalette palette) {
    return BottomSheetThemeData(
      backgroundColor: palette.surface,
      modalBackgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    );
  }

  // Dialog teması

  static DialogThemeData _buildDialogTheme(AppThemePalette palette) {
    return DialogThemeData(
      backgroundColor: palette.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      titleTextStyle: TextStyle(
        color: palette.primaryText,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
      contentTextStyle: TextStyle(color: palette.secondaryText, fontSize: 14),
    );
  }

  // İlerleme göstergesi teması

  static ProgressIndicatorThemeData _buildProgressTheme(
    AppThemePalette palette,
  ) {
    return ProgressIndicatorThemeData(
      color: palette.primary,
      linearTrackColor: palette.border,
      circularTrackColor: palette.border,
    );
  }
}
