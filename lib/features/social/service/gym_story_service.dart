import '../../achievements/data/achievement_mock_data.dart';
import '../../achievements/model/achievement.dart';
import '../../auth/session/app_session.dart';
import '../../workout/data/workout_history_store.dart';
import '../../workout/model/workout_personal_record.dart';
import '../../workout/model/workout_session.dart';
import '../data/story_sources.dart';
import '../model/gym_story.dart';
import 'social_adapters.dart';
import 'social_policy.dart';

typedef _Metrics = Map<StoryMetric, Object>;

/// Session-local, on-demand projection of one source. No parallel history.
class GymStoryService {
  GymStoryService(this.session, {this.sources, this.team, this.battles})
      : _generation = session.generation,
        history = session.workoutHistory {
    _check();
  }

  final AppSession session;
  final StorySources? sources;
  final TeamStorySource? team;
  final BattleStorySource? battles;
  final int _generation;
  final WorkoutHistoryStore history;
  StoryRequest? _request;
  _Metrics? _cached;
  List<WorkoutSession>? _snapshot;

  bool get current => session.isCurrent(_generation) &&
      session.identity != null && session.kind != null &&
      (sources == null || (sources!.identity == session.identity &&
          sources!.kind == session.kind));

  void _check() {
    if (!current || session.identity!.accountId.trim().isEmpty) {
      throw StoryFailure.expired;
    }
  }

  void invalidate() {
    _request = null;
    _cached = null;
    _snapshot = null;
  }

  static String monthId(DateTime local) =>
      '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}';

  static String? recordId(WorkoutPersonalRecord record) =>
      const RecordSocialAdapter().adapt(record)?.sourceId;

  GymStory build(StoryRequest request, StoryOptions options) {
    _check();
    if (request.id.trim().isEmpty) throw StoryFailure.invalidSource;
    if (battles != null && !identical(battles!.battleSession, session)) {
      throw StoryFailure.invalidSource;
    }
    if (request.kind == StoryKind.challenge ||
        request.kind == StoryKind.teamWorkout ||
        _request != request || !identical(_snapshot, history.sessions)) {
      final metrics = _load(request);
      _cached = metrics;
      _request = request;
      _snapshot = history.sessions;
    }
    final selected = <StoryMetric, Object>{
      for (final entry in _cached!.entries)
        if (options.metrics.contains(entry.key)) entry.key: entry.value,
    };
    if (selected.isEmpty) throw StoryFailure.emptySelection;
    final privacy = options.privacy;
    final profile = privacy.profilePhoto || privacy.gymName
        ? sources?.profile : null;
    final identity = session.identity!;
    return GymStory(
      sourceId: request.kind == StoryKind.personalRecord
          ? '${request.id}/${request.recordId}' : request.id,
      userId: identity.accountId,
      createdAt: DateTime.now(),
      content: StoryContent(
        kind: request.kind,
        options: options,
        metrics: selected,
        photo: privacy.profilePhoto
            ? profile?.profileImageUrl ?? session.social?.repo.ownPhoto : null,
        gymName: privacy.gymName && identity.gymId.trim().isNotEmpty
            ? profile?.gymName : null,
      ),
    );
  }

  _Metrics _load(StoryRequest request) {
    switch (request.kind) {
      case StoryKind.workout:
      case StoryKind.personalRecord:
        final workout = history.sessions.where((s) => s.id == request.id &&
            _completed(s)).firstOrNull;
        if (workout == null) throw StoryFailure.invalidSource;
        final records = workout.personalRecords.where((r) =>
            r.currentWeight.isFinite && r.currentWeight > 0 &&
            r.exerciseName.trim().isNotEmpty &&
            !r.recordDate.isAfter(DateTime.now()));
        if (request.kind == StoryKind.personalRecord) {
          final id = request.recordId;
          if (id == null) throw StoryFailure.invalidSource;
          final record = records.where((r) => recordId(r) == id).firstOrNull;
          if (record == null) throw StoryFailure.invalidSource;
          return {
            StoryMetric.date: record.recordDate,
            StoryMetric.records: List<StoryRecord>.unmodifiable([_record(record)]),
          };
        }
        final lifts = List<StoryRecord>.unmodifiable(records.map(_record));
        return {
          if (workout.title.trim().isNotEmpty) StoryMetric.title: workout.title,
          if (workout.finishedAt != null) StoryMetric.date: workout.finishedAt!,
          ..._totals([workout]),
          if (lifts.isNotEmpty) StoryMetric.recordCount: lifts.length,
          if (lifts.isNotEmpty) StoryMetric.records: lifts,
        };
      case StoryKind.monthlySummary:
        final workouts = _period((day) => monthId(day) == request.id);
        if (workouts.isEmpty) throw StoryFailure.invalidSource;
        return {
          StoryMetric.date: request.id,
          StoryMetric.workoutCount: workouts.length,
          ..._totals(workouts),
        };
      case StoryKind.weeklyGoal:
        final goal = sources?.weeklyGoal(request.id);
        if (goal == null || goal.id != request.id || goal.target <= 0) {
          throw StoryFailure.invalidSource;
        }
        final day = goal.monday.toLocal();
        if (day.weekday != DateTime.monday) throw StoryFailure.invalidSource;
        final start = DateTime(day.year, day.month, day.day);
        final end = DateTime(day.year, day.month, day.day + 7);
        final count = _period((d) => !d.isBefore(start) && d.isBefore(end)).length;
        if (count < goal.target) throw StoryFailure.invalidSource;
        return {
          StoryMetric.date: start,
          StoryMetric.weeklyTarget: goal.target,
          StoryMetric.workoutCount: count,
        };
      case StoryKind.badge:
        return _badge(request.id);
      case StoryKind.teamWorkout:
      case StoryKind.challenge:
        return _social(request);
    }
  }

