import 'package:gymtactx/features/coach/lessons/model/coach_lesson_recipient.dart';

class CoachLessonRecipientService {
  CoachLessonRecipientService({
    required this.gymId,
    required Iterable<CoachLessonRecipient> recipients,
  }) : _recipients = List.unmodifiable(recipients);

  final String gymId;

  final List<CoachLessonRecipient> _recipients;

  CoachLessonRecipient? findRecipient({
    required String gymId,
    required String username,
    required String firstName,
    required String lastName,
  }) {
    if (gymId != this.gymId) return null;

    final matches = _recipients.where(
      (recipient) =>
          _normalize(recipient.username) == _normalize(username) &&
          _normalize(recipient.firstName) == _normalize(firstName) &&
          _normalize(recipient.lastName) == _normalize(lastName),
    );

    if (matches.length != 1) return null;

    return matches.first;
  }

  String _normalize(String value) {
    return value.trim().replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
  }
}
