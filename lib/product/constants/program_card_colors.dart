import 'package:flutter/material.dart';

class ProgramCardColors {
  const ProgramCardColors._();

  static const Color lime = Color(0xFFD5FF00);
  static const Color red = Color(0xFFFF656D);
  static const Color blue = Color(0xFF4AB5FF);
  static const Color purple = Color(0xFFBC91FF);
  static const Color orange = Color(0xFFFFAA45);
  static const Color turquoise = Color(0xFF30DBBB);
  static const Color yellow = Color(0xFFF9DA63);
  static const Color green = Color(0xFF8CE85D);
  static const Color coral = Color(0xFFFF8F50);
  static const Color pink = Color(0xFFFF6CA8);
  static const Color electricLime = Color(0xFFE1FF00);
  static const Color cyan = Color(0xFF64D8F4);

  static const List<Color> _palette = [
    red,
    blue,
    purple,
    orange,
    turquoise,
    yellow,
    green,
    coral,
    pink,
    electricLime,
    cyan,
  ];

  static const Map<String, Color> _categoryColors = {
    'chest': red,
    'back': blue,
    'shoulder': purple,
    'biceps': orange,
    'triceps': turquoise,
    'forearm': yellow,
    'leg': green,
    'core': coral,
    'cardio': pink,
    'explosive_power': electricLime,
    'mobility': cyan,
  };

  static const Map<String, Color> _programColors = {
    'dumbbell': lime,
    'bicepsflexed': orange,
    'chartnoaxescolumnincreasing': purple,
    'heartpulse': pink,
    'layers': blue,
  };

  // Hareket kategorisi rengi

  static Color forCategory(BuildContext context, String categoryId) {
    final color = _categoryColors[categoryId] ?? _dynamicColor(categoryId);

    return _adaptToTheme(context, color);
  }

  // Hazır antrenman programı rengi

  static Color forTemplate(
    BuildContext context, {
    required String id,
    required String iconKey,
  }) {
    final normalizedKey = iconKey.toLowerCase().replaceAll(
      RegExp(r'[^a-z0-9]'),
      '',
    );

    final isCustom = RegExp(r'^template_\d+$').hasMatch(id);

    final color = isCustom
        ? _dynamicColor(id)
        : _programColors[normalizedKey] ?? _dynamicColor(id);

    return _adaptToTheme(context, color);
  }

  // Sonradan eklenen kartlara sabit renk atama

  static Color _dynamicColor(String id) {
    int hash = 0;

    for (final value in id.codeUnits) {
      hash = (hash * 31 + value) & 0x7fffffff;
    }

    return _palette[hash % _palette.length];
  }

  // Açık ve koyu tema uyumluluğu

  static Color _adaptToTheme(BuildContext context, Color color) {
    if (Theme.of(context).brightness == Brightness.dark) {
      return color;
    }

    final hsl = HSLColor.fromColor(color);

    return hsl.withLightness(0.30).toColor();
  }

  // Kart arka planı

  static Color background(BuildContext context, Color accent) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Color.alphaBlend(
      accent.withValues(alpha: isDark ? 0.15 : 0.08),
      isDark ? theme.scaffoldBackgroundColor : theme.colorScheme.surface,
    );
  }

  // Kart kenarlığı

  static RoundedRectangleBorder shape(Color accent) {
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(color: accent.withValues(alpha: 0.30)),
    );
  }
}
