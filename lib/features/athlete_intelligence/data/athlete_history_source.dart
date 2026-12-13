import '../../workout/model/workout_session.dart';

import 'package:gymtactx/features/athlete_intelligence/model/athlete_set_sample.dart';

abstract interface class AthleteSessionHistorySource
    implements AthleteHistorySource {
  Future<List<WorkoutSession>> loadSessions({
    required String memberId,
    String? gymId,
  });
  List<AthleteSetSample> samplesFor(Iterable<WorkoutSession> sessions);
}

abstract interface class AthleteHistorySource {
  Future<List<AthleteSetSample>> loadSamples({
    required String memberId,
    String? gymId,
  });
}
