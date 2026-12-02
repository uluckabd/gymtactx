import 'package:flutter/material.dart';

import '../home/home_page.dart';
import '../statistics/statistics_page.dart';
import '../workout/workout_page.dart';
import '../explore/explore_page.dart';
import '../profile/profile_page.dart';

import 'model/navigation_tab.dart';
import 'widget/app_bottom_navigation_bar.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  NavigationTab _selectedTab = NavigationTab.home;

  final Map<NavigationTab, Widget> _pages = {};

  @override
  void initState() {
    super.initState();

    _pages[NavigationTab.home] = _createPage(NavigationTab.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Positioned.fill(child: _buildPageContent()),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: AppBottomNavigationBar(
                selectedTab: _selectedTab,
                onTabSelected: _selectTab,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Sayfa durumlarını koruma

  Widget _buildPageContent() {
    return IndexedStack(
      index: _selectedTab.index,
      children: List.generate(NavigationTab.values.length, (index) {
        final NavigationTab tab = NavigationTab.values[index];

        return TickerMode(
          enabled: _selectedTab == tab,
          child: _pages[tab] ?? const SizedBox.shrink(),
        );
      }),
    );
  }

  // Sayfaları oluşturma

  Widget _createPage(NavigationTab tab) {
    switch (tab) {
      case NavigationTab.home:
        return HomePage(
          onProfileTap: () {
            _selectTab(NavigationTab.profile);
          },
          onNotificationsTap: _openNotifications,
        );

      case NavigationTab.statistics:
        return const StatisticsPage();

      case NavigationTab.workout:
        return const WorkoutPage();

      case NavigationTab.explore:
        return const ExplorePage();

      case NavigationTab.profile:
        return const ProfilePage();
    }
  }

  // Sekme değiştirme

  void _selectTab(NavigationTab tab) {
    if (_selectedTab == tab) return;

    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _pages.putIfAbsent(tab, () => _createPage(tab));

      _selectedTab = tab;
    });
  }

  // Bildirimler modülünde tamamlanacak

  void _openNotifications() {}
}
