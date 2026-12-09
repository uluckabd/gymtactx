import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/coach/lessons/data/coach_lesson_repository.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson_recipient.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson_type.dart';

void main() {
  late CoachLessonRepository repository;

  const recipient = CoachLessonRecipient(
    userId: 'user_1',
    memberId: 'member_1',
    username: 'ahmetyilmaz',
    firstName: 'Ahmet',
    lastName: 'Yılmaz',
  );

  CoachLesson createLesson({
    String id = 'lesson_1',
    String gymId = 'gym_1',
    String coachId = 'coach_1',
    CoachLessonType type = CoachLessonType.individual,
    int duration = 45,
    int? capacity,
  }) {
    return CoachLesson(
      id: id,
      gymId: gymId,
      coachId: coachId,
      name: 'Fitness',
      type: type,
      durationMinutes: duration,
      capacity: capacity ?? (type == CoachLessonType.individual ? 1 : 10),
      createdAt: DateTime(2026, 1, 1),
      recipient: type == CoachLessonType.individual ? recipient : null,
    );
  }

  setUp(() {
    repository = CoachLessonRepository(gymId: 'gym_1', coachId: 'coach_1');
  });

  tearDown(() {
    repository.dispose();
  });

  group('CoachLessonRepository', () {
    test('Başlangıçta ders listesi boş olmalı', () {
      expect(repository.lessons, isEmpty);
    });

    test('Birebir ders eklenebilmeli', () {
      expect(repository.addLesson(createLesson()), isTrue);
      expect(repository.individualLessons.length, 1);
    });

    test('Grup dersi eklenebilmeli', () {
      final lesson = createLesson(type: CoachLessonType.group);

      expect(repository.addLesson(lesson), isTrue);
      expect(repository.groupLessons.length, 1);
    });

    test('Aynı ID ile ikinci ders eklenmemeli', () {
      final lesson = createLesson();

      repository.addLesson(lesson);

      expect(repository.addLesson(lesson), isFalse);
      expect(repository.lessons.length, 1);
    });

    test('Başka salona ait ders reddedilmeli', () {
      expect(repository.addLesson(createLesson(gymId: 'gym_2')), isFalse);
    });

    test('Başka antrenöre ait ders reddedilmeli', () {
      expect(repository.addLesson(createLesson(coachId: 'coach_2')), isFalse);
    });

    test('Geçersiz ders süresi reddedilmeli', () {
      expect(repository.addLesson(createLesson(duration: 0)), isFalse);
    });

    test('Grup dersi kapasitesi en az iki olmalı', () {
      expect(
        repository.addLesson(
          createLesson(type: CoachLessonType.group, capacity: 1),
        ),
        isFalse,
      );
    });

    test('Ders bilgileri güncellenebilmeli', () {
      final lesson = createLesson();

      repository.addLesson(lesson);

      final updated = lesson.copyWith(
        name: 'Kuvvet Antrenmanı',
        durationMinutes: 60,
      );

      expect(repository.updateLesson(updated), isTrue);
      expect(repository.getLesson(lesson.id)?.durationMinutes, 60);
      expect(repository.getLesson(lesson.id)?.name, 'Kuvvet Antrenmanı');
    });

    test('Ders aktif ve pasif yapılabilmeli', () {
      final lesson = createLesson();

      repository.addLesson(lesson);
      repository.toggleLessonStatus(lesson.id);

      expect(repository.getLesson(lesson.id)?.isActive, isFalse);

      repository.toggleLessonStatus(lesson.id);

      expect(repository.getLesson(lesson.id)?.isActive, isTrue);
    });

    test('Ders silinebilmeli', () {
      final lesson = createLesson();

      repository.addLesson(lesson);

      expect(repository.removeLesson(lesson.id), isTrue);
      expect(repository.lessons, isEmpty);
    });

    test('Aktif ve pasif ders sayıları doğru hesaplanmalı', () {
      repository.addLesson(createLesson(id: 'lesson_1'));

      repository.addLesson(
        createLesson(id: 'lesson_2').copyWith(isActive: false),
      );

      expect(repository.getActiveLessonCount(CoachLessonType.individual), 1);

      expect(repository.getPassiveLessonCount(CoachLessonType.individual), 1);
    });

    test('Ders listesi dışarıdan değiştirilememeli', () {
      repository.addLesson(createLesson());

      expect(() => repository.lessons.clear(), throwsUnsupportedError);
    });

    test('Ders eklenince dinleyicilere haber verilmeli', () {
      int notificationCount = 0;

      repository.addListener(() {
        notificationCount++;
      });

      repository.addLesson(createLesson());

      expect(notificationCount, 1);
    });
  });
}
