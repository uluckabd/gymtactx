import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../../../product/navigation/app_navigation_tab.dart';

enum NavigationTab implements AppNavigationTab {
  home,
  statistics,
  workout,
  explore,
  profile;

  @override
  String get title {
    const strings = AppStrings();

    return switch (this) {
      NavigationTab.home => strings.home,
      NavigationTab.statistics => strings.statistics,
      NavigationTab.workout => strings.workout,
      NavigationTab.explore => strings.explore,
      NavigationTab.profile => strings.profile,
    };
  }

  @override
  IconData get icon => switch (this) {
    NavigationTab.home => Icons.home_outlined,
    NavigationTab.statistics => Icons.bar_chart_rounded,
    NavigationTab.workout => Icons.fitness_center_rounded,
    NavigationTab.explore => Icons.explore_outlined,
    NavigationTab.profile => Icons.person_outline_rounded,
  };

  @override
  IconData get selectedIcon => switch (this) {
    NavigationTab.home => Icons.home_rounded,
    NavigationTab.statistics => Icons.bar_chart_rounded,
    NavigationTab.workout => Icons.fitness_center_rounded,
    NavigationTab.explore => Icons.explore_rounded,
    NavigationTab.profile => Icons.person_rounded,
  };
}
