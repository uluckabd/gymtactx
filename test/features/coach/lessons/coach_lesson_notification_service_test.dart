import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson_recipient.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson_type.dart';
import 'package:gymtactx/features/coach/lessons/service/coach_lesson_notification_service.dart';
import 'package:gymtactx/features/coach/lessons/service/coach_lesson_recipient_service.dart';

void main() {
  late CoachLessonNotificationService service;

  const recipient = CoachLessonRecipient(
    userId: 'user_1',
    memberId: 'member_1',
    username: 'ahmetyilmaz',
    firstName: 'Ahmet',
    lastName: 'Yılmaz',
  );

  CoachLesson createLesson({
    CoachLessonType type = CoachLessonType.individual,
    String gymId = 'gym_1',
    bool isActive = true,
  }) {
    return CoachLesson(
      id: 'lesson_${type.name}',
      gymId: gymId,
      coachId: 'coach_1',
      name: 'Fitness',
      type: type,
      durationMinutes: 45,
      capacity: type == CoachLessonType.individual ? 1 : 10,
      createdAt: DateTime(2026, 1, 1),
      isActive: isActive,
      recipient: type == CoachLessonType.individual ? recipient : null,
    );
  }

  setUp(() {
    service = CoachLessonNotificationService(gymId: 'gym_1');
  });

  group('Ders bildirimleri', () {
    test('Birebir ders bildirimi öğrenciye ulaşmalı', () {
      service.publishLessonCreated(createLesson());

      final notifications = service.getNotificationsForMember(
        gymId: 'gym_1',
        userId: 'user_1',
      );

      expect(notifications.length, 1);
    });

    test('Birebir ders bildirimi başka öğrenciye gitmemeli', () {
      service.publishLessonCreated(createLesson());

      final notifications = service.getNotificationsForMember(
        gymId: 'gym_1',
        userId: 'user_2',
      );

      expect(notifications, isEmpty);
    });

    test('Grup duyurusu aynı salondaki üyelere ulaşmalı', () {
      service.publishLessonCreated(createLesson(type: CoachLessonType.group));

      for (final userId in ['user_1', 'user_2', 'user_3']) {
        expect(
          service
              .getNotificationsForMember(gymId: 'gym_1', userId: userId)
              .length,
          1,
        );
      }
    });

    test('Başka salondaki üyeler duyuruyu görmemeli', () {
      service.publishLessonCreated(createLesson(type: CoachLessonType.group));

      expect(
        service.getNotificationsForMember(gymId: 'gym_2', userId: 'user_1'),
        isEmpty,
      );
    });

    test('Aynı ders için ikinci bildirim oluşturulmamalı', () {
      final lesson = createLesson();

      expect(service.publishLessonCreated(lesson), isTrue);
      expect(service.publishLessonCreated(lesson), isFalse);
    });

    test('Pasif ders için bildirim oluşturulmamalı', () {
      expect(
        service.publishLessonCreated(createLesson(isActive: false)),
        isFalse,
      );
    });

    test('Başka salona ait ders bildirimi reddedilmeli', () {
      expect(
        service.publishLessonCreated(createLesson(gymId: 'gym_2')),
        isFalse,
      );
    });
  });

  group('Öğrenci hesabı doğrulama', () {
    final recipientService = CoachLessonRecipientService(
      gymId: 'gym_1',
      recipients: const [recipient],
    );

    test('Doğru öğrenci bilgileri eşleşmeli', () {
      final result = recipientService.findRecipient(
        gymId: 'gym_1',
        username: 'ahmetyilmaz',
        firstName: 'Ahmet',
        lastName: 'Yılmaz',
      );

      expect(result?.userId, 'user_1');
    });

    test('Yanlış öğrenci bilgileri reddedilmeli', () {
      final result = recipientService.findRecipient(
        gymId: 'gym_1',
        username: 'ahmetyilmaz',
        firstName: 'Mehmet',
        lastName: 'Yılmaz',
      );

      expect(result, isNull);
    });

    test('Başka salon üzerinden doğrulama yapılmamalı', () {
      final result = recipientService.findRecipient(
        gymId: 'gym_2',
        username: 'ahmetyilmaz',
        firstName: 'Ahmet',
        lastName: 'Yılmaz',
      );

      expect(result, isNull);
    });
  });
}
