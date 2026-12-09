import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/dashboard/view/coach_dashboard_page.dart';
import 'package:gymtactx/features/coach/gym/view/coach_gym_page.dart';
import 'package:gymtactx/features/coach/main/view/coach_members_page.dart';
import 'package:gymtactx/features/coach/profile/view/coach_profile_page.dart';
import 'package:gymtactx/features/gym_inventory/data/gym_machine_mock_data.dart';
import 'package:gymtactx/features/gym_inventory/data/gym_machine_repository.dart';
import 'package:gymtactx/features/main/widget/app_bottom_navigation_bar.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/features/coach/main/controller/coach_navigation_controller.dart';
import 'package:gymtactx/features/coach/main/model/coach_navigation_tab.dart';
import 'package:gymtactx/features/coach/dashboard/data/mock_coach_dashboard_repository.dart';
import 'package:gymtactx/features/coach/programs/view/coach_programs_page.dart';

class CoachMainPage extends StatefulWidget {
  const CoachMainPage({super.key, required this.gymId, required this.coachId});

  final String gymId;
  final String coachId;

  @override
  State<CoachMainPage> createState() => _CoachMainPageState();
}

class _CoachMainPageState extends State<CoachMainPage>
    with SingleTickerProviderStateMixin {
  final _dashboardRepository = MockCoachDashboardRepository();
  late GymMachineRepository _machineRepository;
  late final CoachNavigationController _navigationController;
  late final AnimationController _tabAnimationController;
  late final Animation<double> _tabFadeAnimation;

  final Map<CoachNavigationTab, Widget> _pages = {};

  @override
  void initState() {
    super.initState();

    _navigationController = CoachNavigationController();
    _machineRepository = _createMachineRepository();

    _pages[CoachNavigationTab.home] = _createPage(CoachNavigationTab.home);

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

  GymMachineRepository _createMachineRepository() {
    return GymMachineRepository(
      gymId: widget.gymId,
      initialMachines: GymMachineMockData.getMachines(widget.gymId),
    );
  }

  @override
  void didUpdateWidget(covariant CoachMainPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.gymId != widget.gymId) {
      _machineRepository.dispose();
      _machineRepository = _createMachineRepository();
    }

    if (oldWidget.gymId != widget.gymId ||
        oldWidget.coachId != widget.coachId) {
      _pages.clear();

      final selectedTab = _navigationController.selectedTab.value;

      _pages[selectedTab] = _createPage(selectedTab);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context)) {
      _tabAnimationController.value = 1.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: SafeArea(top: false, bottom: false, child: _buildPageContent()),
      bottomNavigationBar: _buildNavigationBar(),
    );
  }

  // Sayfa durumlarını koruma

  Widget _buildPageContent() {
    return FadeTransition(
      opacity: _tabFadeAnimation,
      child: ValueListenableBuilder<CoachNavigationTab>(
        valueListenable: _navigationController.selectedTab,
        builder: (context, selectedTab, child) {
          return IndexedStack(
            key: ValueKey((widget.gymId, widget.coachId)),
            index: selectedTab.index,
            children: [
              for (final tab in CoachNavigationTab.values)
                TickerMode(
                  enabled: selectedTab == tab,
                  child: _pages[tab] ?? const SizedBox.shrink(),
                ),
            ],
          );
        },
      ),
    );
  }

  // Alt navigasyon

  Widget _buildNavigationBar() {
    return ValueListenableBuilder<CoachNavigationTab>(
      valueListenable: _navigationController.selectedTab,
      builder: (context, selectedTab, child) {
        return AppBottomNavigationBar<CoachNavigationTab>(
          tabs: CoachNavigationTab.values,
          centerTab: CoachNavigationTab.members,
          selectedTab: selectedTab,
          onTabSelected: _selectTab,
        );
      },
    );
  }

  Widget _createPage(CoachNavigationTab tab) {
    switch (tab) {
      case CoachNavigationTab.home:
        return CoachDashboardPage(
          gymId: widget.gymId,
          coachId: widget.coachId,
          repository: _dashboardRepository,
          machineRepository: _machineRepository,
          isDemo: true,
        );

      case CoachNavigationTab.gym:
        return CoachGymPage(
          gymId: widget.gymId,
          coachId: widget.coachId,
          machineRepository: _machineRepository,
          loadDashboard: (gymId) =>
              _dashboardRepository.fetchDashboard(gymId: gymId),
        );

      case CoachNavigationTab.members:
        return CoachMembersPage(
          gymId: widget.gymId,
          coachId: widget.coachId,
          trainerName: 'Demo Antrenör',
        );
      case CoachNavigationTab.programs:
        return const CoachProgramsPage();

      case CoachNavigationTab.profile:
        return CoachProfilePage(gymId: widget.gymId, coachId: widget.coachId);
    }
  }

  // Sekme değiştirme

  void _selectTab(CoachNavigationTab tab) {
    if (_navigationController.selectedTab.value == tab) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    _pages.putIfAbsent(tab, () => _createPage(tab));

    _navigationController.selectTab(tab);

    if (MediaQuery.disableAnimationsOf(context)) {
      _tabAnimationController.value = 1.0;
    } else {
      _tabAnimationController.forward(from: 0);
    }
  }

  // Kaynakları temizleme

  @override
  void dispose() {
    _machineRepository.dispose();
    _navigationController.dispose();
    _tabAnimationController.dispose();
    super.dispose();
  }
}
