import 'package:gymtactx/features/coach/lessons/model/coach_lesson_recipient.dart';

class CoachLessonRecipientMockData {
  CoachLessonRecipientMockData._();

  static const List<CoachLessonRecipient> recipients = [
    CoachLessonRecipient(
      userId: 'demo_user_001',
      memberId: 'demo_member_001',
      username: 'ahmetyilmaz',
      firstName: 'Ahmet',
      lastName: 'Yılmaz',
    ),
    CoachLessonRecipient(
      userId: 'demo_user_002',
      memberId: 'demo_member_002',
      username: 'mehmetkaya',
      firstName: 'Mehmet',
      lastName: 'Kaya',
    ),
    CoachLessonRecipient(
      userId: 'demo_user_003',
      memberId: 'demo_member_003',
      username: 'zeynepdemir',
      firstName: 'Zeynep',
      lastName: 'Demir',
    ),
  ];
}
