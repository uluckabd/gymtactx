import '../model/coach_assistant_context.dart';

/// Only explicit links from a current, authorized program. Never infer an
/// equipment group from an exercise label. Empty groups mean no equipment.
typedef ProgramEquipment = ({
  CoachAssistantScope scope,
  String memberId,
  String programId,
  DateTime updatedAt,
  Set<String> groupIds,
});

abstract interface class CoachProgramEquipmentSource {
  Future<ProgramEquipment?> load(CoachAssistantScope scope, String memberId);
}
