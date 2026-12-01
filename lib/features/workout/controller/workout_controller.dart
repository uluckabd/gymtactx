import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/workout_session.dart';
import '../model/workout_exercise.dart';
import '../model/workout_set.dart';

class WorkoutController extends ChangeNotifier {
  WorkoutController({required this.session, this.workoutHistory = const []});

  final WorkoutSession session;
  final List<WorkoutSession> workoutHistory;

  Timer? _timer;

  final Stopwatch _stopwatch = Stopwatch();

  DateTime? _restEndTime;

  int _currentExerciseIndex = 0;
  int _remainingRestSeconds = 0;

  // Getters

  int get currentExerciseIndex => _currentExerciseIndex;

  int get remainingRestSeconds => _remainingRestSeconds;

  Duration get elapsedDuration => _stopwatch.elapsed;

  bool get isResting => _remainingRestSeconds > 0;
  WorkoutSet? getPreviousSet({
    required WorkoutExercise exercise,
    required int setIndex,
  }) {
    for (final previousSession in workoutHistory) {
      if (previousSession.status != WorkoutSessionStatus.completed) {
        continue;
      }

      for (final previousExercise in previousSession.exercises) {
        if (previousExercise.exercise.name != exercise.exercise.name) {
          continue;
        }

        if (setIndex >= 0 && setIndex < previousExercise.sets.length) {
          final previousSet = previousExercise.sets[setIndex];

          if (previousSet.isCompleted) {
            return previousSet;
          }
        }
      }
    }

    return null;
  }

  bool get isPaused {
    return session.status == WorkoutSessionStatus.paused;
  }

  bool get isActive {
    return session.status == WorkoutSessionStatus.active;
  }

  WorkoutExercise? get currentExercise {
    if (session.exercises.isEmpty) {
      return null;
    }

    return session.exercises[_currentExerciseIndex];
  }

  bool get canGoNext {
    return _currentExerciseIndex < session.exercises.length - 1;
  }

  bool get canGoPrevious => _currentExerciseIndex > 0;

  // Antrenmanı başlat

  void startWorkout() {
    if (session.status != WorkoutSessionStatus.notStarted ||
        session.exercises.isEmpty) {
      return;
    }

    session.startedAt = DateTime.now();
    session.status = WorkoutSessionStatus.active;

    _stopwatch.start();
    _startTimer();

    notifyListeners();
  }

  // Antrenmanı duraklat

  void pauseWorkout() {
    if (!isActive) {
      return;
    }

    _updateRestTimer();

    session.status = WorkoutSessionStatus.paused;

    _stopwatch.stop();
    _timer?.cancel();
    _restEndTime = null;

    session.elapsedDuration = elapsedDuration;

    notifyListeners();
  }

  // Antrenmana devam et

  void resumeWorkout() {
    if (!isPaused) {
      return;
    }

    session.status = WorkoutSessionStatus.active;

    if (_remainingRestSeconds > 0) {
      _restEndTime = DateTime.now().add(
        Duration(seconds: _remainingRestSeconds),
      );
    }

    _stopwatch.start();
    _startTimer();

    notifyListeners();
  }

  // Hareketler arasında geçiş

  void nextExercise() {
    if (!canGoNext) {
      return;
    }

    _currentExerciseIndex++;

    notifyListeners();
  }

  void previousExercise() {
    if (!canGoPrevious) {
      return;
    }

    _currentExerciseIndex--;

    notifyListeners();
  }

  void selectExercise(int index) {
    if (index < 0 || index >= session.exercises.length) {
      return;
    }

    _currentExerciseIndex = index;

    notifyListeners();
  }

  // Set sayısını düzenle

  bool updateSetCount(int count) {
    final exercise = currentExercise;

    if (exercise == null || !session.isOngoing) {
      return false;
    }

    if (count < 1 || count > 30) {
      return false;
    }

    final sets = exercise.sets;

    if (count < sets.length) {
      final removedSets = sets.skip(count);

      if (removedSets.any((set) => set.isCompleted)) {
        return false;
      }

      sets.removeRange(count, sets.length);
    } else {
      while (sets.length < count) {
        sets.add(
          WorkoutSet(
            weight: exercise.recommendedWeight,
            repetitions: exercise.recommendedRepetitions,
            durationSeconds: exercise.recommendedDurationSeconds,
            distanceKm: exercise.recommendedDistanceKm,
          ),
        );
      }
    }

    notifyListeners();

    return true;
  }

  // Ağırlığı düzenle

  void updateWeight(int setIndex, double weight) {
    final set = _getSet(setIndex);

    if (!session.isOngoing || set == null || !weight.isFinite || weight < 0) {
      return;
    }

    set.weight = weight;
    set.isCompleted = false;

    notifyListeners();
  }

  // Tekrar sayısını düzenle

