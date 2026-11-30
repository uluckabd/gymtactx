enum AchievementType {
  workout,
  streak,
  personalRecord,
  workoutDuration,
  bodyMeasurement,
  personalGoal,
}

enum AchievementTier { bronze, silver, gold, platinum }

enum AchievementFilter { all, earned, locked }

class Achievement {
  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.tier,
    required this.target,
    required this.currentValue,
    this.earnedDate,
  });

  final String id;
  final String name;
  final String description;

  final AchievementType type;
  final AchievementTier tier;

  final int target;
  final int currentValue;

  final DateTime? earnedDate;

  bool get isEarned {
    return target > 0 && currentValue >= target;
  }

  double get progress {
    if (target <= 0) {
      return 0;
    }

    return (currentValue / target).clamp(0.0, 1.0).toDouble();
  }

  int get progressPercentage {
    return (progress * 100).round();
  }

  int get points {
    if (!isEarned) {
      return 0;
    }

    switch (tier) {
      case AchievementTier.bronze:
        return 50;

      case AchievementTier.silver:
        return 100;

      case AchievementTier.gold:
        return 250;

      case AchievementTier.platinum:
        return 500;
    }
  }
}
