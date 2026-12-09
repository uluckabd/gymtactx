import 'package:gymtactx/features/coach/lessons/model/coach_lesson_recipient.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson_type.dart';

class CoachLesson {
  const CoachLesson({
    required this.id,
    required this.gymId,
    required this.coachId,
    required this.name,
    required this.type,
    required this.durationMinutes,
    required this.createdAt,
    this.description = '',
    this.capacity = 1,
    this.isActive = true,
    this.recipient,
  });

  final String id;
  final String gymId;
  final String coachId;

  final String name;
  final String description;

  final CoachLessonType type;

  final int durationMinutes;
  final int capacity;

  final bool isActive;

  final DateTime createdAt;

  final CoachLessonRecipient? recipient;

  bool get isIndividual => type == CoachLessonType.individual;

  bool get isGroup => type == CoachLessonType.group;

  bool get isValid {
    if (id.trim().isEmpty ||
        gymId.trim().isEmpty ||
        coachId.trim().isEmpty ||
        name.trim().isEmpty ||
        durationMinutes <= 0) {
      return false;
    }

    if (isIndividual) {
      final student = recipient;

      return capacity == 1 &&
          student != null &&
          student.userId.trim().isNotEmpty &&
          student.memberId.trim().isNotEmpty &&
          student.username.trim().isNotEmpty &&
          student.firstName.trim().isNotEmpty &&
          student.lastName.trim().isNotEmpty;
    }

    return capacity >= 2 && recipient == null;
  }

  CoachLesson copyWith({
    String? name,
    String? description,
    int? durationMinutes,
    int? capacity,
    bool? isActive,
    CoachLessonRecipient? recipient,
  }) {
    return CoachLesson(
      id: id,
      gymId: gymId,
      coachId: coachId,
      name: name ?? this.name,
      description: description ?? this.description,
      type: type,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      capacity: capacity ?? this.capacity,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      recipient: recipient ?? this.recipient,
    );
  }
}
