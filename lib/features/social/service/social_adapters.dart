import '../../achievements/model/achievement.dart';
import '../../workout/model/workout_personal_record.dart';
import '../../workout/model/workout_session.dart';
import '../model/social_models.dart';

abstract interface class SocialSourceAdapter<T> {
  SocialSource? adapt(T record);
}

/// Pass completed snapshots from WorkoutHistoryStore or the active session.
class WorkoutSocialAdapter implements SocialSourceAdapter<WorkoutSession> {
  const WorkoutSocialAdapter();

  @override
  SocialSource? adapt(WorkoutSession record) {
    final completed = record.status == WorkoutSessionStatus.completed;
    if (!completed && record.status != WorkoutSessionStatus.active) return null;
    final date = completed ? record.finishedAt : record.startedAt;
    if (date == null) return null;
    return (
      event: completed
          ? SocialEvent.workoutCompleted
          : SocialEvent.workoutStarted,
      sourceId: record.id,
      date: date,
    );
  }
}

class AchievementSocialAdapter implements SocialSourceAdapter<Achievement> {
  const AchievementSocialAdapter();

  @override
  SocialSource? adapt(Achievement record) {
    final date = record.earnedDate;
    if (!record.isEarned || date == null ||
        record.type == AchievementType.bodyMeasurement ||
        record.type == AchievementType.personalGoal) {
      return null;
    }
    return (
      event: SocialEvent.achievementEarned,
      sourceId: record.id,
      date: date,
    );
  }
}

class RecordSocialAdapter implements SocialSourceAdapter<WorkoutPersonalRecord> {
  const RecordSocialAdapter();

  @override
  SocialSource? adapt(WorkoutPersonalRecord record) {
    final id = record.exerciseId;
    if (id == null || id.isEmpty) return null;
    return (
      event: SocialEvent.personalRecord,
      sourceId: '${id}_${record.recordDate.microsecondsSinceEpoch}',
      date: record.recordDate,
    );
  }
}
