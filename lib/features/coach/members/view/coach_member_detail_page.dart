import 'package:flutter/material.dart';
import '../../../athlete_intelligence/view/coach_athlete_intelligence_page.dart';
import 'package:gymtactx/features/members/model/gym_member.dart';
import 'package:gymtactx/features/members/widget/member_detail_header.dart';
import 'package:gymtactx/features/members/widget/member_membership_card.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/features/program/view/training_program_detail_page.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/widgets/app_information_tile.dart';

class CoachMemberDetailPage extends StatelessWidget {
  const CoachMemberDetailPage({
    super.key,
    required this.member,
    this.trainingProgram,
    this.onEditProgram,
    this.onOpenLinkCode,
  });

  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 20;

  final GymMember member;

  final TrainingProgram? trainingProgram;

  final Future<void> Function(BuildContext context)? onEditProgram;

  final VoidCallback? onOpenLinkCode;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.memberDetailTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(_padding),
          children: [
            _buildAnimatedSection(
              index: 0,
              child: MemberDetailHeader(member: member),
            ),
            CoachAnalysisLink(member.gymId,member.coachId,member:member),

            const SizedBox(height: _spacing),

            _buildAnimatedSection(
              index: 1,
              child: MemberMembershipCard(membership: member.membership),
            ),

            const SizedBox(height: _spacing),

            _buildAnimatedSection(
              index: 2,
              child: _buildProgramSection(context),
            ),

            const SizedBox(height: _spacing),

            _buildAnimatedSection(
              index: 3,
              child: _buildAccountSection(context),
            ),

            const SizedBox(height: _spacing),

            _buildAnimatedSection(
              index: 4,
              child: _buildTrackingSection(context),
            ),
          ],
        ),
      ),
    );
  }

  // Antrenman programı

  Widget _buildProgramSection(BuildContext context) {
    final hasProgram = trainingProgram != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AppInformationTile(
              icon: Icons.fitness_center_outlined,
              title: _strings.memberTrainingProgram,
              subtitle: hasProgram
                  ? _strings.memberProgramAssigned
                  : _strings.memberNoProgram,
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: hasProgram
                    ? () => _openTrainingProgram(context)
                    : onEditProgram == null
                    ? null
                    : () => onEditProgram!(context),
                icon: Icon(
                  hasProgram
                      ? Icons.visibility_outlined
                      : Icons.add_circle_outline,
                ),
                label: Text(
                  hasProgram
                      ? _strings.memberViewProgram
                      : _strings.memberCreateProgram,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openTrainingProgram(BuildContext context) {
    final program = trainingProgram;

    if (program == null) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (pageContext) {
          return TrainingProgramDetailPage(
            program: program,
            memberName: member.fullName,
            onEdit: onEditProgram == null
                ? null
                : () {
                    Navigator.of(pageContext).pop();

                    if (context.mounted) {
                      onEditProgram!(context);
                    }
                  },
          );
        },
      ),
    );
  }

  // Üyelik bağlantısı

  Widget _buildAccountSection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            AppInformationTile(
              icon: member.isAccountLinked ? Icons.link : Icons.link_off,
              title: _strings.memberLinkCodeTitle,
              subtitle: member.isAccountLinked
                  ? _strings.memberAccountLinked
                  : _strings.memberAccountNotLinked,
            ),

            if (!member.isAccountLinked) ...[
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onOpenLinkCode,
                  icon: const Icon(Icons.key_outlined),
                  label: Text(_strings.memberViewLinkCode),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // Üye takip işlemleri

  Widget _buildTrackingSection(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_strings.memberTracking, style: theme.textTheme.titleMedium),

        const SizedBox(height: 12),

        Card(
          child: Column(
            children: [
              AppInformationTile(
                icon: Icons.monitor_weight_outlined,
                title: _strings.memberBodyMeasurements,
              ),

              const Divider(height: 1),

              AppInformationTile(
                icon: Icons.history,
                title: _strings.memberWorkoutHistory,
              ),

              const Divider(height: 1),

              AppInformationTile(
                icon: Icons.calendar_today_outlined,
                title: _strings.memberVisitHistory,
              ),

              const Divider(height: 1),

              AppInformationTile(
                icon: Icons.edit_note,
                title: _strings.memberCoachNotes,
              ),

              const Divider(height: 1),

              AppInformationTile(
                icon: Icons.person_outline,
                title: _strings.memberPersonalInformation,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedSection({required int index, required Widget child}) {
    return FadeSlideAnimation(
      delay: AppAnimationDuration.staggerInterval * (index > 3 ? 3 : index),
      child: child,
    );
  }
}
