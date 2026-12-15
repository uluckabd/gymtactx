import '../../auth/session/app_session.dart';
import '../data/demo_social_repository.dart';
import '../data/story_sources.dart';
import '../data/together_repository.dart';
import '../model/gym_together.dart';
import '../model/social_models.dart';
import 'social_policy.dart';
import 'together_calendar.dart';

class TogetherService {
  factory TogetherService.demo(AppSession session) => TogetherService._(
    session, DemoTogetherRepository(DemoSocialRepository(session)),
    TogetherCalendar.demo(),
  );

  factory TogetherService.verified(AppSession session,
      TogetherRepository repo, TogetherCalendar calendar) {
    if (session.kind != SessionKind.verified ||
        session.identity?.accountId != repo.userId ||
        repo is DemoTogetherRepository) {
      throw SocialFailure.denied;
    }
    return TogetherService._(session, repo, calendar);
  }

  TogetherService._(this.session, this._repo, this.calendar)
      : _generation = session.generation {
    _check();
  }

  final AppSession session;
  final TogetherRepository _repo;
  final TogetherCalendar calendar;
  final int _generation;
  bool get current => session.isCurrent(_generation);
  String get user => _repo.userId;
  Stream<void> get changes => _repo.changes.where((_) => current);

  void _check() {
    if (!current) throw SocialFailure.expiredSession;
    SocialPolicy.requireGym(session.identity?.gymId, _repo.gymId);
  }

  void _access(TogetherEvent event) {
    SocialPolicy.requireGym(_repo.gymId, event.gymId);
    if (!event.participants.containsKey(user)) throw SocialFailure.denied;
  }

  Future<T> _guard<T>(Future<T> Function() operation) async {
    _check();
    try {
      final result = await operation();
      _check();
      return result;
    } catch (_) {
      _check();
      rethrow;
    }
  }

  Future<List<TogetherEvent>> between(DateTime from, DateTime until) =>
      _guard(() async {
        final events = await _repo.between(from, until);
        for (final event in events) {
          _access(event);
        }
        return events;
      });

  Future<Set<PlanWarning>> preview(TogetherPlan plan, {String? except}) =>
      _guard(() async {
        plan.validate();
        final events = await between(plan.start, plan.end);
        return calendar.check(_repo.gymId, user, plan, events, except: except);
      });

  Future<void> _requireInvite(String peer) async {
    SocialPolicy.requirePeer(user, peer);
    if (!await _repo.canInvite(peer)) throw SocialFailure.denied;
    _check();
  }

  Future<PlanReview> create(TogetherPlan plan, {Set<String> guests = const {}}) =>
      _guard(() async {
        final ids = Set<String>.unmodifiable(guests);
        for (final id in ids) {
          await _requireInvite(id);
        }
        final warnings = await preview(plan);
        _check();
        final event = await _repo.create(plan, ids);
        _access(event);
        return (event: event, warnings: warnings);
      });

  Future<PlanReview> apply(TogetherEvent event, TogetherAction action) =>
      _guard(() async {
        _access(event);
        if (event.owner != user && action is! RespondTogether &&
            action is! LinkWorkout) {
          throw SocialFailure.denied;
        }
        if (action is InviteFriend) await _requireInvite(action.peer);
        final warnings = switch (action) {
          MoveTogether(:final start, :final end) =>
              await preview(event.plan.at(start, end), except: event.id),
          RespondTogether(response: Attendance.accepted) =>
              await preview(event.plan, except: event.id),
          _ => const <PlanWarning>{},
        };
        _check();
        final updated = await _repo.apply(event.id, event.updatedAt, action);
        _access(updated);
        return (event: updated, warnings: warnings);
      });

  CompletedSocialResult? completedTeamWorkout(String id) {
    _check();
    final result = _repo.completedTeamWorkout(id);
    if (result == null) return null;
    SocialPolicy.requireGym(_repo.gymId, result.gymId);
    if (result.id != id || result.accountId != session.identity!.accountId) {
      throw SocialFailure.denied;
    }
    return result;
  }
}
