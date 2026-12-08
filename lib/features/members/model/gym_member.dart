import 'package:gymtactx/features/members/model/gym_membership.dart';
import 'package:gymtactx/features/members/model/member_gender.dart';

class GymMember {
  const GymMember({
    required this.id,
    required this.gymId,
    required this.coachId,
    required this.firstName,
    required this.lastName,
    required this.membership,
    required this.createdAt,
    this.userId,
    this.phoneNumber,
    this.email,
    this.birthDate,
    this.gender = MemberGender.unspecified,
    this.profileImageUrl,
    this.trainingProgramId,
    this.lastVisitAt,
  });

  final String id;
  final String gymId;
  final String coachId;

  final String? userId;

  final String firstName;
  final String lastName;

  final String? phoneNumber;
  final String? email;
  final DateTime? birthDate;

  final String? profileImageUrl;
  final String? trainingProgramId;

  final GymMembership membership;

  final DateTime createdAt;
  final DateTime? lastVisitAt;

  final MemberGender gender;

  String get fullName => '$firstName $lastName'.trim();

  bool get isAccountLinked => userId != null && userId!.trim().isNotEmpty;

  bool get hasTrainingProgram =>
      trainingProgramId != null && trainingProgramId!.trim().isNotEmpty;

  bool get isActive => membership.isActive;

  bool get isExpired => membership.isExpired;

  bool get isExpiringSoon => membership.isExpiringSoon;

  int get remainingDays => membership.remainingDays;
  GymMember withTrainingProgram(String programId) {
    return GymMember(
      id: id,
      gymId: gymId,
      coachId: coachId,
      userId: userId,
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber,
      email: email,
      birthDate: birthDate,
      gender: gender,
      profileImageUrl: profileImageUrl,
      membership: membership,
      trainingProgramId: programId,
      lastVisitAt: lastVisitAt,
      createdAt: createdAt,
    );
  }
}
