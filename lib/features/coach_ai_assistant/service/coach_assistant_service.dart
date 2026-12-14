import '../../athlete_intelligence/data/coach_athlete_demo_repository.dart';
import '../../auth/session/app_session.dart';
import '../../coach/dashboard/data/mock_coach_dashboard_repository.dart';
import '../../machine_intelligence/controller/machine_controller.dart';
import '../data/coach_assistant_adapters.dart';
import '../data/assistant_provider.dart';
import '../data/coach_assistant_sources.dart';
import '../data/coach_athlete_analysis_adapter.dart';
import '../data/coach_capacity_adapter.dart';
import '../data/coach_machine_analysis_adapter.dart';
import '../data/coach_program_equipment_source.dart';
import '../model/coach_assistant_context.dart';
import 'coach_athlete_analysis_service.dart';
import 'assistant_chat_service.dart';
import 'coach_capacity_service.dart';
import 'coach_daily_briefing_service.dart';
import 'coach_machine_analysis_service.dart';

final class CoachAssistantService {
  CoachAssistantService({
    required this.scope,
    this.athletes,
    this.machines,
    this.gym,
    this.programEquipment,
  });

  /// Reuses the owning CoachMainPage's stores. No secondary inventory or seed.
  factory CoachAssistantService.local({
    required String gymId,
    required String coachId,
    required MachineController intelligence,
    required MockCoachDashboardRepository dashboard,
    CoachProgramEquipmentSource? programEquipment,
  }) {
    final session = AppSession.shared;
    final scope = CoachAssistantScope(session, gymId, coachId);
    return CoachAssistantService(
      scope: scope,
      programEquipment: programEquipment,
      athletes: scope.isDemo
          ? DemoAssistantAthletes(
              CoachAthleteDemoRepository(session, gymId, coachId),
            )
          : null,
      machines: IntelligenceAssistantMachines(intelligence),
      gym: scope.isDemo ? DashboardAssistantGym(dashboard) : null,
    );
  }

  final CoachAssistantScope scope;
  final AssistantAthleteSource? athletes;
  final AssistantMachineSource? machines;
  final AssistantGymSource? gym;
  final CoachProgramEquipmentSource? programEquipment;

  late final briefing = CoachDailyBriefingService(
    scope: scope,
    athletes: athleteAnalysis,
    machines: machineAnalysis,
    capacity: capacityAnalysis,
    programs: programEquipment,
  );

  late final CoachAthleteAnalysisService? athleteAnalysis = switch (athletes) {
    DemoAssistantAthletes source when scope.isDemo =>
      CoachAthleteAnalysisService(CoachAthleteAnalysisAdapter(source, scope)),
    _ => null,
  };

  late final CoachMachineAnalysisService? machineAnalysis = switch (machines) {
    IntelligenceAssistantMachines source =>
      CoachMachineAnalysisService(CoachMachineAnalysisAdapter(source, scope)),
    _ => null,
  };

  late final CoachCapacityService? capacityAnalysis = switch ((gym, machines)) {
    (DashboardAssistantGym dashboard, IntelligenceAssistantMachines inventory)
        when scope.isDemo =>
      CoachCapacityService(CoachCapacityAdapter(scope, dashboard, inventory)),
    _ => null,
  };

  final _chats = <AssistantChatService>{};
  bool _disposed = false;

  AssistantChatService openChat({
    AssistantProvider provider = const RuleBasedAssistantProvider(),
  }) {
    if (_disposed) throw StateError('Closed assistant');
    final chat = AssistantChatService(this, provider);
    _chats.add(chat);
    return chat;
  }

  void releaseChat(AssistantChatService chat) {
    if (_chats.remove(chat)) chat.close();
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    for (final chat in _chats) {
      chat.close();
    }
    _chats.clear();
    athleteAnalysis?.dispose();
  }

  Future<AssistantResult<T>> _read<T>(
    Future<AssistantResult<T>> Function()? read,
  ) async {
    scope.check();
    if (read == null) {
      return AssistantResult(scope, AssistantCoverage.unavailable,
          issue: AssistantIssue.unavailable);
    }
    try {
      final result = await read().timeout(const Duration(seconds: 30));
      scope.check();
      if (!identical(result.scope, scope)) throw StateError('Wrong scope');
      return result;
    } catch (_) {
      scope.check();
      return AssistantResult(scope, AssistantCoverage.failed,
          issue: AssistantIssue.loadFailed);
    }
  }

  /// Current snapshot. Each source retains its own observation time.
  Future<CoachAssistantContext> load({
    Set<AssistantCategory> categories = const {
      AssistantCategory.athlete,
      AssistantCategory.machine,
      AssistantCategory.gym,
    },
    Set<String> memberIds = const {},
  }) async {
    scope.check();
    final reference = DateTime.now();
    final selection = Set<String>.unmodifiable(memberIds);
    final athleteSource = athletes;
    final machineSource = machines;
    final gymSource = gym;
    AssistantResult<AthleteOverview>? athleteResult;
    AssistantResult<List<MachineSummary>>? machineResult;
    AssistantResult<GymSummary>? gymResult;
    await Future.wait<void>([
      if (categories.contains(AssistantCategory.athlete))
        _read<AthleteOverview>(athleteSource == null
            ? null
            : () => athleteSource.load(scope, reference, selection))
            .then<void>((value) => athleteResult = value),
      if (categories.contains(AssistantCategory.machine))
        _read<List<MachineSummary>>(machineSource == null
            ? null
            : () => machineSource.load(scope, reference))
            .then<void>((value) => machineResult = value),
      if (categories.contains(AssistantCategory.gym))
        _read<GymSummary>(gymSource == null
            ? null
            : () => gymSource.load(scope, reference))
            .then<void>((value) => gymResult = value),
    ]);
    scope.check();
    return CoachAssistantContext(
      scope: scope,
      reference: reference,
      athletes: athleteResult,
      machines: machineResult,
      gym: gymResult,
    );
  }
}
