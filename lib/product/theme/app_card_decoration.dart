import 'package:flutter/material.dart';

abstract final class AppCardDecoration {
  static BoxDecoration outlined(ColorScheme scheme, {double radius = 16}) =>
      BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: scheme.outline),
      );
}
