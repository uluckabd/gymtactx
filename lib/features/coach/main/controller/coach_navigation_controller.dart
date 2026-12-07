import 'package:flutter/foundation.dart';

import '../model/coach_navigation_tab.dart';

class CoachNavigationController {
  final _selectedTab = ValueNotifier<CoachNavigationTab>(
    CoachNavigationTab.home,
  );

  ValueListenable<CoachNavigationTab> get selectedTab => _selectedTab;

  void selectTab(CoachNavigationTab tab) {
    _selectedTab.value = tab;
  }

  void dispose() {
    _selectedTab.dispose();
  }
}
