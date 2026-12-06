class WorkoutSet {
  WorkoutSet({
    double weight = 0,
    int repetitions = 0,
    int durationSeconds = 0,
    double distanceKm = 0,
    bool isCompleted = false,
  }) : _isSnapshot = false,
       _weight = weight,
       _repetitions = repetitions,
       _durationSeconds = durationSeconds,
       _distanceKm = distanceKm,
       _isCompleted = isCompleted;

  WorkoutSet.snapshot(WorkoutSet source)
    : _isSnapshot = true,
      _weight = source.weight,
      _repetitions = source.repetitions,
      _durationSeconds = source.durationSeconds,
      _distanceKm = source.distanceKm,
      _isCompleted = source.isCompleted;

  final bool _isSnapshot;

  double _weight;
  double get weight => _weight;
  set weight(double value) {
    if (_isSnapshot) throw UnsupportedError('Workout history is read-only.');
    _weight = value;
  }

  int _repetitions;
  int get repetitions => _repetitions;
  set repetitions(int value) {
    if (_isSnapshot) throw UnsupportedError('Workout history is read-only.');
    _repetitions = value;
  }

  int _durationSeconds;
  int get durationSeconds => _durationSeconds;
  set durationSeconds(int value) {
    if (_isSnapshot) throw UnsupportedError('Workout history is read-only.');
    _durationSeconds = value;
  }

  double _distanceKm;
  double get distanceKm => _distanceKm;
  set distanceKm(double value) {
    if (_isSnapshot) throw UnsupportedError('Workout history is read-only.');
    _distanceKm = value;
  }

  bool _isCompleted;
  bool get isCompleted => _isCompleted;
  set isCompleted(bool value) {
    if (_isSnapshot) throw UnsupportedError('Workout history is read-only.');
    _isCompleted = value;
  }

  double get volume {
    if (!isCompleted) {
      return 0;
    }

    return weight * repetitions;
  }
}
