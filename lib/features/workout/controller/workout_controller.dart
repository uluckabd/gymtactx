import 'package:gymtactx/features/workout/model/workout_session_factory.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/workout_session.dart';
import '../model/workout_exercise.dart';
import '../model/workout_set.dart';
import '../model/workout_personal_record.dart';

class WorkoutController extends ChangeNotifier {
  WorkoutController({
    required this.session,
    List<WorkoutSession> workoutHistory = const [],
  }) : workoutHistory = List.unmodifiable(workoutHistory);

  final WorkoutSession session;
  final List<WorkoutSession> workoutHistory;

  Timer? _timer;
  final _time = ValueNotifier<({Duration elapsed, int remainingRestSeconds})>((
    elapsed: Duration.zero,
    remainingRestSeconds: 0,
  ));

  ValueListenable<({Duration elapsed, int remainingRestSeconds})> get time =>
      _time;

  void _publishTime() {
    _time.value = (
      elapsed: session.elapsedDuration,
      remainingRestSeconds: _remainingRestSeconds,
    );
  }

  final Stopwatch _stopwatch = Stopwatch();

  DateTime? _restEndTime;

  int _currentExerciseIndex = 0;
  int _remainingRestSeconds = 0;

  // Kişisel rekorlar
  final List<WorkoutPersonalRecord> _personalRecords = [];

  final Map<String, double> _celebratedRecords = {};

  WorkoutPersonalRecord? _pendingPersonalRecord;

  // Geçmiş, aktif controller süresince değişmez. Yeni antrenmanda
  // yeni controller oluşturulduğu için önbellek de yenilenir.
  final Map<String, _ExerciseHistory> _exerciseHistoryCache = {};

  List<WorkoutPersonalRecord> get personalRecords =>
      List.unmodifiable(_personalRecords);

  WorkoutPersonalRecord? get pendingPersonalRecord => _pendingPersonalRecord;

  WorkoutPersonalRecord? consumePersonalRecord() {
    final record = _pendingPersonalRecord;
    _pendingPersonalRecord = null;
    return record;
  }

  // Getters

  int get currentExerciseIndex => _currentExerciseIndex;

  int get remainingRestSeconds => _remainingRestSeconds;

  Duration get elapsedDuration => _stopwatch.elapsed;

  bool get isResting => _remainingRestSeconds > 0;
  WorkoutSet? getPreviousSet({
    required WorkoutExercise exercise,
    required int setIndex,
  }) {
    if (setIndex < 0) return null;

    return _getExerciseHistory(exercise.exercise.id).previousSets[setIndex];
  }

