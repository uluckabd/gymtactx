import 'package:flutter/foundation.dart';
import 'package:gymtactx/features/members/data/gym_member_mock_data.dart';
import 'package:gymtactx/features/members/data/member_link_code_generator.dart';
import 'package:gymtactx/features/members/model/gym_member.dart';
import 'package:gymtactx/features/members/model/member_filter.dart';
import 'package:gymtactx/features/members/model/member_link_code.dart';
import 'package:gymtactx/features/members/model/member_registration_result.dart';
import 'package:gymtactx/features/members/model/membership_status.dart';
import 'package:gymtactx/features/program/model/training_program.dart';

class CoachMembersController {
  CoachMembersController({required this.gymId, required this.coachId});

  final String gymId;
  final String coachId;

  final _members = ValueNotifier<List<GymMember>>(const []);

  final _filteredMembers = ValueNotifier<List<GymMember>>(const []);

  final _selectedFilter = ValueNotifier<MemberFilter>(MemberFilter.all);

  final _searchQuery = ValueNotifier<String>('');
  final _trainingPrograms = <String, TrainingProgram>{};

  final _memberLinkCodes = <String, MemberLinkCode>{};

  // Dışarıya açılan dinlenebilir değerler

  ValueListenable<List<GymMember>> get members => _members;

  ValueListenable<List<GymMember>> get filteredMembers => _filteredMembers;

  ValueListenable<MemberFilter> get selectedFilter => _selectedFilter;

  ValueListenable<String> get searchQuery => _searchQuery;

  // Üye istatistikleri

  int get totalMemberCount => _members.value.length;

  int get activeMemberCount => _members.value.where((member) {
    return member.isActive;
  }).length;

  int get expiringSoonMemberCount => _members.value.where((member) {
    return member.isExpiringSoon;
  }).length;

  int get expiredMemberCount => _members.value.where((member) {
    return member.isExpired;
  }).length;

  int get frozenMemberCount => _members.value.where((member) {
    return member.membership.status == MembershipStatus.frozen;
  }).length;

  // Mock verileri yükleme

  void loadMembers() {
    _members.value = List.unmodifiable(
      GymMemberMockData.getMembers(gymId, coachId),
    );

    _applyFilters();
  }

  // Üye arama

  void searchMembers(String query) {
    if (_searchQuery.value == query) return;

    _searchQuery.value = query;

    _applyFilters();
  }

  // Filtre değiştirme

  void changeFilter(MemberFilter filter) {
    if (_selectedFilter.value == filter) return;

    _selectedFilter.value = filter;

    _applyFilters();
  }

  // Arama ve filtreyi birlikte uygulama

  void _applyFilters() {
    final query = _normalizeText(_searchQuery.value.trim());

    final filter = _selectedFilter.value;

    final result = _members.value.where((member) {
      final matchesFilter = _matchesFilter(member, filter);

      final matchesSearch =
          query.isEmpty ||
          _normalizeText(member.fullName).contains(query) ||
          _normalizeText(member.id).contains(query);

      return matchesFilter && matchesSearch;
    }).toList();

    _filteredMembers.value = List.unmodifiable(result);
  }

  // Üyelik durumuna göre filtreleme

  bool _matchesFilter(GymMember member, MemberFilter filter) {
    switch (filter) {
      case MemberFilter.all:
        return true;

      case MemberFilter.active:
        return member.isActive;

      case MemberFilter.expiringSoon:
        return member.isExpiringSoon;

      case MemberFilter.expired:
        return member.isExpired;

      case MemberFilter.frozen:
        return member.membership.status == MembershipStatus.frozen;

      case MemberFilter.pending:
        return member.membership.status == MembershipStatus.pending;
    }
  }

  // Türkçe karakter uyumlu arama

  String _normalizeText(String value) {
    return value
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .toLowerCase()
        .replaceAll('ı', 'i')
        .replaceAll('ş', 's')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c');
  }

  // Yeni üye ekleme

  bool addMember(GymMember member) {
    if (member.gymId != gymId ||
        member.coachId != coachId ||
        member.membership.gymId != gymId ||
        member.membership.memberId != member.id) {
      return false;
    }

    final alreadyExists = _members.value.any((item) => item.id == member.id);

    if (alreadyExists) return false;

    _members.value = List.unmodifiable([member, ..._members.value]);

    _applyFilters();

    return true;
  }

