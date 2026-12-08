import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/features/members/data/member_link_code_generator.dart';
import 'package:gymtactx/features/members/model/gym_member.dart';
import 'package:gymtactx/features/members/model/member_gender.dart';
import 'package:gymtactx/features/members/model/gym_membership.dart';
import 'package:gymtactx/features/members/model/member_registration_result.dart';
import 'package:gymtactx/features/program/controller/training_program_builder_controller.dart';
import 'package:gymtactx/features/program/model/training_program.dart';

class MemberRegistrationController {
  MemberRegistrationController();

  static const int totalSteps = 3;
  final _linkCode = ValueNotifier<String>(MemberLinkCodeGenerator.generate());

  ValueListenable<String> get linkCode => _linkCode;

  final personalInformationKey = GlobalKey<FormState>();

  final firstNameController = TextEditingController();
  final lastNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final firstNameFocusNode = FocusNode();
  final lastNameFocusNode = FocusNode();
  final emailFocusNode = FocusNode();

  final _currentStep = ValueNotifier<int>(0);

  final _gender = ValueNotifier<MemberGender>(MemberGender.unspecified);

  final _birthDate = ValueNotifier<DateTime?>(null);

  final _membershipMonths = ValueNotifier<int>(3);

  final _membershipStartDate = ValueNotifier<DateTime>(
    DateUtils.dateOnly(DateTime.now()),
  );
  final programBuilder = TrainingProgramBuilderController();

  // Dinlenebilir değerler

  ValueListenable<int> get currentStep => _currentStep;

  ValueListenable<MemberGender> get gender => _gender;

  ValueListenable<DateTime?> get birthDate => _birthDate;

  ValueListenable<int> get membershipMonths => _membershipMonths;

  ValueListenable<DateTime> get membershipStartDate => _membershipStartDate;

  // Üye bilgileri

  String get firstName => firstNameController.text.trim();

  String get lastName => lastNameController.text.trim();

  String get fullName => '$firstName $lastName'.trim();

  String get phoneNumber => phoneController.text.trim();

  String get email => emailController.text.trim();
  final _programDurationWeeks = ValueNotifier<int>(4);

  ValueListenable<int> get programDurationWeeks => _programDurationWeeks;

  void changeProgramDuration(int weeks) {
    if (weeks <= 0) return;

    _programDurationWeeks.value = weeks;
  }

  // Üyelik bitiş tarihi

  DateTime get membershipEndDate => GymMembership.calculateEndDate(
    _membershipStartDate.value,
    _membershipMonths.value,
  );

  // Aşamalar arası geçiş

  bool get isFirstStep => _currentStep.value == 0;

  bool get isLastStep => _currentStep.value == totalSteps - 1;

  bool nextStep() {
    if (isLastStep) return false;

    if (isFirstStep) {
      final isValid = personalInformationKey.currentState?.validate() ?? false;

      if (!isValid) return false;
    }

    _currentStep.value++;

    return true;
  }

  void previousStep() {
    if (isFirstStep) return;

    _currentStep.value--;
  }

  // Kişisel bilgi güncellemeleri

  void changeGender(MemberGender value) {
    _gender.value = value;
  }

  void changeBirthDate(DateTime? value) {
    _birthDate.value = value;
  }

  // Üyelik bilgisi güncellemeleri

  void changeMembershipMonths(int months) {
    if (months <= 0) return;

    _membershipMonths.value = months;
  }

  void changeMembershipStartDate(DateTime date) {
    _membershipStartDate.value = DateUtils.dateOnly(date);
  }

  void regenerateLinkCode() {
    _linkCode.value = MemberLinkCodeGenerator.generate();
  }

  // Kaynakları temizleme

  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    phoneController.dispose();
    emailController.dispose();

    _currentStep.dispose();
    _gender.dispose();
    _birthDate.dispose();
    _membershipMonths.dispose();
    _membershipStartDate.dispose();
    programBuilder.dispose();
    _linkCode.dispose();
    _programDurationWeeks.dispose();
    firstNameFocusNode.dispose();
    lastNameFocusNode.dispose();
    emailFocusNode.dispose();
  }

  MemberRegistrationResult createRegistration({
    required String gymId,
    required String coachId,
    required String trainerName,
    required String programName,
  }) {
    final now = DateTime.now();

    final memberId = _generateId('member');

    final trainingDays = programBuilder.trainingDays.value
        .where((day) => !day.isEmpty)
        .toList();

    final normalizedDays = [
      for (int i = 0; i < trainingDays.length; i++)
        trainingDays[i].copyWith(dayNumber: i + 1),
    ];

    final programId = normalizedDays.isEmpty ? null : _generateId('program');

    final membership = GymMembership(
      id: _generateId('membership'),
      memberId: memberId,
      gymId: gymId,
      startDate: membershipStartDate.value,
      endDate: membershipEndDate,
      durationMonths: membershipMonths.value,
    );

    final member = GymMember(
      id: memberId,
      gymId: gymId,
      coachId: coachId,
      firstName: firstName,
      lastName: lastName,
      phoneNumber: phoneNumber.isEmpty ? null : phoneNumber,
      email: email.isEmpty ? null : email,
      birthDate: birthDate.value,
      gender: gender.value,
      membership: membership,
      trainingProgramId: programId,
      createdAt: now,
    );

    final program = programId == null
        ? null
        : TrainingProgram(
            id: programId,
            gymId: gymId,
            coachId: coachId,
            memberId: memberId,
            name: programName,
            trainerName: trainerName,
            durationWeeks: programDurationWeeks.value,
            goal: programBuilder.selectedGoal.value,
            trainingDays: List.unmodifiable(normalizedDays),
            exercises: List.unmodifiable(
              normalizedDays.expand((day) => day.exercises),
            ),
          );

    final memberLinkCode = MemberLinkCodeGenerator.create(
      memberId: memberId,
      gymId: gymId,
      code: linkCode.value,
    );

    return MemberRegistrationResult(
      member: member,
      trainingProgram: program,
      linkCode: memberLinkCode,
    );
  }

  String _generateId(String prefix) {
    final random = Random.secure();

    final value = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();

    return '${prefix}_$value';
  }
}
