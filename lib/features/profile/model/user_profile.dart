import '../../achievements/model/achievement.dart';

class UserProfile {
  const UserProfile({
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.achievements,
    this.gymName,
    this.profileImageUrl,
  });

  final String username;
  final String firstName;
  final String lastName;
  final String? gymName;
  final String? profileImageUrl;

  final List<Achievement> achievements;

  String get fullName {
    return '$firstName $lastName'.trim();
  }

  bool get hasGymMembership {
    return gymName?.trim().isNotEmpty ?? false;
  }

  List<Achievement> get earnedAchievements {
    return achievements.where((achievement) => achievement.isEarned).toList();
  }

  int get earnedBadgeCount {
    return earnedAchievements.length;
  }

  int get totalBadgeCount {
    return achievements.length;
  }

  int get totalPoints {
    return achievements.fold<int>(
      0,
      (total, achievement) => total + achievement.points,
    );
  }

  List<Achievement> get latestAchievements {
    final List<Achievement> sortedAchievements = earnedAchievements;

    sortedAchievements.sort((first, second) {
      final DateTime firstDate = first.earnedDate ?? DateTime(1970);

      final DateTime secondDate = second.earnedDate ?? DateTime(1970);

      return secondDate.compareTo(firstDate);
    });

    return sortedAchievements.take(3).toList();
  }

  int get remainingBadgeCount {
    return earnedBadgeCount - latestAchievements.length;
  }
}
