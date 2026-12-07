import 'package:flutter/material.dart';

import '../../../../product/language/app_strings.dart';
import '../../../../product/navigation/app_navigation_tab.dart';

enum CoachNavigationTab implements AppNavigationTab {
  home,
  gym,
  members,
  programs,
  profile;

  @override
  String get title {
    const strings = AppStrings();

    return switch (this) {
      CoachNavigationTab.home => strings.home,
      CoachNavigationTab.gym => strings.coachNavGym,
      CoachNavigationTab.members => strings.coachNavMembers,
      CoachNavigationTab.programs => strings.coachNavPrograms,
      CoachNavigationTab.profile => strings.profile,
    };
  }

  @override
  IconData get icon => switch (this) {
    CoachNavigationTab.home => Icons.home_outlined,
    CoachNavigationTab.gym => Icons.business_outlined,
    CoachNavigationTab.members => Icons.groups_outlined,
    CoachNavigationTab.programs => Icons.assignment_outlined,
    CoachNavigationTab.profile => Icons.person_outline_rounded,
  };

  @override
  IconData get selectedIcon => switch (this) {
    CoachNavigationTab.home => Icons.home_rounded,
    CoachNavigationTab.gym => Icons.business_rounded,
    CoachNavigationTab.members => Icons.groups_rounded,
    CoachNavigationTab.programs => Icons.assignment_rounded,
    CoachNavigationTab.profile => Icons.person_rounded,
  };
}