  _Metrics _badge(String id) {
    final identity = session.identity!;
    final demoMember = session.kind == SessionKind.demo &&
        identity.gymId == AppSession.demoIdentity.gymId &&
        identity.memberId == AppSession.demoIdentity.memberId &&
        (identity.accountId == 'demo' || identity.accountId == 'uye');
    final badges = sources?.profile?.earnedAchievements ??
        (sources == null && demoMember
            ? createSampleAchievements() : const <Achievement>[]);
    final earned = badges.followedBy(battles?.battleAwards ?? const []);
    final badge = earned.where((a) => a.id == id && a.isEarned).firstOrNull;
    if (badge == null || badge.type == AchievementType.bodyMeasurement ||
        badge.type == AchievementType.personalGoal ||
        (badge.earnedDate?.isAfter(DateTime.now()) ?? false)) {
      throw StoryFailure.invalidSource;
    }
    return {
      if (badge.name.trim().isNotEmpty) StoryMetric.title: badge.name,
      StoryMetric.badgeTier: badge.tier,
      if (badge.earnedDate != null) StoryMetric.date: badge.earnedDate!,
    };
  }

  _Metrics _social(StoryRequest request) {
    final team = request.kind == StoryKind.teamWorkout;
    if (team && this.team != null && !identical(this.team!.teamSession, session)) {
      throw StoryFailure.invalidSource;
    }
    final result = !team
        ? (battles == null ? sources?.wonChallenge(request.id)
            : battles!.wonChallenge(request.id))
        : this.team != null ? this.team!.completedTeamWorkout(request.id)
        : sources?.completedTeamWorkout(request.id);
    if (result == null || result.id != request.id ||
        result.accountId != session.identity!.accountId ||
        result.completedAt.isAfter(DateTime.now()) ||
        (team && (result.participantCount ?? 0) < 2)) {
      throw StoryFailure.invalidSource;
    }
    SocialPolicy.requireGym(session.identity!.gymId, result.gymId);
    return {
      StoryMetric.date: result.completedAt,
      if (team) StoryMetric.teamSize: result.participantCount!,
    };
  }

  bool _completed(WorkoutSession s) =>
      s.status == WorkoutSessionStatus.completed && s.completedSetCount > 0 &&
      !(s.finishedAt?.isAfter(DateTime.now()) ?? false);

  List<WorkoutSession> _period(bool Function(DateTime) includes) {
    final seen = <String>{};
    return history.sessions.where((s) {
      final day = s.finishedAt?.toLocal();
      return day != null && _completed(s) && includes(day) && seen.add(s.id);
    }).toList();
  }

  StoryRecord _record(WorkoutPersonalRecord r) => (
    exercise: r.exerciseName,
    liftedKg: r.currentWeight,
    repetitions: r.repetitions > 0 ? r.repetitions : null,
  );

  _Metrics _totals(List<WorkoutSession> workouts) {
    var sets = 0, exercises = 0, reps = 0;
    var volume = 0.0;
    var duration = Duration.zero;
    var timed = true;
    for (final workout in workouts) {
      sets += workout.completedSetCount;
      exercises += workout.performedExerciseCount;
      volume += workout.totalVolume;
      timed = timed && workout.elapsedDuration > Duration.zero;
      duration += workout.elapsedDuration;
      for (final exercise in workout.exercises) {
        for (final set in exercise.sets) {
          if (set.isCompleted && set.repetitions > 0) reps += set.repetitions;
        }
      }
    }
    return {
      StoryMetric.sets: sets,
      StoryMetric.exercises: exercises,
      if (timed) StoryMetric.duration: duration,
      if (reps > 0) StoryMetric.repetitions: reps,
      if (volume.isFinite && volume > 0) StoryMetric.volumeKg: volume,
    };
  }
}
