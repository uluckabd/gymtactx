import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/auth/data/demo_account.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/coach/dashboard/data/mock_coach_dashboard_repository.dart';
import 'package:gymtactx/features/coach_ai_assistant/service/coach_assistant_service.dart';
import 'package:gymtactx/features/machine_intelligence/controller/machine_controller.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_analysis_service.dart';
import '../machine_intelligence/fixtures.dart';

export '../machine_intelligence/fixtures.dart';
export 'package:gymtactx/features/auth/session/app_session.dart';
export 'package:gymtactx/features/auth/data/demo_account.dart';
export 'package:gymtactx/features/coach_ai_assistant/model/coach_assistant_context.dart';

class Fixture {
  Fixture({Rig? input, MockCoachDashboardRepository? repository, MachineAnalysisService? analysis})
      : rig = input ?? Rig(machines: [
          machine(id: 'LP-002'), machine(id: 'TR-003', name: 'Koşu Bandı', status: broken),
        ]),
        dashboard = repository ?? MockCoachDashboardRepository() {
    AppSession.shared.startDemo(DemoAccount.coachUsername);
    controller = MachineController(rig.store, rig.faults, now, analysisService: analysis);
    assistant = CoachAssistantService.local(gymId: gym, coachId: DemoAccount.coachId,
        intelligence: controller, dashboard: dashboard);
    addTearDown(() {
      assistant.dispose();
      controller.dispose();
      rig.dispose();
      AppSession.shared.end();
    });
  }
  final Rig rig;
  final MockCoachDashboardRepository dashboard;
  late final MachineController controller;
  late final CoachAssistantService assistant;
}
