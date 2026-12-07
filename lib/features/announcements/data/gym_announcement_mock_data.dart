import 'package:gymtactx/features/explore/model/gym_announcement.dart';
import 'package:gymtactx/features/announcements/model/announcement_status.dart';

class GymAnnouncementMockData {
  const GymAnnouncementMockData._();

  static List<GymAnnouncement> getAnnouncements(String gymId, String coachId) {
    final now = DateTime.now();

    return [
      GymAnnouncement(
        id: 'announcement_001',
        gymId: gymId,
        coachId: coachId,
        title: 'Kardiyo Alanı Bilgilendirmesi',
        summary: 'Kardiyo alanında teknik kontrol.',
        content:
            'Koşu bantlarından biri teknik kontrol nedeniyle geçici olarak kullanıma kapatılmıştır.',
        type: GymAnnouncementType.maintenance,
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now.subtract(const Duration(hours: 2)),
        publishedAt: now.subtract(const Duration(hours: 2)),
        status: AnnouncementStatus.published,
      ),
      GymAnnouncement(
        id: 'announcement_002',
        gymId: gymId,
        coachId: coachId,
        title: 'Salon Çalışma Saatleri',
        summary: 'Çalışma saatleri güncellendi.',
        content: 'Hafta içi salon kapanış saati 23:00 olarak güncellenmiştir.',
        type: GymAnnouncementType.general,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
        publishedAt: now.subtract(const Duration(days: 1)),
        status: AnnouncementStatus.published,
      ),
      GymAnnouncement(
        id: 'announcement_003',
        gymId: gymId,
        coachId: coachId,
        title: 'Üyelere Hatırlatma',
        summary: 'Ekipman kullanım kuralları.',
        content:
            'Antrenman sonrasında ekipmanların düzenli bırakılması rica olunur.',
        type: GymAnnouncementType.equipment,
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(days: 2)),
        publishedAt: now.subtract(const Duration(days: 2)),
        status: AnnouncementStatus.draft,
      ),
    ];
  }
}
