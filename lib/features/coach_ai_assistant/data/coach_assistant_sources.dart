import '../model/coach_assistant_context.dart';

/// Implementations must authorize membership before fetching workout data.
/// An empty selection requests only the assigned member IDs.
abstract interface class AssistantAthleteSource {
  Future<AssistantResult<AthleteOverview>> load(
    CoachAssistantScope scope,
    DateTime reference,
    Set<String> memberIds,
  );
}

abstract interface class AssistantMachineSource {
  Future<AssistantResult<List<MachineSummary>>> load(
    CoachAssistantScope scope,
    DateTime reference,
  );
}

abstract interface class AssistantGymSource {
  Future<AssistantResult<GymSummary>> load(
    CoachAssistantScope scope,
    DateTime reference,
  );
}
