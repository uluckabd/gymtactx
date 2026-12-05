import '../../achievements/model/achievement.dart';

class UserProfile {
  UserProfile({
    required this.username,
    required this.firstName,
    required this.lastName,
    required List<Achievement> achievements,
    this.gymName,
    this.profileImageUrl,
  }) : achievements = List.unmodifiable(achievements);

  final String username;
  final String firstName;
  final String lastName;
  final String? gymName;
  final String? profileImageUrl;

  final List<Achievement> achievements;

  late final String fullName = '$firstName $lastName'.trim();

  late final bool hasGymMembership = gymName?.trim().isNotEmpty ?? false;

  late final List<Achievement> earnedAchievements = List.unmodifiable(
    achievements.where((achievement) => achievement.isEarned),
  );

  int get earnedBadgeCount => earnedAchievements.length;

  int get totalBadgeCount => achievements.length;

  late final int totalPoints = achievements.fold<int>(
    0,
    (total, achievement) => total + achievement.points,
  );

  late final List<Achievement> latestAchievements =
      _calculateLatestAchievements();

  int get remainingBadgeCount => earnedBadgeCount - latestAchievements.length;

  List<Achievement> _calculateLatestAchievements() {
    final sortedAchievements = [...earnedAchievements];
    final fallbackDate = DateTime(1970);

    sortedAchievements.sort((first, second) {
      final firstDate = first.earnedDate ?? fallbackDate;
      final secondDate = second.earnedDate ?? fallbackDate;

      return secondDate.compareTo(firstDate);
    });

    return List.unmodifiable(sortedAchievements.take(3));
  }
}
