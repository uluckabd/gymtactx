import 'package:gymtactx/features/members/model/gym_member.dart';
import 'package:gymtactx/features/members/model/gym_membership.dart';

class GymMemberMockData {
  const GymMemberMockData._();

  static List<GymMember> getMembers(String gymId, String coachId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return [
      GymMember(
        id: 'member_001',
        gymId: gymId,
        coachId: coachId,
        userId: 'user_001',
        firstName: 'Ahmet',
        lastName: 'Yılmaz',
        phoneNumber: '05000000001',
        email: 'ahmet@example.com',
        trainingProgramId: 'program_001',
        membership: _createMembership(
          memberId: 'member_001',
          gymId: gymId,
          startDate: today.subtract(const Duration(days: 7)),
          durationMonths: 1,
        ),
        createdAt: today.subtract(const Duration(days: 7)),
        lastVisitAt: now,
      ),
      GymMember(
        id: 'member_002',
        gymId: gymId,
        coachId: coachId,
        userId: 'user_002',
        firstName: 'Mehmet',
        lastName: 'Kaya',
        trainingProgramId: 'program_002',
        membership: _createMembership(
          memberId: 'member_002',
          gymId: gymId,
          startDate: today.subtract(const Duration(days: 26)),
          durationMonths: 1,
        ),
        createdAt: today.subtract(const Duration(days: 26)),
        lastVisitAt: now.subtract(const Duration(days: 1)),
      ),
      GymMember(
        id: 'member_003',
        gymId: gymId,
        coachId: coachId,
        userId: 'user_003',
        firstName: 'Zeynep',
        lastName: 'Demir',
        trainingProgramId: 'program_003',
        membership: _createMembership(
          memberId: 'member_003',
          gymId: gymId,
          startDate: today.subtract(const Duration(days: 12)),
          durationMonths: 3,
        ),
        createdAt: today.subtract(const Duration(days: 12)),
        lastVisitAt: now,
      ),
      GymMember(
        id: 'member_004',
        gymId: gymId,
        coachId: coachId,
        userId: 'user_004',
        firstName: 'Emre',
        lastName: 'Çelik',
        membership: _createMembership(
          memberId: 'member_004',
          gymId: gymId,
          startDate: today.subtract(const Duration(days: 40)),
          durationMonths: 1,
        ),
        createdAt: today.subtract(const Duration(days: 40)),
        lastVisitAt: now.subtract(const Duration(days: 12)),
      ),
      GymMember(
        id: 'member_005',
        gymId: gymId,
        coachId: coachId,
        firstName: 'Elif',
        lastName: 'Aydın',
        membership: _createMembership(
          memberId: 'member_005',
          gymId: gymId,
          startDate: today,
          durationMonths: 6,
        ),
        createdAt: today,
      ),
      GymMember(
        id: 'member_006',
        gymId: gymId,
        coachId: coachId,
        userId: 'user_006',
        firstName: 'Mert',
        lastName: 'Şahin',
        trainingProgramId: 'program_006',
        membership: _createMembership(
          memberId: 'member_006',
          gymId: gymId,
          startDate: today.subtract(const Duration(days: 15)),
          durationMonths: 3,
          isFrozen: true,
        ),
        createdAt: today.subtract(const Duration(days: 15)),
        lastVisitAt: now.subtract(const Duration(days: 10)),
      ),
    ];
  }

  static GymMembership _createMembership({
    required String memberId,
    required String gymId,
    required DateTime startDate,
    required int durationMonths,
    bool isFrozen = false,
  }) {
    return GymMembership(
      id: 'membership_$memberId',
      memberId: memberId,
      gymId: gymId,
      startDate: startDate,
      endDate: GymMembership.calculateEndDate(startDate, durationMonths),
      durationMonths: durationMonths,
      isFrozen: isFrozen,
    );
  }
}
