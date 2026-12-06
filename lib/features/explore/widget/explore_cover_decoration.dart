import 'package:flutter/material.dart';

abstract final class ExploreCoverDecoration {
  static LinearGradient gradient(
    ColorScheme scheme, {
    required double tintOpacity,
    AlignmentGeometry begin = Alignment.centerLeft,
    AlignmentGeometry end = Alignment.centerRight,
  }) => LinearGradient(
    begin: begin,
    end: end,
    colors: [
      scheme.primary.withValues(alpha: tintOpacity),
      scheme.surface,
    ],
  );
}
