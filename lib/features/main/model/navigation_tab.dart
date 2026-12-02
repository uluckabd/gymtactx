import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';

enum NavigationTab { home, statistics, workout, explore, profile }

extension NavigationTabExtension on NavigationTab {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case NavigationTab.home:
        return strings.home;

      case NavigationTab.statistics:
        return strings.statistics;

      case NavigationTab.workout:
        return strings.workout;

      case NavigationTab.explore:
        return strings.explore;

      case NavigationTab.profile:
        return strings.profile;
    }
  }

  IconData get icon {
    switch (this) {
      case NavigationTab.home:
        return Icons.home_outlined;

      case NavigationTab.statistics:
        return Icons.bar_chart_rounded;

      case NavigationTab.workout:
        return Icons.fitness_center_rounded;

      case NavigationTab.explore:
        return Icons.explore_outlined;

      case NavigationTab.profile:
        return Icons.person_outline_rounded;
    }
  }

  IconData get selectedIcon {
    switch (this) {
      case NavigationTab.home:
        return Icons.home_rounded;

      case NavigationTab.statistics:
        return Icons.bar_chart_rounded;

      case NavigationTab.workout:
        return Icons.fitness_center_rounded;

      case NavigationTab.explore:
        return Icons.explore_rounded;

      case NavigationTab.profile:
        return Icons.person_rounded;
    }
  }
}
