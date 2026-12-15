import 'package:gymtactx/features/social/view/social_hub_page.dart';
import '../../../auth/data/demo_account.dart';
import '../../../auth/session/app_session.dart';
import '../../../machine_intelligence/controller/machine_controller.dart';
import '../../../coach_ai_assistant/controller/coach_assistant_controller.dart';
import '../../../coach_ai_assistant/widget/coach_assistant_card.dart';
import '../../../machine_intelligence/view/machine_intelligence_page.dart';
import '../../../machine_faults/data/machine_fault_store.dart';
import 'package:flutter/material.dart';
import '../../../athlete_intelligence/view/coach_athlete_intelligence_page.dart';
import 'package:gymtactx/features/coach/dashboard/controller/coach_dashboard_controller.dart';
import 'package:gymtactx/features/coach/dashboard/data/coach_conditions_mock_data.dart';
import 'package:gymtactx/features/coach/dashboard/data/coach_dashboard_repository.dart';
import 'package:gymtactx/features/coach/dashboard/data/coach_machine_forecast_mock_data.dart';
import 'package:gymtactx/features/coach/dashboard/model/coach_machine_forecast.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_active_members_card.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_conditions_editor.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_dashboard_header.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_greeting.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_live_machine_usage_card.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_machine_forecast_card.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_occupancy_section.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_priority_section.dart';
import 'package:gymtactx/features/gym_inventory/data/gym_machine_repository.dart';
import 'package:gymtactx/features/gym_inventory/data/gym_machine_usage_mock_data.dart';
import 'package:gymtactx/features/gym_inventory/model/gym_machine.dart';
import 'package:gymtactx/features/home/data/home_mock_data.dart';
import 'package:gymtactx/features/home/model/gym_conditions.dart';
import 'package:gymtactx/features/home/model/gym_occupancy_forecast.dart';
import 'package:gymtactx/features/home/model/live_equipment_usage.dart';
import 'package:gymtactx/features/home/widget/gym_conditions_card.dart';
import 'package:gymtactx/features/home/widget/gym_occupancy_forecast_card.dart';
import 'package:gymtactx/features/machine_faults/view/machine_faults_page.dart';
import 'package:gymtactx/features/program_requests/view/program_requests_page.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/widgets/app_profile_avatar.dart';

class CoachDashboardPage extends StatefulWidget {
  const CoachDashboardPage({
    super.key,
    required this.gymId,
    required this.coachId,
    required this.repository,
    required this.machineRepository,
    this.faultStore,
    this.intelligence,
    this.isDemo = false,
  });

  final String gymId;
  final String coachId;
  final CoachDashboardRepository repository;
  final GymMachineRepository machineRepository;
  final MachineFaultStore? faultStore;
  final MachineController? intelligence;
  final bool isDemo;

  @override
  State<CoachDashboardPage> createState() => _CoachDashboardPageState();
}

class _CoachDashboardPageState extends State<CoachDashboardPage> {
  late CoachDashboardController _controller;
  CoachAssistantController? _assistant;
  List<GymOccupancyForecast> _gymForecasts = const [];
  List<GymMachine>? _forecastInventory;
  List<LiveEquipmentUsage> _equipment = const [];
  List<CoachMachineForecast> _machineForecasts = const [];
  final _conditionsNotifier = ValueNotifier<GymConditions?>(null);

  static const double _pagePadding = 16;
  static const double _sectionSpacing = 20;

  // Lifecycle

  @override
  void initState() {
    super.initState();

    _initializeController();
    _bindAssistant();
  }

  void _bindAssistant() {
    _assistant?.dispose();
    _assistant = CoachAssistantController.create(
        widget.gymId, widget.coachId, widget.repository, widget.intelligence);
  }

  void _initializeController() {
    _controller = CoachDashboardController(
      repository: widget.repository,
      gymId: widget.gymId,
    );

    _conditionsNotifier.value = widget.isDemo
        ? CoachConditionsMockData.getConditions(widget.gymId)
        : null;

    _initializeForecastData();
    _controller.loadDashboard();
  }

  void _initializeForecastData() {
    _forecastInventory = null;
    _gymForecasts = widget.isDemo
        ? List.unmodifiable(
            const HomeMockData().getOccupancyForecasts(widget.gymId),
          )
        : const [];
  }

