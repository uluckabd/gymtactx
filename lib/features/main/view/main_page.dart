import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/features/explore/view/explore_page.dart';
import 'package:gymtactx/features/gym/view/my_gym_page.dart';
import 'package:gymtactx/features/home/view/home_page.dart';
import 'package:gymtactx/features/home/view/gym_feedback_history_page.dart';
import 'package:gymtactx/features/notifications/model/app_notification.dart';
import 'package:gymtactx/features/notifications/model/notification_type.dart';
import 'package:gymtactx/features/notifications/view/notifications_page.dart';
import 'package:gymtactx/features/workout/view/workout_page.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';

import '../../statistics/view/statistics_page.dart';
import '../../profile/view/profile_page.dart';

import '../model/navigation_tab.dart';
import '../widget/app_bottom_navigation_bar.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _tabAnimationController;
  late final Animation<double> _tabFadeAnimation;
  final ValueNotifier<NavigationTab> _selectedTab =
      ValueNotifier<NavigationTab>(NavigationTab.home);
  final Map<NavigationTab, Widget> _pages = {};

  @override
  void initState() {
    super.initState();

    _pages[NavigationTab.home] = _createPage(NavigationTab.home);

    _tabAnimationController = AnimationController(
      vsync: this,
      duration: AppAnimationDuration.navigation,
      value: 1,
    );

    _tabFadeAnimation = _tabAnimationController.drive(
      Tween<double>(
        begin: 0.65,
        end: 1.0,
      ).chain(CurveTween(curve: AppAnimationCurve.entrance)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context) &&
        _tabAnimationController.value != 1.0) {
      _tabAnimationController.value = 1.0;
    }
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
              child: ValueListenableBuilder<NavigationTab>(
                valueListenable: _selectedTab,
                builder: (context, selectedTab, child) {
                  return AppBottomNavigationBar(
                    selectedTab: selectedTab,
                    onTabSelected: _selectTab,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Sayfa durumlarını koruma

  Widget _buildPageContent() {
    return FadeTransition(
      opacity: _tabFadeAnimation,
      child: ValueListenableBuilder<NavigationTab>(
        valueListenable: _selectedTab,
        builder: (context, selectedTab, child) {
          return IndexedStack(
            index: selectedTab.index,
            children: List.generate(NavigationTab.values.length, (index) {
              final tab = NavigationTab.values[index];

              return TickerMode(
                enabled: selectedTab == tab,
                child: _pages[tab] ?? const SizedBox.shrink(),
              );
            }),
          );
        },
      ),
    );
  }

  // Sayfaları oluşturma

  Widget _createPage(NavigationTab tab) {
    final identity = AppSession.shared.identity ?? AppSession.demoIdentity;
    switch (tab) {
      case NavigationTab.home:
        return HomePage(
          gymId: identity.gymId,
          memberId: identity.memberId,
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
        return ExplorePage(gymId: identity.gymId);

      case NavigationTab.profile:
        return const ProfilePage();
    }
  }

  // Sekme değiştirme

  void _selectTab(NavigationTab tab) {
    if (_selectedTab.value == tab) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    _pages.putIfAbsent(tab, () => _createPage(tab));

    _selectedTab.value = tab;

    if (MediaQuery.disableAnimationsOf(context)) {
      _tabAnimationController.value = 1;
    } else {
      _tabAnimationController.forward(from: 0);
    }
  }
  // Bildirimler modülünde tamamlanacak

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => NotificationsPage(
          onNotificationSelected: (notification) {
            _handleNotificationSelected(notification);
          },
        ),
      ),
    );
  }

  void _handleNotificationSelected(AppNotification notification) {
    switch (notification.type) {
      case NotificationType.gymAnnouncement:
      case NotificationType.campaign:
        Navigator.of(context).pop();
        _selectTab(NavigationTab.explore);
        break;

      case NotificationType.workout:
        Navigator.of(context).pop();
        _selectTab(NavigationTab.workout);
        break;

      case NotificationType.personalRecord:
        Navigator.of(context).pop();
        _selectTab(NavigationTab.statistics);
        break;

      case NotificationType.aiAnalysis:
        Navigator.of(context).pop();
        _selectTab(NavigationTab.home);
        break;

      case NotificationType.membership:
        Navigator.of(context).pop();
        _selectTab(NavigationTab.profile);
        _openMyGym();
        break;

      case NotificationType.gymFeedback:
        Navigator.of(context).pop();
        _selectTab(NavigationTab.home);
        _openGymFeedbackHistory();
        break;

      case NotificationType.system:
        break;
    }
  }

  void _openGymFeedbackHistory() {
    final identity = AppSession.shared.identity ?? AppSession.demoIdentity;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => GymFeedbackHistoryPage(
          gymId: identity.gymId,
          memberId: identity.memberId,
        ),
      ),
    );
  }

  void _openMyGym() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (context) => const MyGymPage()));
  }

  @override
  void dispose() {
    _selectedTab.dispose();
    _tabAnimationController.dispose();
    super.dispose();
  }
}
