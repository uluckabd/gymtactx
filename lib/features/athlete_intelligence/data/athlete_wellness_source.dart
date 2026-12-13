import '../model/athlete_wellness.dart';

abstract interface class AthleteWellnessSource {
  Future<List<AthleteWellness>> loadReports({
    required String memberId,
    required String? gymId,
    required DateTime through,
  });
}
