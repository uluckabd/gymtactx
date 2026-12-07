import 'package:gymtactx/features/announcements/model/announcement_status.dart';

class GymAnnouncement {
  const GymAnnouncement({
    required this.id,
    required this.gymId,
    required this.coachId,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.status = AnnouncementStatus.draft,
    this.publishedAt,
  });

  final String id;
  final String gymId;
  final String coachId;

  final String title;
  final String content;

  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? publishedAt;

  final AnnouncementStatus status;

  bool get isPublished => status == AnnouncementStatus.published;

  bool get isDraft => status == AnnouncementStatus.draft;

  bool get isArchived => status == AnnouncementStatus.archived;
}
