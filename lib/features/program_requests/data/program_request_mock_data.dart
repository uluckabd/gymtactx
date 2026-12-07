import 'package:gymtactx/features/program_requests/model/program_request.dart';
import 'package:gymtactx/features/program_requests/model/program_request_goal.dart';
import 'package:gymtactx/features/program_requests/model/program_request_status.dart';
import 'package:gymtactx/features/program_requests/model/training_experience_level.dart';

class ProgramRequestMockData {
  const ProgramRequestMockData._();

  static List<ProgramRequest> getRequests(String gymId) {
    final now = DateTime.now();

    return [
      ProgramRequest(
        id: 'request_001',
        gymId: gymId,
        memberId: 'member_001',
        memberName: 'Ahmet Yılmaz',
        goal: ProgramRequestGoal.muscleGain,
        experienceLevel: TrainingExperienceLevel.beginner,
        daysPerWeek: 4,
        createdAt: now.subtract(const Duration(minutes: 10)),
        updatedAt: now,
      ),
      ProgramRequest(
        id: 'request_002',
        gymId: gymId,
        memberId: 'member_002',
        memberName: 'Mehmet Kaya',
        goal: ProgramRequestGoal.weightLoss,
        experienceLevel: TrainingExperienceLevel.intermediate,
        daysPerWeek: 3,
        createdAt: now.subtract(const Duration(minutes: 35)),
        updatedAt: now,
      ),
      ProgramRequest(
        id: 'request_003',
        gymId: gymId,
        memberId: 'member_003',
        memberName: 'Zeynep Demir',
        goal: ProgramRequestGoal.strengthGain,
        experienceLevel: TrainingExperienceLevel.advanced,
        daysPerWeek: 5,
        createdAt: now.subtract(const Duration(hours: 1)),
        updatedAt: now,
      ),
      ProgramRequest(
        id: 'request_004',
        gymId: gymId,
        memberId: 'member_004',
        memberName: 'Emre Çelik',
        goal: ProgramRequestGoal.muscleGain,
        experienceLevel: TrainingExperienceLevel.intermediate,
        daysPerWeek: 4,
        status: ProgramRequestStatus.inProgress,
        assignedCoachId: 'coach_001',
        createdAt: now.subtract(const Duration(hours: 3)),
        updatedAt: now,
      ),
      ProgramRequest(
        id: 'request_005',
        gymId: gymId,
        memberId: 'member_005',
        memberName: 'Elif Aydın',
        goal: ProgramRequestGoal.generalFitness,
        experienceLevel: TrainingExperienceLevel.beginner,
        daysPerWeek: 3,
        status: ProgramRequestStatus.completed,
        assignedCoachId: 'coach_001',
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
      ),
    ];
  }
}
