import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/coach/members/controller/member_registration_controller.dart';
import 'package:gymtactx/features/coach/members/widget/registration/member_personal_information_step.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/members/controller/coach_members_controller.dart';
import 'package:gymtactx/features/members/model/member_registration_result.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/product/language/app_strings.dart';

void main() {
  late MemberRegistrationController registration;
  late CoachMembersController members;
  const strings = AppStrings();
  const gymId = 'gym_test';
  const coachId = 'coach_test';

  setUp(() {
    registration = MemberRegistrationController();
    members = CoachMembersController(gymId: gymId, coachId: coachId);
  });
  tearDown(() {
    registration.dispose();
    members.dispose();
  });

  MemberRegistrationResult createRegistration() {
    registration.firstNameController.text = '  Ada  ';
    registration.lastNameController.text = '  Kaya  ';
    registration.emailController.text = '  ada@example.com  ';
    registration.changeMembershipStartDate(DateTime(2026, 1, 20, 16));
    registration.changeMembershipMonths(2);
    return registration.createRegistration(
      gymId: gymId,
      coachId: coachId,
      trainerName: 'Antrenör',
      programName: 'Üye programı',
    );
  }

  test('Programsız kayıt üyeyi, üyeliği ve bağlantı kodunu ilişkilendirir', () {
    final result = createRegistration();
    final member = result.member;
    expect(member.fullName, 'Ada Kaya');
    expect(member.email, 'ada@example.com');
    expect(member.gymId, gymId);
    expect(member.coachId, coachId);
    expect(member.membership.memberId, member.id);
    expect(member.membership.gymId, gymId);
    expect(member.membership.durationMonths, 2);
    expect(member.membership.startDate, DateTime(2026, 1, 20));
    expect(member.membership.endDate, DateTime(2026, 3, 20));
    expect(member.trainingProgramId, isNull);
    expect(result.trainingProgram, isNull);
    expect(result.linkCode.memberId, member.id);
    expect(result.linkCode.gymId, gymId);
    expect(result.linkCode.code, registration.linkCode.value);
    expect(result.linkCode.isValid, isTrue);
    expect(members.addRegistration(result), isTrue);
    expect(members.addRegistration(result), isFalse);
    expect(members.members.value, [member]);
    expect(members.getMemberLinkCode(member.id), same(result.linkCode));
  });

  test('Programlı kayıt dolu günleri sıralar ve programı üyeye bağlar', () {
    registration.programBuilder.addDay();
    registration.programBuilder.addExercise(
      const Exercise(name: 'Squat', category: ExerciseCategory.strength),
    );
    registration.changeProgramDuration(6);
    final result = createRegistration();
    final program = result.trainingProgram!;
    expect(program.id, isNotNull);
    expect(result.member.trainingProgramId, program.id);
    expect(program.memberId, result.member.id);
    expect(program.gymId, gymId);
    expect(program.coachId, coachId);
    expect(program.durationWeeks, 6);
    expect(program.trainingDays.single.dayNumber, 1);
    expect(program.exercises, program.trainingDays.single.exercises);
    expect(members.addRegistration(result), isTrue);
    expect(members.getTrainingProgram(program.id!), same(program));
    expect(members.getMemberLinkCode(result.member.id), same(result.linkCode));
  });

  test('Geçersiz program veya başka üyeye ait kod kayıt bırakmaz', () {
    registration.programBuilder.addExercise(
      const Exercise(name: 'Squat', category: ExerciseCategory.strength),
    );
    final result = createRegistration();
    final programId = result.trainingProgram!.id!;
    final otherCode = createRegistration().linkCode;
    expect(
      members.addRegistration(
        MemberRegistrationResult(
          member: result.member,
          trainingProgram: result.trainingProgram,
          linkCode: otherCode,
        ),
      ),
      isFalse,
    );
    expect(
      members.addRegistration(
        MemberRegistrationResult(
          member: result.member,
          trainingProgram: TrainingProgram(
            id: programId,
            memberId: result.member.id,
            gymId: gymId,
            coachId: coachId,
            name: 'Boş program',
            trainerName: 'Antrenör',
            durationWeeks: 4,
            exercises: const [],
          ),
          linkCode: result.linkCode,
        ),
      ),
      isFalse,
    );
    expect(members.members.value, isEmpty);
    expect(members.getTrainingProgram(programId), isNull);
    expect(members.getMemberLinkCode(result.member.id), isNull);
    expect(members.addRegistration(result), isTrue);
  });

  test('Kayıt yenilenen bağlantı kodunu kullanır', () {
    final first = registration.linkCode.value;
    registration.regenerateLinkCode();
    final result = createRegistration();
    expect(result.linkCode.code, isNot(first));
    expect(result.linkCode.code, registration.linkCode.value);
  });

  testWidgets('Ad, soyad ve geçerli e-posta olmadan ilerlenemez', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: MemberPersonalInformationStep(controller: registration),
          ),
        ),
      ),
    );

    expect(registration.nextStep(), isFalse);
    await tester.pump();
    expect(find.text(strings.memberFirstNameRequired), findsOneWidget);
    expect(find.text(strings.memberLastNameRequired), findsOneWidget);
    expect(find.text(strings.memberEmailRequired), findsOneWidget);

    registration.firstNameController.text = 'Ada';
    registration.lastNameController.text = 'Kaya';
    registration.emailController.text = 'ada@';
    expect(registration.nextStep(), isFalse);
    expect(registration.currentStep.value, 0);
    await tester.pump();
    expect(find.text(strings.memberInvalidEmail), findsOneWidget);

    registration.emailController.text = 'ada@example.com';
    expect(registration.nextStep(), isTrue);
    expect(registration.currentStep.value, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
