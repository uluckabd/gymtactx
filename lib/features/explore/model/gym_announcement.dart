import '../../../product/language/app_strings.dart';

enum GymAnnouncementType {
  general,
  equipment,
  event,
  maintenance,
  campaign,
  important,
}

extension GymAnnouncementTypeExtension on GymAnnouncementType {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case GymAnnouncementType.general:
        return strings.announcement;

      case GymAnnouncementType.equipment:
        return strings.equipment;

      case GymAnnouncementType.event:
        return strings.event;

      case GymAnnouncementType.maintenance:
        return strings.maintenance;

      case GymAnnouncementType.campaign:
        return strings.campaign;

      case GymAnnouncementType.important:
        return strings.importantAnnouncement;
    }
  }
}

class GymAnnouncement {
  const GymAnnouncement({
    required this.id,
    required this.gymId,
    required this.title,
    required this.summary,
    required this.content,
    required this.type,
    required this.publishedAt,
    this.imagePath,
  });

  final String id;
  final String gymId;

  final String title;
  final String summary;
  final String content;

  final GymAnnouncementType type;
  final DateTime publishedAt;

  final String? imagePath;

  bool get isImportant => type == GymAnnouncementType.important;
}
