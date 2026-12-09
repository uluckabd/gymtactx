import 'package:flutter/foundation.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson_type.dart';

class CoachLessonRepository extends ChangeNotifier {
  CoachLessonRepository({required this.gymId, required this.coachId});

  final String gymId;
  final String coachId;

  List<CoachLesson> _lessons = const [];

  List<CoachLesson> get lessons => _lessons;

  List<CoachLesson> get individualLessons =>
      getLessonsByType(CoachLessonType.individual);

  List<CoachLesson> get groupLessons => getLessonsByType(CoachLessonType.group);

  List<CoachLesson> getLessonsByType(CoachLessonType type) {
    return List.unmodifiable(_lessons.where((lesson) => lesson.type == type));
  }

  int getLessonCount(CoachLessonType type) {
    return getLessonsByType(type).length;
  }

  int getActiveLessonCount(CoachLessonType type) {
    return getLessonsByType(type).where((lesson) => lesson.isActive).length;
  }

  int getPassiveLessonCount(CoachLessonType type) {
    return getLessonsByType(type).where((lesson) => !lesson.isActive).length;
  }

  bool addLesson(CoachLesson lesson) {
    if (!_isValidLesson(lesson)) return false;

    if (_lessons.any((item) => item.id == lesson.id)) {
      return false;
    }

    _lessons = List.unmodifiable([..._lessons, lesson]);

    notifyListeners();

    return true;
  }

  bool updateLesson(CoachLesson lesson) {
    if (!_isValidLesson(lesson)) return false;

    final index = _lessons.indexWhere((item) => item.id == lesson.id);

    if (index == -1) return false;

    if (_lessons[index].type != lesson.type) {
      return false;
    }

    final updatedLessons = [..._lessons];

    updatedLessons[index] = lesson;

    _lessons = List.unmodifiable(updatedLessons);

    notifyListeners();

    return true;
  }

  bool removeLesson(String id) {
    if (!_lessons.any((lesson) => lesson.id == id)) {
      return false;
    }

    _lessons = List.unmodifiable(_lessons.where((lesson) => lesson.id != id));

    notifyListeners();

    return true;
  }

  CoachLesson? getLesson(String id) {
    for (final lesson in _lessons) {
      if (lesson.id == id) {
        return lesson;
      }
    }

    return null;
  }

  bool toggleLessonStatus(String id) {
    final lesson = getLesson(id);

    if (lesson == null) return false;

    return updateLesson(lesson.copyWith(isActive: !lesson.isActive));
  }

  bool _isValidLesson(CoachLesson lesson) {
    return lesson.isValid && lesson.gymId == gymId && lesson.coachId == coachId;
  }
}