  void updateRepetitions(int setIndex, int repetitions) {
    final set = _getSet(setIndex);

    if (!session.isOngoing || set == null || repetitions < 0) {
      return;
    }

    set.repetitions = repetitions;
    set.isCompleted = false;

    notifyListeners();
  }

  // Süreyi düzenle

  void updateDuration(int setIndex, int seconds) {
    final set = _getSet(setIndex);

    if (!session.isOngoing || set == null || seconds < 0) {
      return;
    }

    set.durationSeconds = seconds;
    set.isCompleted = false;

    notifyListeners();
  }

  // Mesafeyi düzenle

  void updateDistance(int setIndex, double distance) {
    final set = _getSet(setIndex);

    if (!session.isOngoing ||
        set == null ||
        !distance.isFinite ||
        distance < 0) {
      return;
    }

    set.distanceKm = distance;
    set.isCompleted = false;

    notifyListeners();
  }

  // Seti tamamla veya geri al

  bool toggleSetCompletion(int setIndex) {
    final set = _getSet(setIndex);
    final exercise = currentExercise;

    if (set == null || exercise == null || !isActive) {
      return false;
    }

    if (set.isCompleted) {
      set.isCompleted = false;
      skipRest();

      return true;
    }

    if (!_isValidSet(set)) {
      return false;
    }

    set.isCompleted = true;

    startRest(exercise.restSeconds);

    return true;
  }

  // Dinlenme sayacını başlat

  void startRest(int seconds) {
    if (!isActive || seconds < 0) {
      return;
    }

    _remainingRestSeconds = seconds;

    _restEndTime = seconds > 0
        ? DateTime.now().add(Duration(seconds: seconds))
        : null;

    notifyListeners();
  }

  // Dinlenme süresi ekle veya azalt

  void adjustRestTime(int seconds) {
    if (!session.isOngoing || !isResting) {
      return;
    }

    if (isActive) {
      _updateRestTimer();
    }

    final remaining = _remainingRestSeconds + seconds;

    _remainingRestSeconds = remaining.clamp(0, 600).toInt();

    if (isActive && _remainingRestSeconds > 0) {
      _restEndTime = DateTime.now().add(
        Duration(seconds: _remainingRestSeconds),
      );
    } else {
      _restEndTime = null;
    }

    notifyListeners();
  }

  // Dinlenmeyi atla

  void skipRest() {
    _remainingRestSeconds = 0;
    _restEndTime = null;

    notifyListeners();
  }

  // Varsayılan dinlenme süresini güncelle

  void updateRestSeconds(int seconds) {
    final exercise = currentExercise;

    if (exercise == null ||
        !session.isOngoing ||
        seconds < 0 ||
        seconds > 600) {
      return;
    }

    exercise.restSeconds = seconds;

    notifyListeners();
  }

  // Antrenman notu

  void updateNote(String note) {
    if (!session.isOngoing) {
      return;
    }

    session.note = note;

    notifyListeners();
  }

  // Antrenmanı bitir

  bool finishWorkout() {
    if (!session.isOngoing || session.completedSetCount == 0) {
      return false;
    }

    _stopTimers();

    session.finishedAt = DateTime.now();
    session.status = WorkoutSessionStatus.completed;

    notifyListeners();

    return true;
  }

  // Antrenmanı iptal et

  void cancelWorkout() {
    if (!session.isOngoing) {
      return;
    }

    _stopTimers();

    session.status = WorkoutSessionStatus.cancelled;

    notifyListeners();
  }

  // Private methods

  WorkoutSet? _getSet(int index) {
    final exercise = currentExercise;

    if (exercise == null || index < 0 || index >= exercise.sets.length) {
      return null;
    }

    return exercise.sets[index];
  }

  bool _isValidSet(WorkoutSet set) {
    return set.weight.isFinite &&
        set.weight >= 0 &&
        set.repetitions >= 0 &&
        set.durationSeconds >= 0 &&
        set.distanceKm.isFinite &&
        set.distanceKm >= 0 &&
        (set.repetitions > 0 || set.durationSeconds > 0 || set.distanceKm > 0);
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isActive) {
        return;
      }

      session.elapsedDuration = elapsedDuration;

      _updateRestTimer();

      notifyListeners();
    });
  }

  void _updateRestTimer() {
    final endTime = _restEndTime;

    if (endTime == null) {
      return;
    }

    final milliseconds = endTime.difference(DateTime.now()).inMilliseconds;

    _remainingRestSeconds = milliseconds > 0 ? (milliseconds / 1000).ceil() : 0;

    if (_remainingRestSeconds == 0) {
      _restEndTime = null;
    }
  }

  void _stopTimers() {
    _timer?.cancel();
    _stopwatch.stop();

    session.elapsedDuration = elapsedDuration;

    _remainingRestSeconds = 0;
    _restEndTime = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _stopwatch.stop();

    super.dispose();
  }
}
