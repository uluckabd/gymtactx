import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/product/theme/app_semantic_colors.dart';
import 'package:gymtactx/product/theme/app_theme.dart';
import 'package:gymtactx/product/theme/app_theme_type.dart';

void main() {
  for (final type in AppThemeType.values) {
    final theme = AppTheme.getTheme(type);
    final palette = AppTheme.getPalette(type);
    final scheme = theme.colorScheme;

    group(type.name, () {
      test('foreground colors contrast with their paired surfaces', () {
        expect(scheme.primary, palette.primary);
        expect(scheme.surface, palette.surface);
        expect(theme.scaffoldBackgroundColor, palette.background);
        expect(theme.appBarTheme.foregroundColor, palette.primary);
        expect(scheme.brightness, palette.brightness);
        expectContrast(scheme.onPrimary, scheme.primary, 4.5, 'onPrimary');
        expectContrast(
          scheme.onSecondary,
          scheme.secondary,
          4.5,
          'onSecondary',
        );
        expectContrast(scheme.onError, scheme.error, 4.5, 'onError');
        expectContrast(scheme.onSurface, scheme.surface, 4.5, 'onSurface');
        expectContrast(
          scheme.onSurfaceVariant,
          scheme.surface,
          4.5,
          'onSurfaceVariant',
        );
      });

      test('small status and error text remains legible', () {
        final roles = {
          'success': theme.successColor,
          'warning': theme.warningColor,
          'information': theme.infoColor,
          'error': theme.errorColor,
          'low occupancy': theme.lowOccupancyColor,
          'medium occupancy': theme.mediumOccupancyColor,
          'high occupancy': theme.highOccupancyColor,
          'improving performance': theme.improvingPerformanceColor,
          'declining performance': theme.decliningPerformanceColor,
          'stable performance': theme.stablePerformanceColor,
          'workout warning': theme.workoutWarningForeground,
        };

        for (final MapEntry(key: role, value: color) in roles.entries) {
          expectContrast(color, palette.background, 4.5, '$role on background');
          expectContrast(color, palette.surface, 4.5, '$role on surface');
        }

        for (final background in [palette.background, palette.surface]) {
          final timerFill = Color.alphaBlend(
            theme.workoutWarningDecoration.withValues(alpha: 0.07),
            background,
          );
          expectContrast(
            theme.workoutWarningForeground,
            timerFill,
            4.5,
            'rest countdown on warning fill',
          );
        }
        expect(theme.workoutWarningDecoration, Colors.orange);
        if (palette.isDark) {
          expect(theme.workoutWarningForeground, Colors.orange);
          expect(scheme.error, const Color(0xFFFF5252));
        }
      });

      test('input borders meet 3:1 without changing decorative borders', () {
        final inputBorder =
            theme.inputDecorationTheme.enabledBorder! as OutlineInputBorder;
        final cardShape = theme.cardTheme.shape! as RoundedRectangleBorder;

        expect(scheme.outline, palette.border);
        expect(cardShape.side.color, palette.border);
        expect(inputBorder.borderSide.color, theme.controlOutline);
        expectContrast(theme.controlOutline, palette.surface, 3, 'input fill');
        expectContrast(theme.controlOutline, palette.background, 3, 'scaffold');
      });
    });
  }
}

void expectContrast(Color foreground, Color background, double minimum, String role) {
  final first = foreground.computeLuminance();
  final second = background.computeLuminance();
  final ratio = (math.max(first, second) + 0.05) /
      (math.min(first, second) + 0.05);
  expect(ratio, greaterThanOrEqualTo(minimum), reason: role);
}
