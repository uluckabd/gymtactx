import 'package:gymtactx/features/members/model/gym_member.dart';
import 'package:gymtactx/features/members/model/member_link_code.dart';
import 'package:gymtactx/features/program/model/training_program.dart';

class MemberRegistrationResult {
  const MemberRegistrationResult({
    required this.member,
    required this.linkCode,
    this.trainingProgram,
  });

  final GymMember member;
  final MemberLinkCode linkCode;
  final TrainingProgram? trainingProgram;
}
