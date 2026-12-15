import 'dart:math';

import 'workout_exercise.dart';
import 'workout_personal_record.dart';

enum WorkoutSessionType { planned, free }

enum WorkoutSessionStatus { notStarted, active, paused, completed, cancelled }

class WorkoutSession {
  WorkoutSession({
    String? id,
    required this.title,
    required this.type,
    required this.exercises,
    this.programName,
    this.trainerName,
    this.estimatedMinutes = 0,
    WorkoutSessionStatus status = WorkoutSessionStatus.notStarted,
  }) : id = id ?? _createId(),
       _isSnapshot = false,
       _status = status,
       _startedAt = null,
       _finishedAt = null,
       _elapsedDuration = Duration.zero,
       _note = '';

  WorkoutSession.snapshot(WorkoutSession source)
    : id = source.id,
      _isSnapshot = true,
      title = source.title,
      type = source.type,
      programName = source.programName,
      trainerName = source.trainerName,
      estimatedMinutes = source.estimatedMinutes,
      exercises = List.unmodifiable(
        source.exercises.map(WorkoutExercise.snapshot),
      ),
      _personalRecords = source.personalRecords,
      _status = source.status,
      _startedAt = source.startedAt,
      _finishedAt = source.finishedAt,
      _elapsedDuration = source.elapsedDuration,
      _note = source.note;

  // Antrenman kimliği

  final String id;

  static final Random _random = Random.secure();

  static String _createId() {
    return List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  final bool _isSnapshot;

  // Antrenman durumu

  List<WorkoutPersonalRecord> _personalRecords = const [];
  List<WorkoutPersonalRecord> get personalRecords => _personalRecords;

  void capturePersonalRecords(Iterable<WorkoutPersonalRecord> records) {
    if (_isSnapshot || !isOngoing) {
      throw StateError('Only an ongoing workout can capture records.');
    }
    _personalRecords = List.unmodifiable(records);
  }

  WorkoutSessionStatus _status;

  WorkoutSessionStatus get status => _status;

  set status(WorkoutSessionStatus value) {
    if (_isSnapshot) {
      throw UnsupportedError('Workout history is read-only.');
    }

    _status = value;
  }

  // Başlangıç zamanı

  DateTime? _startedAt;

  DateTime? get startedAt => _startedAt;

  set startedAt(DateTime? value) {
    if (_isSnapshot) {
      throw UnsupportedError('Workout history is read-only.');
    }

    _startedAt = value;
  }

  // Bitiş zamanı

  DateTime? _finishedAt;

  DateTime? get finishedAt => _finishedAt;

  set finishedAt(DateTime? value) {
    if (_isSnapshot) {
      throw UnsupportedError('Workout history is read-only.');
    }

    _finishedAt = value;
  }

  // Antrenman süresi

  Duration _elapsedDuration;

  Duration get elapsedDuration => _elapsedDuration;

  set elapsedDuration(Duration value) {
    if (_isSnapshot) {
      throw UnsupportedError('Workout history is read-only.');
    }

    _elapsedDuration = value;
  }

  // Antrenman notu

  String _note;

  String get note => _note;

  set note(String value) {
    if (_isSnapshot) {
      throw UnsupportedError('Workout history is read-only.');
    }

    _note = value;
  }

  // Antrenman bilgileri

  final String title;
  final WorkoutSessionType type;

  final String? programName;
  final String? trainerName;

  final int estimatedMinutes;

  final List<WorkoutExercise> exercises;

  // Antrenman hesaplamaları

  int get exerciseCount => exercises.length;

  int get totalSetCount {
    return exercises.fold(0, (total, exercise) => total + exercise.setCount);
  }

  int get completedSetCount {
    return exercises.fold(
      0,
      (total, exercise) => total + exercise.completedSetCount,
    );
  }

  int get completedExerciseCount {
    return exercises.where((exercise) => exercise.isCompleted).length;
  }

  int get performedExerciseCount {
    return exercises.where((exercise) => exercise.completedSetCount > 0).length;
  }

  double get totalVolume {
    return exercises.fold(
      0.0,
      (total, exercise) => total + exercise.totalVolume,
    );
  }

  double get progress {
    if (totalSetCount == 0) {
      return 0;
    }

    return completedSetCount / totalSetCount;
  }

  int get progressPercentage {
    return (progress * 100).round();
  }

  bool get isFreeWorkout {
    return type == WorkoutSessionType.free;
  }

  bool get isOngoing {
    return status == WorkoutSessionStatus.active ||
        status == WorkoutSessionStatus.paused;
  }
}
