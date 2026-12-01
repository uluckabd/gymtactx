class WorkoutSet {
  WorkoutSet({
    this.weight = 0,
    this.repetitions = 0,
    this.durationSeconds = 0,
    this.distanceKm = 0,
    this.isCompleted = false,
  });

  double weight;
  int repetitions;
  int durationSeconds;
  double distanceKm;
  bool isCompleted;

  double get volume {
    if (!isCompleted) {
      return 0;
    }

    return weight * repetitions;
  }
}
