import 'package:flutter/material.dart';

extension AppSemanticColors on ThemeData {
  bool get _isDark => brightness == Brightness.dark;

  Color get successColor => _isDark ? Colors.lightGreen : Colors.green.shade800;
  Color get warningColor => _isDark ? Colors.amber : Colors.deepOrange.shade900;
  Color get infoColor => _isDark ? Colors.lightBlue : Colors.blue.shade800;
  Color get errorColor => colorScheme.error;

  Color get lowOccupancyColor => successColor;
  Color get mediumOccupancyColor => warningColor;
  Color get forecastMediumOccupancyColor =>
      _isDark ? mediumOccupancyColor : Colors.orange.shade800;
  Color get highOccupancyColor => errorColor;

  Color get improvingPerformanceColor => successColor;
  Color get decliningPerformanceColor => errorColor;
  Color get stablePerformanceColor => colorScheme.onSurfaceVariant;

  Color get workoutWarningDecoration => Colors.orange;
  Color get workoutWarningForeground =>
      _isDark ? workoutWarningDecoration : warningColor;

  Color get notificationActivityColor =>
      _isDark ? Colors.blueAccent : Colors.blue.shade700;
  Color get notificationMilestoneColor =>
      _isDark ? Colors.amber : Colors.amber.shade900;
  Color get notificationAnalysisColor =>
      _isDark ? Colors.purpleAccent : Colors.purple.shade700;
  Color get notificationCampaignColor =>
      _isDark ? Colors.orangeAccent : Colors.orange.shade900;

  Color get controlOutline =>
      _isDark ? const Color(0xFF777777) : const Color(0xFF808080);
}
