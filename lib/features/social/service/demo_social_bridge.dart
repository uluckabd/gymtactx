import 'dart:async';
import 'dart:convert';

import '../../achievements/data/achievement_mock_data.dart';
import '../../achievements/model/achievement.dart';
import '../../auth/session/app_session.dart';
import '../../notifications/model/app_notification.dart';
import '../../notifications/model/notification_type.dart';
import '../../workout/controller/workout_controller.dart';
import '../../workout/data/workout_history_store.dart';
import '../../workout/model/workout_session.dart';
import '../data/demo_social_repository.dart';
import '../model/social_models.dart';
import 'social_adapters.dart';
import 'social_service.dart';

/// Session-owned local integration. Never attaches to verified accounts.
class DemoSocialBridge {
  static DemoSocialBridge? attach(AppSession session) {
    if (session.kind != SessionKind.demo) return null;
    try {
      return DemoSocialBridge._(session, DemoSocialRepository(session));
    } on SocialFailure {
      return null;
    }
  }

  DemoSocialBridge._(this.session, this.repo)
      : service = SocialService.demo(session),
        history = session.workoutHistory {
    _subscription = repo.changes.listen((_) => _sync(),
        onError: (Object _) => _removeStale({}));
    history.addListener(_saved);
    // The first access can come from a widget's initState. Do not notify
    // sibling notification bells while Flutter is building that frame.
    scheduleMicrotask(_sync);
  }

  final AppSession session;
  final DemoSocialRepository repo;
  final SocialService service;
  final WorkoutHistoryStore history;
  late final StreamSubscription<void> _subscription;
  final _shown = <String>{};
  final _seen = <String>{};
  final _achievements = createSampleAchievements();
  int _records = 0;
  WorkoutController? _controller;
  WorkoutSessionStatus? _previous;
  Timer? _expiry;
  Timer? _togetherWake;
  Timer? _battleWake;

  void bind(WorkoutController controller) {
    if (!service.current || identical(controller, _controller)) return;
    _detach();
    _controller = controller;
    controller.addListener(_status);
    _status();
  }

  void unbind(WorkoutController controller) {
    if (identical(controller, _controller)) _detach();
  }

  void _detach() {
    final controller = _controller;
    controller?.removeListener(_status);
    if (controller != null && controller.session.isOngoing) {
      _ignoreFailure(service.endWorkout(controller.session.id));
    }
    _expiry?.cancel();
    _previous = null;
    _controller = null;
  }

  void _status() {
    final workout = _controller!.session;
    if (!service.current || _previous == workout.status) return;
    final first = _previous == null ||
        _previous == WorkoutSessionStatus.notStarted;
    _previous = workout.status;
    if (workout.status == WorkoutSessionStatus.active && first) {
      _share(const WorkoutSocialAdapter().adapt(workout));
      _expiry = Timer(const Duration(hours: 6), () {
        _ignoreFailure(service.endWorkout(workout.id));
      });
    } else if (workout.status == WorkoutSessionStatus.cancelled ||
        workout.status == WorkoutSessionStatus.completed) {
      _expiry?.cancel();
      _ignoreFailure(service.endWorkout(workout.id));
    }
  }

  void _saved() {
    if (!service.current || history.sessions.isEmpty) return;
    final workout = history.sessions.first;
    if (!_seen.add(workout.id)) return;
    try {
      DemoBattleRepository(repo).sync(historyChanged: true);
    } on SocialFailure {
      // A revoked membership must never roll back a personal workout.
    }
    _share(const WorkoutSocialAdapter().adapt(workout));
    final controller = _controller;
    if (controller != null && controller.session.id == workout.id) {
      final records = controller.personalRecords;
      _records += records.length;
      for (final record in records) {
        _share(const RecordSocialAdapter().adapt(record));
      }
    }
    // The achievements module currently supplies a static demo baseline.
    // Only report newly crossed thresholds derivable from committed history.
    for (final badge in _achievements) {
      if (badge.isEarned || _earned.contains(badge.id)) continue;
      final added = switch (badge.type) {
        AchievementType.workout => _seen.length,
        AchievementType.streak => _streak() - badge.currentValue,
        AchievementType.personalRecord => _records,
        AchievementType.workoutDuration => history.sessions.fold<Duration>(
          Duration.zero, (sum, s) => sum + s.elapsedDuration,
        ).inHours,
        _ => 0,
      };
      if (badge.currentValue + added >= badge.target) {
        _earned.add(badge.id);
        _share((
          event: SocialEvent.achievementEarned,
          sourceId: badge.id,
          date: workout.finishedAt ?? DateTime.now(),
        ));
      }
    }
  }