  bool addRegistration(MemberRegistrationResult result) {
    final member = result.member;
    final program = result.trainingProgram;
    final linkCode = result.linkCode;

    if (linkCode.memberId != member.id ||
        linkCode.gymId != gymId ||
        !linkCode.isValid) {
      return false;
    }

    final codeExists = _memberLinkCodes.values.any(
      (item) => item.code == linkCode.code,
    );

    if (codeExists) return false;

    if (member.trainingProgramId != program?.id) {
      return false;
    }

    if (program != null) {
      final programId = program.id;
      if (programId == null ||
          program.gymId != gymId ||
          program.coachId != coachId ||
          program.memberId != member.id ||
          program.totalExerciseCount == 0 ||
          program.durationWeeks <= 0 ||
          _trainingPrograms.containsKey(programId)) {
        return false;
      }

      _trainingPrograms[programId] = program;
    }

    if (_memberLinkCodes.containsKey(member.id)) {
      if (program != null) {
        _trainingPrograms.remove(program.id);
      }

      return false;
    }

    _memberLinkCodes[member.id] = linkCode;

    if (!addMember(member)) {
      _memberLinkCodes.remove(member.id);

      if (program != null) {
        _trainingPrograms.remove(program.id);
      }

      return false;
    }

    return true;
  }

  TrainingProgram? getTrainingProgram(String programId) {
    return _trainingPrograms[programId];
  }

  MemberLinkCode? getMemberLinkCode(String memberId) {
    return _memberLinkCodes[memberId];
  }

  // Mevcut üyeyi güncelleme

  bool updateMember(GymMember member) {
    if (member.gymId != gymId ||
        member.coachId != coachId ||
        member.membership.gymId != gymId ||
        member.membership.memberId != member.id) {
      return false;
    }

    final index = _members.value.indexWhere((item) => item.id == member.id);

    if (index == -1) return false;

    final updatedMembers = [..._members.value];

    updatedMembers[index] = member;

    _members.value = List.unmodifiable(updatedMembers);

    _applyFilters();

    return true;
  }

  bool saveMemberProgram(TrainingProgram program) {
    final programId = program.id;

    if (programId == null ||
        program.memberId == null ||
        program.gymId != gymId ||
        program.coachId != coachId ||
        program.totalExerciseCount == 0 ||
        program.durationWeeks <= 0) {
      return false;
    }

    final index = _members.value.indexWhere(
      (member) => member.id == program.memberId,
    );

    if (index == -1) return false;

    final member = _members.value[index];

    final previousProgram = _trainingPrograms[programId];

    if (previousProgram != null && previousProgram.memberId != member.id) {
      return false;
    }

    final currentProgramId = member.trainingProgramId;

    if (currentProgramId != null &&
        currentProgramId != programId &&
        _trainingPrograms.containsKey(currentProgramId)) {
      return false;
    }

    _trainingPrograms[programId] = program;

    final updatedMember = member.withTrainingProgram(programId);

    if (!updateMember(updatedMember)) {
      if (previousProgram == null) {
        _trainingPrograms.remove(programId);
      } else {
        _trainingPrograms[programId] = previousProgram;
      }

      return false;
    }

    return true;
  }

  MemberLinkCode? regenerateMemberLinkCode(String memberId) {
    final index = _members.value.indexWhere((member) => member.id == memberId);

    if (index == -1) return null;

    final member = _members.value[index];

    if (member.isAccountLinked ||
        member.gymId != gymId ||
        member.coachId != coachId) {
      return null;
    }

    String code;

    do {
      code = MemberLinkCodeGenerator.generate();
    } while (_memberLinkCodes.values.any((item) => item.code == code));

    final linkCode = MemberLinkCodeGenerator.create(
      memberId: memberId,
      gymId: gymId,
      code: code,
    );

    _memberLinkCodes[memberId] = linkCode;

    return linkCode;
  }

  // Kaynakları temizleme

  void dispose() {
    _members.dispose();
    _filteredMembers.dispose();
    _selectedFilter.dispose();
    _searchQuery.dispose();
  }
}
