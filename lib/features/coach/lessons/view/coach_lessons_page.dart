import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/lessons/data/coach_lesson_recipient_mock_data.dart';
import 'package:gymtactx/features/coach/lessons/data/coach_lesson_repository.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson_type.dart';
import 'package:gymtactx/features/coach/lessons/service/coach_lesson_notification_service.dart';
import 'package:gymtactx/features/coach/lessons/service/coach_lesson_recipient_service.dart';
import 'package:gymtactx/features/coach/lessons/view/coach_lesson_editor_page.dart';
import 'package:gymtactx/features/coach/lessons/widget/coach_lesson_card.dart';
import 'package:gymtactx/features/notifications/widget/notification_item.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachLessonsPage extends StatelessWidget {
  const CoachLessonsPage({
    super.key,
    required this.type,
    required this.repository,
    this.onAdd,
    this.onEdit,
    required this.notificationService,
  });

  static const _strings = AppStrings();
  static const double _padding = 16;
  static const double _spacing = 12;

  final CoachLessonType type;
  final CoachLessonRepository repository;
  final CoachLessonNotificationService notificationService;

  final VoidCallback? onAdd;
  final ValueChanged<CoachLesson>? onEdit;

  bool get _isIndividual => type == CoachLessonType.individual;

  String get _title => _isIndividual
      ? _strings.coachIndividualLessons
      : _strings.coachGroupLessons;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_title),
        actions: [
          IconButton(
            onPressed: () => _openNotificationPreview(context),
            tooltip: _strings.coachNotificationPreview,
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: repository,
          builder: (context, child) {
            final lessons = repository.getLessonsByType(type);

            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(_padding),
                    child: _buildSummary(context),
                  ),
                ),

                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: _padding,
                      vertical: 8,
                    ),
                    child: Text(
                      _strings.coachMyLessons,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ),

                if (lessons.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _buildEmptyState(context),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(_padding),
                    sliver: SliverList.builder(
                      itemCount: lessons.length,
                      itemBuilder: (context, index) {
                        final lesson = lessons[index];

                        return Padding(
                          key: ValueKey(lesson.id),
                          padding: const EdgeInsets.only(bottom: _spacing),
                          child: CoachLessonCard(
                            lesson: lesson,
                            onEdit: () {
                              if (onEdit != null) {
                                onEdit!(lesson);
                              } else {
                                _openEditor(context, lesson: lesson);
                              }
                            },
                            onToggleStatus: () {
                              repository.toggleLessonStatus(lesson.id);
                            },
                            onDelete: () {
                              _deleteLesson(context, lesson);
                            },
                          ),
                        );
                      },
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Ders istatistikleri

  Widget _buildSummary(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          children: [
            Row(
              children: [
                _buildStatistic(
                  context,
                  repository.getLessonCount(type),
                  _strings.coachTotalLessons,
                ),

                _buildStatistic(
                  context,
                  repository.getActiveLessonCount(type),
                  _strings.coachActiveLessons,
                ),

                _buildStatistic(
                  context,
                  repository.getPassiveLessonCount(type),
                  _strings.coachPassiveLessons,
                ),
              ],
            ),

            const Divider(height: 24),

            SizedBox(
              width: double.infinity,
              height: 44,
              child: FilledButton.icon(
                onPressed: onAdd ?? () => _openEditor(context),
                icon: const Icon(Icons.add),
                label: Text(_strings.coachAddLesson),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatistic(BuildContext context, int count, String title) {
    final theme = Theme.of(context);

    return Expanded(
      child: Column(
        children: [
          Text(
            count.toString(),
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),

          const SizedBox(height: 4),

          Text(title, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }

  // Boş liste

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.event_note_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),

          const SizedBox(height: 12),

          Text(_strings.coachEmptyLessons),
        ],
      ),
    );
  }

  Future<void> _openEditor(BuildContext context, {CoachLesson? lesson}) async {
    final recipientService = CoachLessonRecipientService(
      gymId: repository.gymId,
      recipients: CoachLessonRecipientMockData.recipients,
    );

    final result = await Navigator.of(context).push<CoachLesson>(
      MaterialPageRoute<CoachLesson>(
        builder: (context) => CoachLessonEditorPage(
          gymId: repository.gymId,
          coachId: repository.coachId,
          type: type,
          recipientService: recipientService,
          lesson: lesson,
        ),
      ),
    );

    if (!context.mounted || result == null) return;

    final isSaved = lesson == null
        ? repository.addLesson(result)
        : repository.updateLesson(result);

    bool notificationPrepared = false;

    if (isSaved && lesson == null) {
      notificationPrepared = notificationService.publishLessonCreated(result);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          !isSaved
              ? _strings.coachLessonSaveError
              : notificationPrepared
              ? _strings.coachNotificationPrepared
              : lesson == null
              ? _strings.coachLessonCreated
              : _strings.coachLessonUpdated,
        ),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          !isSaved
              ? _strings.coachLessonSaveError
              : lesson == null
              ? _strings.coachLessonCreated
              : _strings.coachLessonUpdated,
        ),
      ),
    );
  }

  Future<void> _openNotificationPreview(BuildContext context) async {
    final recipients = CoachLessonRecipientMockData.recipients;

    final recipientIndex = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return SimpleDialog(
          title: Text(_strings.coachSelectPreviewStudent),
          children: List.generate(recipients.length, (index) {
            final recipient = recipients[index];

            return SimpleDialogOption(
              onPressed: () {
                Navigator.of(dialogContext).pop(index);
              },
              child: Text(recipient.fullName),
            );
          }),
        );
      },
    );

    if (!context.mounted || recipientIndex == null) {
      return;
    }

    final recipient = recipients[recipientIndex];

    final notifications = notificationService.getNotificationsForMember(
      gymId: repository.gymId,
      userId: recipient.userId,
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(recipient.fullName),
          content: SizedBox(
            width: double.maxFinite,
            height: 300,
            child: notifications.isEmpty
                ? Center(
                    child: Text(
                      _strings.coachNoLessonNotifications,
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notification = notifications[index];

                      return NotificationItem(
                        notification: notification,
                        onTap: () {
                          showDialog<void>(
                            context: dialogContext,
                            builder: (context) {
                              return AlertDialog(
                                title: Text(notification.title),
                                content: Text(notification.message),
                                actions: [
                                  TextButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    child: Text(_strings.coachClosePreview),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      );
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(_strings.coachClosePreview),
            ),
          ],
        );
      },
    );
  }

  // Silme onayı

  Future<void> _deleteLesson(BuildContext context, CoachLesson lesson) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_strings.coachDeleteLesson),
          content: Text(_strings.coachDeleteLessonConfirmation),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(_strings.coachCancelAction),
            ),

            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(_strings.coachConfirmDelete),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    repository.removeLesson(lesson.id);
  }
}
