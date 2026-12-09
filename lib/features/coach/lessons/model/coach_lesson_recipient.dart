class CoachLessonRecipient {
  const CoachLessonRecipient({
    required this.userId,
    required this.memberId,
    required this.username,
    required this.firstName,
    required this.lastName,
  });

  final String userId;
  final String memberId;
  final String username;
  final String firstName;
  final String lastName;

  String get fullName => '$firstName $lastName'.trim();
}