  _ExerciseHistory _getExerciseHistory(String id) {
    return _exerciseHistoryCache.putIfAbsent(id, () {
      final previousSets = <int, WorkoutSet>{};
      double? maximum;

      for (final previousSession in workoutHistory) {
        if (previousSession.status != WorkoutSessionStatus.completed) {
          continue;
        }

        for (final previousExercise in previousSession.exercises) {
          if (previousExercise.exercise.id != id) continue;

          final eligibleForRecord =
              !identical(previousSession, session) &&
              _isWeightRecordExercise(previousExercise);

          for (var index = 0; index < previousExercise.sets.length; index++) {
            final set = previousExercise.sets[index];
            if (!set.isCompleted) continue;

            // Geçmiş sırası korunur: ilk tamamlanmış eşleşme kullanılır.
            previousSets.putIfAbsent(index, () => set);

            if (eligibleForRecord &&
                _isWeightRecordSet(set) &&
                (maximum == null || set.weight > maximum)) {
              maximum = set.weight;
            }
          }
        }
      }

      return _ExerciseHistory(previousSets, maximum);
    });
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
    if (!isActive) return;

    _updateRestTimer();

    session.status = WorkoutSessionStatus.paused;

    _stopwatch.stop();
    _cancelTimer();

    _restEndTime = null;

    session.elapsedDuration = elapsedDuration;
    _publishTime();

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
    if (index == _currentExerciseIndex ||
        index < 0 ||
        index >= session.exercises.length) {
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
    if (count == sets.length) return true;

    if (count < sets.length) {
      final removedSets = sets.skip(count);

      if (removedSets.any((set) => set.isCompleted)) {
        return false;
      }

      sets.removeRange(count, sets.length);
    } else {
      while (sets.length < count) {
        sets.add(WorkoutSessionFactory.recommendedSet(exercise));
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

    if (!set.isCompleted && set.weight == weight) return;

    final wasCompleted = set.isCompleted;
    set.weight = weight;
    set.isCompleted = false;

    if (wasCompleted) {
      _refreshPersonalRecords();
    }

    notifyListeners();
  }

  // Tekrar sayısını düzenle

  void updateRepetitions(int setIndex, int repetitions) {
    final set = _getSet(setIndex);

    if (!session.isOngoing || set == null || repetitions < 0) {
      return;
    }

    if (!set.isCompleted && set.repetitions == repetitions) return;

    final wasCompleted = set.isCompleted;
    set.repetitions = repetitions;
    set.isCompleted = false;

    if (wasCompleted) {
      _refreshPersonalRecords();
    }

    notifyListeners();
  }

  // Süreyi düzenle

  void updateDuration(int setIndex, int seconds) {
    final set = _getSet(setIndex);

    if (!session.isOngoing || set == null || seconds < 0) {
      return;
    }

    if (!set.isCompleted && set.durationSeconds == seconds) return;

    final wasCompleted = set.isCompleted;
    set.durationSeconds = seconds;
    set.isCompleted = false;

    if (wasCompleted) {
      _refreshPersonalRecords();
    }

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

    if (!set.isCompleted && set.distanceKm == distance) return;

    final wasCompleted = set.isCompleted;
    set.distanceKm = distance;
    set.isCompleted = false;

    if (wasCompleted) {
      _refreshPersonalRecords();
    }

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
      _refreshPersonalRecords();
      skipRest();
      notifyListeners();

      return true;
    }

    if (!_isValidSet(set)) {
      return false;
    }

    set.isCompleted = true;
    _checkPersonalRecord(exercise, set);
    _refreshPersonalRecords();

    if (exercise.restSeconds >= 0) {
      startRest(exercise.restSeconds);
    }
    notifyListeners();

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

    _publishTime();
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

    _publishTime();
  }

  // Dinlenmeyi atla

  void skipRest() {
    _remainingRestSeconds = 0;
    _restEndTime = null;

    _publishTime();
  }

  // Varsayılan dinlenme süresini güncelle

  void updateCurrentExerciseRestDuration(int seconds) {
    final exercise = currentExercise;

    if (exercise == null ||
        !session.isOngoing ||
        seconds < 0 ||
        seconds > 600) {
      return;
    }

    if (exercise.restSeconds == seconds) return;

    exercise.restSeconds = seconds;

    notifyListeners();
  }

  // Antrenman notu

  void updateNote(String note) {
    if (!session.isOngoing) {
      return;
    }

    if (session.note == note) return;

    session.note = note;

    notifyListeners();
  }

  // Antrenmanı bitir

  bool finishWorkout() {
    if (!session.isOngoing || session.completedSetCount == 0) {
      return false;
    }

    _refreshPersonalRecords();
    _pendingPersonalRecord = null;
    _stopTimers();

    session.capturePersonalRecords(_personalRecords);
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

    _personalRecords.clear();
    _celebratedRecords.clear();
    _pendingPersonalRecord = null;
    _stopTimers();

    session.status = WorkoutSessionStatus.cancelled;

    notifyListeners();
  }

  // Private methods
  bool _isWeightRecordExercise(WorkoutExercise exercise) {
    return exercise.recommendedDurationSeconds <= 0 &&
        exercise.recommendedDistanceKm <= 0;
  }

  bool _isWeightRecordSet(WorkoutSet set) {
    return set.isCompleted &&
        set.weight.isFinite &&
        set.weight > 0 &&
        set.repetitions > 0 &&
        set.durationSeconds == 0 &&
        set.distanceKm == 0;
  }

  double? _getHistoricalMaximumWeight(WorkoutExercise exercise) {
    return _getExerciseHistory(exercise.exercise.id).maximumWeight;
  }

  void _checkPersonalRecord(WorkoutExercise exercise, WorkoutSet completedSet) {
    if (!_isWeightRecordExercise(exercise) ||
        !_isWeightRecordSet(completedSet)) {
      return;
    }

    final id = exercise.exercise.id;
    final historicalMaximum = _getHistoricalMaximumWeight(exercise);

    // İlk kayıt yalnızca sonraki antrenmanlar için referans oluşturur.
    if (historicalMaximum == null) {
      return;
    }

    final celebratedMaximum = _celebratedRecords[id];
    final previousMaximum =
        celebratedMaximum != null && celebratedMaximum > historicalMaximum
        ? celebratedMaximum
        : historicalMaximum;

    if (completedSet.weight <= previousMaximum) {
      return;
    }

    final record = WorkoutPersonalRecord(
      exerciseName: exercise.exercise.name,
      exerciseId: id,
      previousWeight: previousMaximum,
      currentWeight: completedSet.weight,
      repetitions: completedSet.repetitions,
      recordDate: DateTime.now(),
    );

    _celebratedRecords[id] = completedSet.weight;
    _pendingPersonalRecord = record;
  }

  void _refreshPersonalRecords() {
    final previousRecords = {
      for (final record in _personalRecords)
        (record.exerciseId ?? record.exerciseName): record,
    };
    final records = <String, WorkoutPersonalRecord>{};

    for (final exercise in session.exercises) {
      if (!_isWeightRecordExercise(exercise)) {
        continue;
      }

      final previousWeight = _getHistoricalMaximumWeight(exercise);

      if (previousWeight == null) {
        continue;
      }

      final id = exercise.exercise.id;

      for (final set in exercise.sets) {
        if (!_isWeightRecordSet(set) || set.weight <= previousWeight) {
          continue;
        }

        final existing = records[id];
        if (existing != null &&
            (existing.currentWeight > set.weight ||
                (existing.currentWeight == set.weight &&
                    existing.repetitions >= set.repetitions))) {
          continue;
        }

        final oldRecord = previousRecords[id];
        final pending = _pendingPersonalRecord;
        final date = oldRecord != null && oldRecord.currentWeight == set.weight
            ? oldRecord.recordDate
            : pending != null &&
                  pending.exerciseId == id &&
                  pending.currentWeight == set.weight
            ? pending.recordDate
            : DateTime.now();

        records[id] = WorkoutPersonalRecord(
          exerciseName: exercise.exercise.name,
          exerciseId: id,
          previousWeight: previousWeight,
          currentWeight: set.weight,
          repetitions: set.repetitions,
          recordDate: date,
        );
      }
    }

    _personalRecords
      ..clear()
      ..addAll(records.values);

    final pending = _pendingPersonalRecord;
    if (pending != null) {
      final validRecord = records[pending.exerciseId ?? pending.exerciseName];
      if (validRecord == null ||
          validRecord.currentWeight < pending.currentWeight) {
        _pendingPersonalRecord = null;
      }
    }
  }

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

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _startTimer() {
    _cancelTimer();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!isActive) return;

      session.elapsedDuration = elapsedDuration;

      _updateRestTimer();
      _publishTime();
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
    _cancelTimer();
    _stopwatch.stop();

    session.elapsedDuration = elapsedDuration;

    _remainingRestSeconds = 0;
    _restEndTime = null;
    _publishTime();
  }

  @override
  void dispose() {
    _cancelTimer();
    _stopwatch.stop();

    _restEndTime = null;
    _pendingPersonalRecord = null;

    _exerciseHistoryCache.clear();
    _personalRecords.clear();
    _celebratedRecords.clear();

    _time.dispose();
    super.dispose();
  }
}

// Bir hareket için yalnızca gerektiğinde hazırlanan geçmiş indeksi.
class _ExerciseHistory {
  const _ExerciseHistory(this.previousSets, this.maximumWeight);

  final Map<int, WorkoutSet> previousSets;
  final double? maximumWeight;
}
