import 'package:flutter/material.dart';
import 'package:gymtactx/features/program_requests/model/program_request.dart';
import 'package:gymtactx/features/program_requests/model/program_request_goal.dart';
import 'package:gymtactx/features/program_requests/model/program_request_status.dart';
import 'package:gymtactx/features/program_requests/model/training_experience_level.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/widgets/app_profile_avatar.dart';

class ProgramRequestCard extends StatelessWidget {
  const ProgramRequestCard({super.key, required this.request, this.onTap});

  final ProgramRequest request;
  final VoidCallback? onTap;

  static const _strings = AppStrings();
  static const double _padding = 16;
  static const double _spacing = 12;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),

            const SizedBox(height: _spacing),
            const Divider(),
            const SizedBox(height: _spacing),

            _buildInformationRow(
              context,
              icon: Icons.track_changes_rounded,
              title: _strings.programRequestGoal,
              value: _goalTitle,
            ),

            const SizedBox(height: _spacing),

            _buildInformationRow(
              context,
              icon: Icons.bar_chart_rounded,
              title: _strings.programRequestExperience,
              value: _experienceTitle,
            ),

            const SizedBox(height: _spacing),

            _buildInformationRow(
              context,
              icon: Icons.calendar_month_outlined,
              title: _strings.programRequestWeeklyDays,
              value: _strings.programRequestDays(request.daysPerWeek),
            ),

            const SizedBox(height: 16),

            _buildActionButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        AppProfileAvatar(
          size: 46,
          child: Center(
            child: Text(
              _initials,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        const SizedBox(width: _spacing),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                request.memberName,
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 4),

              Text(_createdTime, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInformationRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 21, color: theme.colorScheme.primary),

        const SizedBox(width: 8),

        Expanded(child: Text(title, style: theme.textTheme.bodySmall)),

        const SizedBox(width: 8),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(onPressed: onTap, child: Text(_actionTitle)),
    );
  }

  String get _initials {
    final parts = request.memberName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();

    if (parts.isEmpty) return '';

    return parts.take(2).map((part) => part[0].toUpperCase()).join();
  }

  String get _createdTime {
    final difference = DateTime.now().difference(request.createdAt);

    if (difference.inDays >= 1) {
      return _strings.daysAgoLabel(difference.inDays);
    }

    if (difference.inHours >= 1) {
      return _strings.hoursAgoLabel(difference.inHours);
    }

    return _strings.minutesAgoLabel(
      difference.isNegative ? 0 : difference.inMinutes,
    );
  }

  String get _goalTitle {
    switch (request.goal) {
      case ProgramRequestGoal.weightLoss:
        return _strings.programGoalWeightLoss;

      case ProgramRequestGoal.muscleGain:
        return _strings.programGoalMuscleGain;

      case ProgramRequestGoal.strengthGain:
        return _strings.programGoalStrengthGain;

      case ProgramRequestGoal.endurance:
        return _strings.programGoalEndurance;

      case ProgramRequestGoal.generalFitness:
        return _strings.programGoalGeneralFitness;
    }
  }

  String get _experienceTitle {
    switch (request.experienceLevel) {
      case TrainingExperienceLevel.beginner:
        return _strings.programExperienceBeginner;

      case TrainingExperienceLevel.intermediate:
        return _strings.programExperienceIntermediate;

      case TrainingExperienceLevel.advanced:
        return _strings.programExperienceAdvanced;
    }
  }

  String get _actionTitle {
    switch (request.status) {
      case ProgramRequestStatus.pending:
        return _strings.programRequestReview;

      case ProgramRequestStatus.inProgress:
        return _strings.programRequestContinue;

      case ProgramRequestStatus.completed:
        return _strings.programRequestView;

      case ProgramRequestStatus.rejected:
      case ProgramRequestStatus.cancelled:
        return _strings.programRequestView;
    }
  }
}
