import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/members/view/coach_member_detail_page.dart';
import 'package:gymtactx/features/coach/members/view/coach_member_registration_page.dart';
import 'package:gymtactx/features/members/controller/coach_members_controller.dart';
import 'package:gymtactx/features/members/model/gym_member.dart';
import 'package:gymtactx/features/members/model/member_filter.dart';
import 'package:gymtactx/features/members/model/member_registration_result.dart';
import 'package:gymtactx/features/members/widget/member_card.dart';
import 'package:gymtactx/features/members/widget/member_filter_bar.dart';
import 'package:gymtactx/features/members/widget/member_link_code_sheet.dart';
import 'package:gymtactx/features/members/widget/member_search_field.dart';
import 'package:gymtactx/features/members/widget/member_summary.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/features/program/view/training_program_editor_page.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachMembersPage extends StatefulWidget {
  const CoachMembersPage({
    super.key,
    required this.gymId,
    required this.coachId,
    required this.trainerName,
  });

  final String gymId;
  final String coachId;
  final String trainerName;

  @override
  State<CoachMembersPage> createState() => _CoachMembersPageState();
}

class _CoachMembersPageState extends State<CoachMembersPage>
    with AutomaticKeepAliveClientMixin {
  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 16;

  late final CoachMembersController _controller;

  final _searchController = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    _controller = CoachMembersController(
      gymId: widget.gymId,
      coachId: widget.coachId,
    );

    _controller.loadMembers();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: Text(_strings.coachMembersTitle)),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(_padding),
              sliver: SliverToBoxAdapter(child: _buildHeader()),
            ),

            _buildMemberList(),
            SliverToBoxAdapter(child: SizedBox(height: bottomInset + _padding)),
          ],
        ),
      ),
    );
  }

  // Üst bölüm

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSummary(),

        const SizedBox(height: _spacing),

        MemberSearchField(
          controller: _searchController,
          onChanged: _controller.searchMembers,
        ),

        const SizedBox(height: _spacing),

        _buildFilters(),

        const SizedBox(height: _spacing),

        _buildListTitle(),
      ],
    );
  }

  // Üye istatistikleri

  Widget _buildSummary() {
    return ListenableBuilder(
      listenable: _controller.members,
      child: _buildAddMemberButton(),
      builder: (context, child) {
        return MemberSummary(
          action: child,
          totalCount: _controller.totalMemberCount,
          activeCount: _controller.activeMemberCount,
          expiringSoonCount: _controller.expiringSoonMemberCount,
          expiredCount: _controller.expiredMemberCount,
        );
      },
    );
  }

  // Yeni üye ekle butonu

  Widget _buildAddMemberButton() {
    return SizedBox(
      width: double.infinity,
      height: 42,
      child: FilledButton.icon(
        onPressed: _openRegistration,
        icon: const Icon(Icons.person_add_alt_1, size: 20),
        label: Text(_strings.coachAddMember),
      ),
    );
  }

  // Üye filtreleri

  Widget _buildFilters() {
    return ValueListenableBuilder<MemberFilter>(
      valueListenable: _controller.selectedFilter,
      builder: (context, filter, child) {
        return MemberFilterBar(
          selectedFilter: filter,
          onChanged: _controller.changeFilter,
        );
      },
    );
  }

  // Liste başlığı

  Widget _buildListTitle() {
    return ListenableBuilder(
      listenable: _controller.filteredMembers,
      builder: (context, child) {
        final theme = Theme.of(context);

        return Row(
          children: [
            Expanded(
              child: Text(
                _strings.coachMemberList,
                style: theme.textTheme.titleMedium,
              ),
            ),

            Text(
              _strings.memberResultCount(
                _controller.filteredMembers.value.length,
              ),
              style: theme.textTheme.bodySmall,
            ),
          ],
        );
      },
    );
  }

  // Üye listesi

  Widget _buildMemberList() {
    return ValueListenableBuilder<List<GymMember>>(
      valueListenable: _controller.filteredMembers,
      builder: (context, members, child) {
        if (members.isEmpty) {
          return SliverFillRemaining(
            hasScrollBody: false,
            child: _buildEmptyState(context),
          );
        }

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: _padding),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final member = members[index];

              return Padding(
                key: ValueKey(member.id),
                padding: const EdgeInsets.only(bottom: 12),
                child: MemberCard(
                  member: member,
                  onTap: () => _openMemberDetail(member),
                ),
              );
            }, childCount: members.length),
          ),
        );
      },
    );
  }

  // Boş liste görünümü

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.person_search_outlined,
            size: 56,
            color: theme.colorScheme.onSurfaceVariant,
          ),

          const SizedBox(height: 16),

          Text(_strings.memberSearchEmpty, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }

  // Üye detay ekranı

  Future<void> _openMemberDetail(GymMember member) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          return ValueListenableBuilder<List<GymMember>>(
            valueListenable: _controller.members,
            builder: (context, members, child) {
              final currentMember = members.firstWhere(
                (item) => item.id == member.id,
                orElse: () => member,
              );

              final programId = currentMember.trainingProgramId;

              final program = programId == null
                  ? null
                  : _controller.getTrainingProgram(programId);

              return CoachMemberDetailPage(
                member: currentMember,
                trainingProgram: program,
                onEditProgram: (detailContext) {
                  return _openProgramEditor(detailContext, currentMember);
                },
                onOpenLinkCode: () {
                  _openLinkCode(context, currentMember);
                },
              );
            },
          );
        },
      ),
    );
  }

  // Yeni üye kaydı

  Future<void> _openRegistration() async {
    FocusScope.of(context).unfocus();

    final result = await Navigator.of(context).push<MemberRegistrationResult>(
      MaterialPageRoute<MemberRegistrationResult>(
        builder: (context) {
          return CoachMemberRegistrationPage(
            gymId: widget.gymId,
            coachId: widget.coachId,
            trainerName: widget.trainerName,
          );
        },
      ),
    );

    if (!mounted || result == null) return;

    final isSaved = _controller.addRegistration(result);

    if (isSaved) {
      _searchController.clear();
      _controller.searchMembers('');
      _controller.changeFilter(MemberFilter.all);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isSaved
              ? _strings.memberRegistrationSuccess
              : _strings.memberRegistrationError,
        ),
      ),
    );
  }
  // Program oluşturma ve düzenleme

  Future<void> _openProgramEditor(
    BuildContext detailContext,
    GymMember member,
  ) async {
    final programId = member.trainingProgramId;

    final existingProgram = programId == null
        ? null
        : _controller.getTrainingProgram(programId);

    final result = await Navigator.of(detailContext).push<TrainingProgram>(
      MaterialPageRoute<TrainingProgram>(
        builder: (context) {
          return TrainingProgramEditorPage(
            memberId: member.id,
            memberName: member.fullName,
            gymId: widget.gymId,
            coachId: widget.coachId,
            trainerName: widget.trainerName,
            existingProgram: existingProgram,
          );
        },
      ),
    );

    if (!mounted || !detailContext.mounted || result == null) {
      return;
    }

    final isSaved = _controller.saveMemberProgram(result);

    ScaffoldMessenger.of(detailContext).showSnackBar(
      SnackBar(
        content: Text(
          !isSaved
              ? _strings.programSaveError
              : existingProgram == null
              ? _strings.programCreateSuccess
              : _strings.programUpdateSuccess,
        ),
      ),
    );
  }

  Future<void> _openLinkCode(
    BuildContext detailContext,
    GymMember member,
  ) async {
    if (member.isAccountLinked) return;

    await MemberLinkCodeSheet.show(
      detailContext,
      initialCode: _controller.getMemberLinkCode(member.id),
      onRegenerate: () {
        return _controller.regenerateMemberLinkCode(member.id);
      },
    );
  }

  // Kaynakları temizleme

  @override
  void dispose() {
    _searchController.dispose();
    _controller.dispose();

    super.dispose();
  }
}