  // The fixture has no last workout date, so only consecutive days in
  // saved history may establish a new streak.
  int _streak() {
    final days = <DateTime>{};
    for (final session in history.sessions) {
      final date = session.finishedAt?.toLocal();
      if (date != null) days.add(DateTime.utc(date.year, date.month, date.day));
    }
    if (days.isEmpty) return 0;
    var day = days.reduce((a, b) => a.isAfter(b) ? a : b);
    var length = 0;
    while (days.contains(day)) {
      length++;
      day = day.subtract(const Duration(days: 1));
    }
    return length;
  }

  final _earned = <String>{};

  void _share(SocialSource? source) {
    if (source != null) _ignoreFailure(service.publish(source));
  }

  // Opt-outs, duplicates and social failures cannot fail a workout save.
  void _ignoreFailure(Future<void> operation) {
    unawaited(operation.onError<SocialFailure>((_, _) {}));
  }

  void _removeStale(Set<String> valid) {
    if (!service.current) return;
    for (final id in _shown.difference(valid)) {
      _shown.remove(id);
      session.notifications.removeNotification(id);
    }
  }

  void _sync() {
    if (!service.current) return;
    final valid = <String>{};
    try {
      _togetherWake?.cancel();
      _battleWake?.cancel();
      final battleDelay = DemoBattleRepository(repo).sync();
      if (battleDelay != null) _battleWake = Timer(battleDelay, _sync);
      final delay = DemoTogetherRepository(repo).nextWake();
      if (delay != null) _togetherWake = Timer(delay, _sync);
      for (final n in repo.notices()) {
        final id = 'social:${jsonEncode([
          n.gymId, n.sender, n.recipient, n.kind.name, n.sourceId,
        ])}';
        valid.add(id);
        if (!_shown.add(id)) continue;
        final type = switch (n.kind) {
          NoticeKind.started || NoticeKind.completed ||
          NoticeKind.workoutReminder || NoticeKind.workoutAccepted ||
          NoticeKind.workoutMoved || NoticeKind.workoutCancelled ||
          NoticeKind.workoutInvitation => NotificationType.workout,
          NoticeKind.record => NotificationType.personalRecord,
          _ => NotificationType.system,
        };
        session.notifications.addNotification(AppNotification(
          id: id,
          type: type,
          title: 'GymtactX Social',
          message: switch (n.kind) {
            NoticeKind.request => 'Yeni arkadaşlık isteğin var.',
            NoticeKind.accepted => 'Arkadaşlık isteğin kabul edildi.',
            NoticeKind.started => 'Arkadaşın antrenmana başladı.',
            NoticeKind.completed => 'Arkadaşın antrenmanını tamamladı.',
            NoticeKind.record => 'Arkadaşın kişisel rekor kırdı.',
            NoticeKind.achievement => 'Arkadaşın yeni bir başarı kazandı.',
            NoticeKind.reaction => 'Arkadaşın aktiviteni destekledi.',
            NoticeKind.workoutAccepted => 'Ortak antrenman davetin kabul edildi.',
            NoticeKind.workoutReminder => 'Ortak antrenman saatin yaklaşıyor.',
            NoticeKind.workoutMoved => 'Antrenman saati değişti. Katılımını yeniden onayla.',
            NoticeKind.workoutCancelled => 'Ortak antrenman iptal edildi.',
            NoticeKind.workoutInvitation => 'Antrenman davetin var.',
            NoticeKind.battleInvite => 'Yeni bir mücadele davetin var.',
            NoticeKind.battleStart => 'Mücadele başladı. Kendi planına göre ilerle.',
            NoticeKind.battleGoal => 'Mücadele hedefine ulaştın.',
            NoticeKind.battleResult => 'Mücadele sona erdi. Sonuçların hazır.',
            NoticeKind.challengeInvitation => 'Meydan okuma davetin var.',
            NoticeKind.challengeCompleted => 'Arkadaşın meydan okumayı tamamladı.',
          },
          createdAt: n.date,
          relatedId: n.sourceId,
        ));
      }
    } on SocialFailure {
      valid.clear();
    }
    _removeStale(valid);
  }

  void dispose() {
    _detach();
    _togetherWake?.cancel();
    _battleWake?.cancel();
    history.removeListener(_saved);
    unawaited(_subscription.cancel());
    _shown.clear();
  }
}