  void _updateMachineUsage() {
    final inventory =
        widget.isDemo && widget.machineRepository.gymId == widget.gymId
        ? widget.machineRepository.machines
        : const <GymMachine>[];
    if (identical(_forecastInventory, inventory)) return;

    _forecastInventory = inventory;
    _equipment = const GymMachineUsageMockData().getUsage(inventory);
    _machineForecasts = const CoachMachineForecastMockData().getForecasts(
      equipment: _equipment,
      gymForecasts: _gymForecasts,
    );
  }

  // Shared machine inventory and forecast

  Widget _buildMachineUsageSection() {
    return ListenableBuilder(
      listenable: widget.machineRepository,
      builder: (context, child) {
        _updateMachineUsage();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildAnimatedSection(
              index: 3,
              child: CoachLiveMachineUsageCard(
                equipment: _equipment,
                isDemo: widget.isDemo,
              ),
            ),
            const SizedBox(height: _sectionSpacing),
            _buildAnimatedSection(
              index: 4,
              child: CoachMachineForecastCard(
                forecasts: _machineForecasts,
                isDemo: widget.isDemo,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void didUpdateWidget(covariant CoachDashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.intelligence != widget.intelligence ||
        oldWidget.gymId != widget.gymId || oldWidget.coachId != widget.coachId ||
        oldWidget.repository != widget.repository || oldWidget.isDemo != widget.isDemo) {
      _bindAssistant();
    }

    if (oldWidget.gymId != widget.gymId ||
        oldWidget.coachId != widget.coachId ||
        oldWidget.repository != widget.repository ||
        oldWidget.isDemo != widget.isDemo) {
      _controller.dispose();

      _initializeController();
    }
  }

  void _openProgramRequests() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ProgramRequestsPage(gymId: widget.gymId),
      ),
    );
  }

  void _openMachineFaults() {
    final store = widget.faultStore;
    if (store == null ||
        store.gymId != widget.gymId ||
        store.coachId != widget.coachId ||
        !store.isCurrent()) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => MachineFaultsPage(store: store),
      ),
    );
  }
  // Dashboard layout

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: const CoachDashboardHeader(
        notificationWidget: IconButton(
          onPressed: null,
          icon: Icon(Icons.notifications_outlined),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            await _controller.loadDashboard();
            if (mounted) await _assistant?.refresh();
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(_pagePadding),
                sliver: SliverList(
                  delegate: SliverChildListDelegate.fixed([
                    _buildAnimatedSection(index: 0, child: _buildGreeting()),
                    if (widget.isDemo)
                      CoachAnalysisLink(widget.gymId, widget.coachId),

                    if (_assistant case final assistant?) ...[
                      const SizedBox(height: _sectionSpacing),
                      CoachAssistantCard(assistant, key: ObjectKey(assistant)),
                    ],
                    if (widget.isDemo &&
                        AppSession.shared.demoRole == DemoAccountRole.coach &&
                        widget.coachId == DemoAccount.coachId &&
                        widget.gymId == AppSession.shared.identity?.gymId) ...[
                      const SizedBox(height: _sectionSpacing),
                      const SocialHubPage(compact: true, coach: true),
                    ],

                    const SizedBox(height: _sectionSpacing),

                    _buildAnimatedSection(
                      index: 1,
                      child: CoachOccupancySection(
                        controller: _controller,
                        isDemo: widget.isDemo,
                      ),
                    ),

                    const SizedBox(height: _sectionSpacing),

                    _buildAnimatedSection(
                      index: 2,
                      child: GymOccupancyForecastCard(
                        forecasts: _gymForecasts,
                        isDemo: widget.isDemo,
                      ),
                    ),

                    const SizedBox(height: _sectionSpacing),

                    _buildMachineUsageSection(),

                    if (widget.intelligence case final intelligence?) ...[
                      const SizedBox(height: _sectionSpacing),
                      _buildAnimatedSection(
                        index: 5,
                        child: MachineDashboardCard(intelligence),
                      ),
                    ],

                    if (widget.isDemo) ...[
                      const SizedBox(height: _sectionSpacing),

                      _buildAnimatedSection(
                        index: 5,
                        child: CoachPrioritySection(
                          pendingRequestCount: 3,
                          faultyMachineCount: 2,
                          onProgramRequestsTap: _openProgramRequests,
                          onFaultyMachinesTap: _openMachineFaults,
                        ),
                      ),

                      const SizedBox(height: _sectionSpacing),

                      _buildAnimatedSection(
                        index: 6,
                        child: CoachActiveMembersCard(memberCount: 142),
                      ),
                    ],

                    const SizedBox(height: _sectionSpacing),

                    _buildAnimatedSection(
                      index: 7,
                      child: _buildConditionsSection(),
                    ),

                    SizedBox(height: bottomInset + _sectionSpacing),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Greeting

  Widget _buildGreeting() {
    return CoachGreeting(
      coachName: '',
      date: DateTime.now(),
      profileAvatar: const AppProfileAvatar(
        child: Icon(Icons.person_outline_rounded, size: 30),
      ),
    );
  }

  // Shared entrance animation

  Widget _buildAnimatedSection({required int index, required Widget child}) {
    final animationIndex = index > 3 ? 3 : index;

    return FadeSlideAnimation(
      delay: AppAnimationDuration.staggerInterval * animationIndex,
      child: child,
    );
  }

  // Gym conditions

  Widget _buildConditionsSection() {
    return ValueListenableBuilder<GymConditions?>(
      valueListenable: _conditionsNotifier,
      builder: (context, conditions, child) {
        final canEdit = widget.isDemo && conditions != null;

        return GymConditionsCard(
          conditions: conditions,
          isDemo: widget.isDemo,
          onTemperatureTap: canEdit ? _editTemperature : null,
          onHumidityTap: canEdit ? _editHumidity : null,
          onAirQualityTap: canEdit ? _editAirQuality : null,
          onCleaningTap: canEdit ? _editCleaning : null,
        );
      },
    );
  }

  // Temperature editing

  Future<void> _editTemperature() async {
    final current = _conditionsNotifier.value;
    final controller = _controller;

    if (current == null) return;

    final value = await CoachConditionsEditor.editTemperature(
      context,
      current.temperature,
    );

    if (!mounted || value == null || !identical(controller, _controller)) {
      return;
    }

    final latest = _conditionsNotifier.value;

    if (latest == null || latest.gymId != current.gymId) {
      return;
    }

    _conditionsNotifier.value = latest.copyWith(
      temperature: value,
      updatedAt: DateTime.now(),
    );
  }

  // Humidity editing

  Future<void> _editHumidity() async {
    final current = _conditionsNotifier.value;
    final controller = _controller;

    if (current == null) return;

    final value = await CoachConditionsEditor.editHumidity(
      context,
      current.humidity,
    );

    if (!mounted || value == null || !identical(controller, _controller)) {
      return;
    }

    final latest = _conditionsNotifier.value;

    if (latest == null || latest.gymId != current.gymId) {
      return;
    }

    _conditionsNotifier.value = latest.copyWith(
      humidity: value,
      updatedAt: DateTime.now(),
    );
  }

  // Air quality and ventilation editing

  Future<void> _editAirQuality() async {
    final current = _conditionsNotifier.value;
    final controller = _controller;

    if (current == null) return;

    final result = await CoachConditionsEditor.editAirQuality(context, current);

    if (!mounted || result == null || !identical(controller, _controller)) {
      return;
    }

    final latest = _conditionsNotifier.value;

    if (latest == null || latest.gymId != current.gymId) {
      return;
    }

    _conditionsNotifier.value = latest.copyWith(
      airQuality: result.quality,
      isVentilationActive: result.ventilation,
      updatedAt: DateTime.now(),
    );
  }

  // Cleaning date and time editing

  Future<void> _editCleaning() async {
    final current = _conditionsNotifier.value;
    final controller = _controller;

    if (current == null) return;

    final value = await CoachConditionsEditor.editCleaningTime(
      context,
      current.lastCleaningAt,
    );

    if (!mounted || value == null || !identical(controller, _controller)) {
      return;
    }

    final latest = _conditionsNotifier.value;

    if (latest == null || latest.gymId != current.gymId) {
      return;
    }

    _conditionsNotifier.value = latest.copyWith(
      lastCleaningAt: value,
      updatedAt: DateTime.now(),
    );
  }

  // Dispose resources

  @override
  void dispose() {
    _assistant?.dispose();
    _controller.dispose();
    _conditionsNotifier.dispose();

    super.dispose();
  }
}
