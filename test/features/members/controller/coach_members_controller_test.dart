import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/members/controller/coach_members_controller.dart';
import 'package:gymtactx/features/members/model/gym_member.dart';
import 'package:gymtactx/features/members/model/gym_membership.dart';
import 'package:gymtactx/features/members/model/member_filter.dart';
import 'package:gymtactx/features/members/model/membership_status.dart';
import 'package:gymtactx/features/program/model/training_program.dart';

void main() {
  late CoachMembersController controller;

  setUp(() {
    controller = CoachMembersController(gymId: 'gym_001', coachId: 'coach_001');

    controller.loadMembers();
  });

  tearDown(() {
    controller.dispose();
  });

  group('CoachMembersController testleri', () {
    test('Güncelleme üye ve arama listelerine yansır', () {
      final original = createTestMember();
      final updated = createTestMember(firstName: 'Yeni');
      expect(controller.updateMember(updated), isFalse);
      expect(controller.addMember(original), isTrue);
      controller.searchMembers('Yeni');
      expect(controller.filteredMembers.value, isEmpty);

      expect(controller.updateMember(updated), isTrue);
      expect(controller.members.value.first, same(updated));
      expect(controller.filteredMembers.value, [updated]);
      expect(controller.totalMemberCount, 7);
    });

    test('Başka salon veya antrenör mevcut üyeyi güncelleyemez', () {
      final original = createTestMember();
      final otherGym = createTestMember(gymId: 'gym_002');
      final otherCoach = createTestMember(coachId: 'coach_002');
      expect(controller.addMember(otherCoach), isFalse);
      expect(controller.addMember(original), isTrue);
      expect(controller.updateMember(otherGym), isFalse);
      expect(controller.updateMember(otherCoach), isFalse);
      expect(controller.members.value.first, same(original));
    });

    test('Süresi yaklaşan, dolan, dondurulan ve bekleyen üyeler seçilir', () {
      final pending = createTestMember(
        startDate: DateTime.now().add(const Duration(days: 10)),
      );
      expect(controller.addMember(pending), isTrue);
      final members = controller.members.value;
      final filters = {
        MemberFilter.expiringSoon: members.where(
          (member) => member.isExpiringSoon,
        ),
        MemberFilter.expired: members.where((member) => member.isExpired),
        MemberFilter.frozen: members.where(
          (member) => member.membership.status == MembershipStatus.frozen,
        ),
        MemberFilter.pending: [pending],
      };
      for (final entry in filters.entries) {
        controller.changeFilter(entry.key);
        expect(entry.value, isNotEmpty);
        expect(controller.filteredMembers.value, entry.value);
      }
    });

    test('Bağlantı kodu yenilenir ve son kod üyeye kaydedilir', () {
      final member = createTestMember();
      expect(controller.addMember(member), isTrue);
      final first = controller.regenerateMemberLinkCode(member.id)!;
      final next = controller.regenerateMemberLinkCode(member.id)!;

      expect(next.code, isNot(first.code));
      expect(next.memberId, member.id);
      expect(next.gymId, member.gymId);
      expect(next.isValid, isTrue);
      expect(controller.getMemberLinkCode(member.id), same(next));
    });

    test('Bağlı hesap ve bilinmeyen üye için kod oluşturulamaz', () {
      final linked = createTestMember(userId: 'user_test');
      expect(controller.addMember(linked), isTrue);
      expect(controller.regenerateMemberLinkCode(linked.id), isNull);
      expect(controller.getMemberLinkCode(linked.id), isNull);
      expect(controller.regenerateMemberLinkCode('missing'), isNull);
    });

    test('Üyeye program atanır ve aynı program güncellenir', () {
      final member = createTestMember();
      expect(controller.addMember(member), isTrue);
      TrainingProgram program({
        int weeks = 4,
        String id = 'program_test',
        String coachId = 'coach_001',
      }) => TrainingProgram(
        id: id,
        gymId: member.gymId,
        coachId: coachId,
        memberId: member.id,
        name: 'Test programı',
        trainerName: 'Antrenör',
        durationWeeks: weeks,
        exercises: const [
          Exercise(name: 'Squat', category: ExerciseCategory.strength),
        ],
      );

      final initial = program();
      final updated = program(weeks: 6);
      expect(controller.saveMemberProgram(initial), isTrue);
      expect(controller.members.value.first.trainingProgramId, initial.id);
      expect(controller.getTrainingProgram(initial.id!), same(initial));
      expect(controller.saveMemberProgram(updated), isTrue);
      expect(
        controller.saveMemberProgram(program(id: 'other_program')),
        isFalse,
      );
      expect(
        controller.saveMemberProgram(program(coachId: 'other_coach')),
        isFalse,
      );
      expect(controller.getTrainingProgram(initial.id!), same(updated));
      expect(
        controller.members.value.first.membership,
        same(member.membership),
      );
    });

    test('Mock üyeler yüklenmeli', () {
      expect(controller.members.value.length, 6);
      expect(controller.totalMemberCount, 6);
    });

    test('Aktif üye sayısı doğru olmalı', () {
      expect(controller.activeMemberCount, 4);
    });

    test('Süresi dolan üye sayısı doğru olmalı', () {
      expect(controller.expiredMemberCount, 1);
    });

    test('Dondurulmuş üye sayısı doğru olmalı', () {
      expect(controller.frozenMemberCount, 1);
    });

    test('Üye adına göre arama yapılmalı', () {
      controller.searchMembers('Ahmet');

      expect(controller.filteredMembers.value.length, 1);
      expect(controller.filteredMembers.value.first.firstName, 'Ahmet');
    });

    test('Türkçe karakter olmadan arama yapılabilmeli', () {
      controller.searchMembers('Yilmaz');

      expect(controller.filteredMembers.value.length, 1);
    });

    test('Üye ID ile arama yapılabilmeli', () {
      controller.searchMembers('member_001');

      expect(controller.filteredMembers.value.length, 1);
    });

    test('Olmayan üye arandığında liste boş olmalı', () {
      controller.searchMembers('OlmayanKullanici');

      expect(controller.filteredMembers.value, isEmpty);
    });

    test('Aktif üyeler filtrelenebilmeli', () {
      controller.changeFilter(MemberFilter.active);

      expect(controller.filteredMembers.value.length, 4);

      expect(
        controller.filteredMembers.value.every((member) => member.isActive),
        isTrue,
      );
    });

    test('Arama ve filtre birlikte çalışmalı', () {
      controller.changeFilter(MemberFilter.active);
      controller.searchMembers('Ahmet');

      expect(controller.filteredMembers.value.length, 1);
    });

    test('Filtre sıfırlandığında tüm üyeler gelmeli', () {
      controller.changeFilter(MemberFilter.expired);

      controller.changeFilter(MemberFilter.all);

      expect(controller.filteredMembers.value.length, 6);
    });

    test('Yeni üye eklenebilmeli', () {
      final member = createTestMember();

      final result = controller.addMember(member);

      expect(result, isTrue);
      expect(controller.totalMemberCount, 7);
    });

    test('Aynı üye ikinci kez eklenememeli', () {
      final member = createTestMember();

      controller.addMember(member);

      final result = controller.addMember(member);

      expect(result, isFalse);
      expect(controller.totalMemberCount, 7);
    });

    test('Başka salona ait üye eklenememeli', () {
      final member = createTestMember(gymId: 'gym_002');

      final result = controller.addMember(member);

      expect(result, isFalse);
      expect(controller.totalMemberCount, 6);
    });
  });
}

GymMember createTestMember({
  String gymId = 'gym_001',
  String coachId = 'coach_001',
  String firstName = 'Test',
  String? userId,
  DateTime? startDate,
}) {
  final now = DateTime.now();
  final start = startDate ?? now;

  return GymMember(
    id: 'test_member_001',
    gymId: gymId,
    coachId: coachId,
    firstName: firstName,
    userId: userId,
    lastName: 'Kullanıcı',
    createdAt: now,
    membership: GymMembership(
      id: 'test_membership_001',
      memberId: 'test_member_001',
      gymId: gymId,
      startDate: start,
      endDate: GymMembership.calculateEndDate(start, 3),
      durationMonths: 3,
    ),
  );
}
