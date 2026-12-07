import 'package:gymtactx/features/program_requests/model/program_request_goal.dart';
import 'package:gymtactx/features/program_requests/model/program_request_status.dart';
import 'package:gymtactx/features/program_requests/model/training_experience_level.dart';

class ProgramRequest {
  const ProgramRequest({
    required this.id,
    required this.gymId,
    required this.memberId,
    required this.memberName,
    required this.goal,
    required this.experienceLevel,
    required this.daysPerWeek,
    required this.createdAt,
    required this.updatedAt,
    this.status = ProgramRequestStatus.pending,
    this.assignedCoachId,
    this.note,
    this.limitations,
  }) : assert(daysPerWeek >= 1 && daysPerWeek <= 7);

  final String id;
  final String gymId;
  final String memberId;
  final String memberName;

  final ProgramRequestGoal goal;
  final TrainingExperienceLevel experienceLevel;

  final int daysPerWeek;

  final DateTime createdAt;
  final DateTime updatedAt;

  final ProgramRequestStatus status;

  final String? assignedCoachId;
  final String? note;
  final String? limitations;

  bool get isPending => status == ProgramRequestStatus.pending;

  bool get isInProgress => status == ProgramRequestStatus.inProgress;

  bool get isCompleted => status == ProgramRequestStatus.completed;
}
