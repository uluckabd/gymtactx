import 'package:gymtactx/features/athlete_intelligence/data/athlete_history_source.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_workout_adapter.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_set_sample.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/data/workout_history_store.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';

class AthleteLocalHistorySource implements AthleteSessionHistorySource {
  const AthleteLocalHistorySource({
    required this.memberId,
    required this.gymId,
    required this.readHistory,
    this.adapter = const AthleteWorkoutAdapter(),
    this.revision,
  });
  factory AthleteLocalHistorySource.fromStore({
    required String memberId,
    required String? gymId,
    required WorkoutHistoryStore store,
    required bool Function() isCurrent,
  }) {
    return AthleteLocalHistorySource(
      memberId: memberId,
      gymId: gymId,
      // The store only appends snapshots and is replaced on sign-out.
      revision: () {
        if (!isCurrent()) throw StateError('Expired history');
        return store.sessions.length;
      },
      readHistory: () {
        if (!isCurrent()) {
          throw StateError('Athlete session is no longer active.');
        }

        return store.sessions;
      },
    );
  }
  factory AthleteLocalHistorySource.fromSession({required AppSession session}) {
    final identity = session.identity;

    if (identity == null) {
      throw StateError('No active athlete session.');
    }

    final generation = session.generation;

    return AthleteLocalHistorySource.fromStore(
      memberId: identity.memberId,
      gymId: identity.gymId,
      store: session.workoutHistory,
      isCurrent: () =>
          session.isCurrent(generation) && session.identity == identity,
    );
  }

  final String memberId;
  final String? gymId;
  final int Function()? revision;

  final Iterable<WorkoutSession> Function() readHistory;

  final AthleteWorkoutAdapter adapter;

  @override
  Future<List<WorkoutSession>> loadSessions({
    required String memberId,
    String? gymId,
  }) async {
    if (this.memberId != memberId || this.gymId != gymId) {
      throw StateError('Invalid athlete history scope.');
    }
    return List.unmodifiable(readHistory());
  }

  @override
  List<AthleteSetSample> samplesFor(Iterable<WorkoutSession> sessions) =>
      adapter.convert(sessions);

  @override
  Future<List<AthleteSetSample>> loadSamples({
    required String memberId,
    String? gymId,
  }) async {
    if (this.memberId != memberId || this.gymId != gymId) {
      throw StateError('Invalid athlete history scope.');
    }

    return adapter.convert(readHistory());
  }
}
