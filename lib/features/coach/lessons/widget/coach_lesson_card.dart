import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CoachLessonCard extends StatelessWidget {
  const CoachLessonCard({
    super.key,
    required this.lesson,
    required this.onToggleStatus,
    required this.onDelete,
    this.onEdit,
  });

  static const _strings = AppStrings();
  static const double _padding = 16;

  final CoachLesson lesson;

  final VoidCallback onToggleStatus;
  final VoidCallback onDelete;
  final VoidCallback? onEdit;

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

            if (lesson.recipient != null) ...[
              const Divider(height: 24),
              _buildStudentInformation(context),
            ],

            const Divider(height: 24),

            _buildActions(context),
          ],
        ),
      ),
    );
  }

  // Ders bilgileri

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            lesson.isIndividual ? LucideIcons.userRound : LucideIcons.users,
            color: theme.colorScheme.primary,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(lesson.name, style: theme.textTheme.titleMedium),

              const SizedBox(height: 4),

              Text(_lessonDescription, style: theme.textTheme.bodySmall),
            ],
          ),
        ),

        IconButton(
          onPressed: onEdit,
          tooltip: _strings.coachEditLesson,
          icon: const Icon(Icons.edit_outlined, size: 20),
        ),
      ],
    );
  }

  String get _lessonDescription {
    final duration = '${lesson.durationMinutes} ${_strings.coachLessonMinutes}';

    if (lesson.isIndividual) return duration;

    return '${lesson.capacity} ${_strings.coachLessonCapacity}'
        ' • $duration';
  }

  // Birebir ders öğrenci bilgileri

  Widget _buildStudentInformation(BuildContext context) {
    final theme = Theme.of(context);
    final recipient = lesson.recipient;

    if (recipient == null) {
      return const SizedBox.shrink();
    }

    return Row(
      children: [
        Icon(LucideIcons.userRound, color: theme.colorScheme.primary, size: 20),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(recipient.fullName, style: theme.textTheme.bodyMedium),
              Text('@${recipient.username}', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }

  // Aktiflik ve silme işlemleri

  Widget _buildActions(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Switch(value: lesson.isActive, onChanged: (_) => onToggleStatus()),

        const SizedBox(width: 8),

        Text(
          lesson.isActive
              ? _strings.coachActiveLessons
              : _strings.coachPassiveLessons,
          style: theme.textTheme.labelMedium?.copyWith(
            color: lesson.isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),

        const Spacer(),

        IconButton(
          onPressed: onDelete,
          tooltip: _strings.coachDeleteLesson,
          icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
        ),
      ],
    );
  }
}
