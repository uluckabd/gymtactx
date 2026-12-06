abstract final class ExerciseIds {
  static const barbellCurl = 'exercise_005';
  static const benchPress = 'exercise_001';
  static const boxJump = 'exercise_box_jump';
  static const cableFly = 'exercise_cable_fly';
  static const crunch = 'exercise_crunch';
  static const cycling = 'exercise_cycling';
  static const deadlift = 'exercise_008';
  static const dumbbellBenchPress = 'exercise_009';
  static const dumbbellRow = 'exercise_dumbbell_row';
  static const hammerCurl = 'exercise_012';
  static const hamstringStretch = 'exercise_hamstring_stretch';
  static const hipMobility = 'exercise_hip_mobility';
  static const inclineDumbbellPress = 'exercise_incline_dumbbell_press';
  static const jumpRope = 'exercise_jump_rope';
  static const jumpSquat = 'exercise_jump_squat';
  static const latPulldown = 'exercise_002';
  static const lateralRaise = 'exercise_lateral_raise';
  static const legPress = 'exercise_010';
  static const legRaise = 'exercise_leg_raise';
  static const medicineBallSlam = 'exercise_medicine_ball_slam';
  static const plank = 'exercise_plank';
  static const powerClean = 'exercise_power_clean';
  static const seatedCableRow = 'exercise_011';
  static const shoulderMobility = 'exercise_shoulder_mobility';
  static const shoulderPress = 'exercise_004';
  static const squat = 'exercise_003';
  static const treadmill = 'exercise_treadmill';
  static const tricepsPushdown = 'exercise_006';
  static const wristCurl = 'exercise_007';
}

const _knownExerciseIds = <String, String>{
  'Barbell Curl': ExerciseIds.barbellCurl,
  'Bench Press': ExerciseIds.benchPress,
  'Box Jump': ExerciseIds.boxJump,
  'Cable Fly': ExerciseIds.cableFly,
  'Crunch': ExerciseIds.crunch,
  'Cycling': ExerciseIds.cycling,
  'Deadlift': ExerciseIds.deadlift,
  'Dumbbell Bench Press': ExerciseIds.dumbbellBenchPress,
  'Dumbbell Row': ExerciseIds.dumbbellRow,
  'Hammer Curl': ExerciseIds.hammerCurl,
  'Hamstring Stretch': ExerciseIds.hamstringStretch,
  'Hip Mobility': ExerciseIds.hipMobility,
  'Incline Dumbbell Press': ExerciseIds.inclineDumbbellPress,
  'Jump Rope': ExerciseIds.jumpRope,
  'Jump Squat': ExerciseIds.jumpSquat,
  'Lat Pulldown': ExerciseIds.latPulldown,
  'Lateral Raise': ExerciseIds.lateralRaise,
  'Leg Press': ExerciseIds.legPress,
  'Leg Raise': ExerciseIds.legRaise,
  'Medicine Ball Slam': ExerciseIds.medicineBallSlam,
  'Plank': ExerciseIds.plank,
  'Power Clean': ExerciseIds.powerClean,
  'Seated Cable Row': ExerciseIds.seatedCableRow,
  'Shoulder Mobility': ExerciseIds.shoulderMobility,
  'Shoulder Press': ExerciseIds.shoulderPress,
  'Squat': ExerciseIds.squat,
  'Treadmill': ExerciseIds.treadmill,
  'Triceps Pushdown': ExerciseIds.tricepsPushdown,
  'Wrist Curl': ExerciseIds.wristCurl,
};

String exerciseIdForName(String name) =>
    _knownExerciseIds[name] ?? 'legacy:$name';
