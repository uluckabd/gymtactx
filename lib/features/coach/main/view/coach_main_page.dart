import '../../../machine_intelligence/controller/machine_controller.dart';
import '../../../auth/data/demo_account.dart';
import '../../../machine_faults/data/machine_fault_store.dart';
import '../../../machine_intelligence/data/machine_demo_history.dart';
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
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/machine_faults/data/machine_fault_mock_data.dart';
import 'package:gymtactx/features/machine_intelligence/data/machine_history_store.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_fault_history_entry.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_status_history_tracker.dart';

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
  late MachineFaultStore _faultStore;
  late MachineHistoryStore _machineHistoryStore;
  late MachineController _intelligence;
  late MachineStatusHistoryTracker _machineStatusTracker;

  late int _machineSessionGeneration;

  Object? _machineHistoryScope;
  late final CoachNavigationController _navigationController;
  late final AnimationController _tabAnimationController;
  late final Animation<double> _tabFadeAnimation;

  final Map<CoachNavigationTab, Widget> _pages = {};

  @override
  void initState() {
    super.initState();

    _navigationController = CoachNavigationController();
    _initializeMachineScope();
    AppSession.shared.addListener(_onSessionChanged);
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

  void _initializeMachineScope() {
    final session = AppSession.shared;
    final generation = session.generation;
    _machineSessionGeneration = generation;
    final scope = Object();
    _machineHistoryScope = scope;
    final gymId = widget.gymId;
    final coachId = widget.coachId;
    final identity = session.identity;
    final demo = session.kind == SessionKind.demo;
    final allowed = identity?.gymId == gymId &&
        (demo
            ? identity?.accountId == DemoAccount.coachUsername &&
                coachId == DemoAccount.coachId
            : identity?.accountId == coachId);

    bool isCurrent() =>
        allowed &&
        mounted &&
        identical(_machineHistoryScope, scope) &&
        session.isCurrent(generation) &&
        widget.gymId == gymId &&
        widget.coachId == coachId;

    final referenceDate = DateTime.now();
    final inventory = GymMachineRepository(
      gymId: gymId,
      initialMachines: demo && allowed
          ? GymMachineMockData.getMachines(gymId)
          : const [],
    );
    _machineRepository = inventory;
    final faults = MachineFaultStore(
      gymId: gymId,
      coachId: coachId,
      isCurrent: isCurrent,
      hasMachine: (id) => inventory.getMachine(id) != null,
      initialFaults: demo && allowed
          ? MachineFaultMockData.getFaults(gymId, referenceDate: referenceDate)
          : const [],
    );
    _faultStore = faults;
    _machineHistoryStore = MachineHistoryStore(
      inventory: inventory,
      isDemo: demo,
      isCurrent: isCurrent,
      readFaults: () => faults.faults.map(
        (fault) => MachineFaultHistoryEntry(fault: fault, isDemo: demo),
      ),
    );
    if (demo && allowed) {
      seedMachineDemoHistory(_machineHistoryStore, referenceDate);
    }

    _machineStatusTracker = MachineStatusHistoryTracker(
      historyStore: _machineHistoryStore,
      coachId: widget.coachId,
    );
    _intelligence = MachineController(_machineHistoryStore, faults, referenceDate);
  }

  void _disposeMachineScope() {
    _machineHistoryScope = null;

    _machineStatusTracker.dispose();
    _intelligence.close();
    _machineHistoryStore.dispose();
    _faultStore.dispose();
    _machineRepository.dispose();
  }

  @override
  void didUpdateWidget(covariant CoachMainPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    final scopeChanged =
        oldWidget.gymId != widget.gymId ||
        oldWidget.coachId != widget.coachId ||
        _machineSessionGeneration != AppSession.shared.generation;

    if (scopeChanged) _replaceMachineScope();
  }

  void _onSessionChanged() {
    // AppSession.start, end bildiriminden sonra yeni kimliği atar.
    Future.microtask(() {
      if (mounted && !AppSession.shared.isCurrent(_machineSessionGeneration)) {
        setState(_replaceMachineScope);
      }
    });
  }

  void _replaceMachineScope() {
    _disposeMachineScope();
    _initializeMachineScope();

    _pages.clear();

    final selectedTab = _navigationController.selectedTab.value;

    _pages[selectedTab] = _createPage(selectedTab);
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
            key: ValueKey((
              widget.gymId,
              widget.coachId,
              _machineSessionGeneration,
            )),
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
          faultStore: _faultStore,
          intelligence: _intelligence,
          isDemo: _machineHistoryStore.isDemo && _machineHistoryStore.isCurrent(),
        );

      case CoachNavigationTab.gym:
        return CoachGymPage(
          intelligence: _intelligence,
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
    AppSession.shared.removeListener(_onSessionChanged);
    _disposeMachineScope();
    _navigationController.dispose();
    _tabAnimationController.dispose();
    super.dispose();
  }
}
