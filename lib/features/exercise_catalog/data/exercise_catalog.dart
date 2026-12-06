import 'package:flutter/foundation.dart';

import 'package:gymtactx/features/exercise_catalog/model/exercise_ids.dart';
import '../model/exercise.dart';
import '../model/exercise_detail.dart';

class ExerciseCatalog extends ChangeNotifier {
  ExerciseCatalog(Iterable<ExerciseDetail> details) {
    replaceDetails(details);
  }

  static final shared = ExerciseCatalog(_demoDetails());

  late List<ExerciseDetail> _details;
  List<ExerciseDetail> get details => _details;

  void replaceDetails(Iterable<ExerciseDetail> details) {
    final next = List<ExerciseDetail>.unmodifiable(
      details.map(ExerciseDetail.snapshot),
    );
    final ids = <String>{};
    for (final detail in next) {
      if (detail.id != detail.exercise.id || !ids.add(detail.id)) {
        throw ArgumentError('Invalid or duplicate exercise ID: ${detail.id}');
      }
    }
    _details = next;
    notifyListeners();
  }

  static const Exercise benchPress = Exercise(
    name: 'Bench Press',
    id: ExerciseIds.benchPress,
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.chest,
  );

  static const Exercise latPulldown = Exercise(
    name: 'Lat Pulldown',
    id: ExerciseIds.latPulldown,
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.back,
  );

  static const Exercise squat = Exercise(
    name: 'Squat',
    id: ExerciseIds.squat,
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.leg,
  );

  static const Exercise shoulderPress = Exercise(
    name: 'Shoulder Press',
    id: ExerciseIds.shoulderPress,
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.shoulder,
  );

  static const Exercise barbellCurl = Exercise(
    name: 'Barbell Curl',
    id: ExerciseIds.barbellCurl,
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.biceps,
  );

  static const Exercise tricepsPushdown = Exercise(
    name: 'Triceps Pushdown',
    id: ExerciseIds.tricepsPushdown,
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.triceps,
  );

  static const Exercise wristCurl = Exercise(
    name: 'Wrist Curl',
    id: ExerciseIds.wristCurl,
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.forearm,
  );

  static const Exercise deadlift = Exercise(
    name: 'Deadlift',
    id: ExerciseIds.deadlift,
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.back,
  );

  static const Exercise dumbbellPress = Exercise(
    name: 'Dumbbell Bench Press',
    id: ExerciseIds.dumbbellBenchPress,
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.chest,
  );

  static const Exercise legPress = Exercise(
    name: 'Leg Press',
    id: ExerciseIds.legPress,
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.leg,
  );

  static const Exercise seatedCableRow = Exercise(
    name: 'Seated Cable Row',
    id: ExerciseIds.seatedCableRow,
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.back,
  );

  static const Exercise hammerCurl = Exercise(
    name: 'Hammer Curl',
    id: ExerciseIds.hammerCurl,
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.biceps,
  );

  static List<ExerciseDetail> _demoDetails() {
    return const [
      ExerciseDetail(
        id: 'exercise_001',
        exercise: benchPress,
        description:
            'Göğüs kaslarının gelişimini destekleyen '
            'temel kuvvet hareketlerinden biridir.',
        difficulty: ExerciseDifficulty.intermediate,
        equipment: ExerciseEquipment.barbell,
        secondaryMuscles: [MuscleGroup.triceps, MuscleGroup.shoulder],
        instructions: [
          'Bench üzerine sırtüstü uzan.',
          'Ayaklarını yere sağlam şekilde yerleştir.',
          'Barı omuz genişliğinden biraz daha açık kavra.',
          'Barı kontrollü şekilde göğsüne doğru indir.',
          'Barı kontrollü şekilde yukarı it.',
        ],
        commonMistakes: [
          'Barı göğüsten sektirmek.',
          'Kalçayı bench üzerinden kaldırmak.',
          'Kontrol edilemeyecek ağırlık kullanmak.',
        ],
        alternativeExerciseIds: ['exercise_009'],
      ),
      ExerciseDetail(
        id: 'exercise_002',
        exercise: latPulldown,
        description:
            'Sırt kaslarını geliştirmeye yönelik '
            'makine hareketidir.',
        difficulty: ExerciseDifficulty.beginner,
        equipment: ExerciseEquipment.machine,
        secondaryMuscles: [MuscleGroup.biceps, MuscleGroup.forearm],
        instructions: [
          'Makinenin oturma yüksekliğini ayarla.',
          'Barı iki elinle kavra.',
          'Barı göğsünün üst kısmına doğru çek.',
          'Kontrollü şekilde başlangıç pozisyonuna dön.',
        ],
        commonMistakes: [
          'Gövdeyi aşırı sallamak.',
          'Barı ense arkasına çekmek.',
          'Ağırlığı kontrolsüz bırakmak.',
        ],
        alternativeExerciseIds: ['exercise_011'],
      ),
      ExerciseDetail(
        id: 'exercise_003',
        exercise: squat,
        description:
            'Alt vücut kaslarını ve genel kuvveti '
            'geliştirmeye yardımcı olan bileşik harekettir.',
        difficulty: ExerciseDifficulty.intermediate,
        equipment: ExerciseEquipment.barbell,
        instructions: [
          'Ayaklarını rahat bir genişlikte aç.',
          'Karın kaslarını sık ve gövdeni sabitle.',
          'Kalça ve dizlerini bükerek kontrollü alçal.',
          'Ayaklarından güç alarak başlangıç konumuna dön.',
        ],
        commonMistakes: [
          'Dizlerin kontrolsüz şekilde içe kapanması.',
          'Topukların yerden kalkması.',
          'Bel pozisyonunun kontrolünü kaybetmek.',
        ],
        alternativeExerciseIds: ['exercise_010'],
      ),
      ExerciseDetail(
        id: 'exercise_004',
        exercise: shoulderPress,
        description:
            'Omuz kaslarının kuvvet ve gelişimini '
            'destekleyen bir itiş hareketidir.',
        difficulty: ExerciseDifficulty.intermediate,
        equipment: ExerciseEquipment.dumbbell,
        secondaryMuscles: [MuscleGroup.triceps],
        instructions: [
          'Dambılları omuz seviyesine getir.',
          'Gövdeni sabit tut.',
          'Dambılları başının üzerine doğru it.',
          'Kontrollü şekilde omuz seviyesine indir.',
        ],
        commonMistakes: [
          'Beli aşırı geriye doğru bükmek.',
          'Hareketi kontrolsüz uygulamak.',
        ],
      ),
      ExerciseDetail(
        id: 'exercise_005',
        exercise: barbellCurl,
        description:
            'Biceps kaslarını geliştirmeye yönelik '
            'temel izolasyon hareketidir.',
        difficulty: ExerciseDifficulty.beginner,
        equipment: ExerciseEquipment.barbell,
        secondaryMuscles: [MuscleGroup.forearm],
        instructions: [
          'Barı avuç içlerin yukarı bakacak şekilde kavra.',
          'Dirseklerini gövdene yakın tut.',
          'Barı kontrollü şekilde yukarı kaldır.',
          'Başlangıç pozisyonuna kontrollü dön.',
        ],
        commonMistakes: [
          'Gövdeyi sallamak.',
          'Dirsekleri gereğinden fazla hareket ettirmek.',
        ],
        alternativeExerciseIds: ['exercise_012'],
      ),
      ExerciseDetail(
        id: 'exercise_006',
        exercise: tricepsPushdown,
        description:
            'Arka kol kaslarının gelişimini destekleyen '
            'kablo hareketidir.',
        difficulty: ExerciseDifficulty.beginner,
        equipment: ExerciseEquipment.cable,
        instructions: [
          'Kablo aparatını iki elinle kavra.',
          'Dirseklerini gövdene yakın tut.',
          'Aparatı aşağı doğru it.',
          'Kontrollü şekilde başlangıç konumuna dön.',
        ],
        commonMistakes: [
          'Dirsekleri ileri geri hareket ettirmek.',
          'Gövde ağırlığını kullanarak aparatı itmek.',
        ],
      ),
      ExerciseDetail(
        id: 'exercise_007',
        exercise: wristCurl,
        description:
            'Ön kol kaslarının gelişimini destekleyen '
            'bir izolasyon hareketidir.',
        difficulty: ExerciseDifficulty.beginner,
        equipment: ExerciseEquipment.dumbbell,
        instructions: [
          'Ön kollarını sabit bir yüzeye yerleştir.',
          'Dambılı kontrollü şekilde kavra.',
          'Bileğini rahat hareket açıklığında bük.',
          'Kontrollü şekilde başlangıç pozisyonuna dön.',
        ],
        commonMistakes: [
          'Çok ağır dambıl kullanmak.',
          'Ön kolu destek yüzeyinden kaldırmak.',
        ],
      ),
      ExerciseDetail(
        id: 'exercise_008',
        exercise: deadlift,
        description:
            'Sırt, kalça ve arka bacak kaslarını '
            'çalıştıran bileşik kuvvet hareketidir.',
        difficulty: ExerciseDifficulty.advanced,
        equipment: ExerciseEquipment.barbell,
        secondaryMuscles: [MuscleGroup.leg, MuscleGroup.forearm],
        instructions: [
          'Ayaklarını barın altına uygun şekilde yerleştir.',
          'Kalçadan eğilerek barı kavra.',
          'Omurganı nötr konumda tut.',
          'Kalça ve dizlerini açarak doğrul.',
          'Barı kontrollü şekilde yere indir.',
        ],
        commonMistakes: [
          'Barı vücuttan uzaklaştırmak.',
          'Omurga kontrolünü kaybetmek.',
          'Hareketi ani şekilde başlatmak.',
        ],
      ),
      ExerciseDetail(
        id: 'exercise_009',
        exercise: dumbbellPress,
        description:
            'Göğüs kaslarını dambıllarla çalıştıran '
            'temel itiş hareketidir.',
        difficulty: ExerciseDifficulty.intermediate,
        equipment: ExerciseEquipment.dumbbell,
        secondaryMuscles: [MuscleGroup.triceps, MuscleGroup.shoulder],
        instructions: [
          'Bench üzerine sırtüstü uzan.',
          'Dambılları göğüs seviyesinde konumlandır.',
          'Dambılları kontrollü şekilde yukarı it.',
          'Başlangıç pozisyonuna dön.',
        ],
        commonMistakes: [
          'Dambılları kontrolsüz indirmek.',
          'Bilek pozisyonunu bozmak.',
        ],
        alternativeExerciseIds: ['exercise_001'],
      ),
      ExerciseDetail(
        id: 'exercise_010',
        exercise: legPress,
        description:
            'Alt vücut kaslarını çalıştıran '
            'makine destekli bir harekettir.',
        difficulty: ExerciseDifficulty.beginner,
        equipment: ExerciseEquipment.machine,
        instructions: [
          'Makinenin oturma pozisyonunu ayarla.',
          'Ayaklarını platforma yerleştir.',
          'Platformu kontrollü şekilde it.',
          'Bel pozisyonunu koruyarak platformu geri indir.',
        ],
        commonMistakes: [
          'Dizleri sert şekilde kilitlemek.',
          'Kalçayı oturma yüzeyinden kaldırmak.',
        ],
        alternativeExerciseIds: ['exercise_003'],
      ),
      ExerciseDetail(
        id: 'exercise_011',
        exercise: seatedCableRow,
        description: 'Sırt kaslarını çalıştıran yatay çekiş hareketidir.',
        difficulty: ExerciseDifficulty.beginner,
        equipment: ExerciseEquipment.cable,
        secondaryMuscles: [MuscleGroup.biceps],
        instructions: [
          'Makineye otur ve aparatı kavra.',
          'Gövdeni sabit tut.',
          'Aparatı karın bölgene doğru çek.',
          'Kollarını kontrollü şekilde uzat.',
        ],
        commonMistakes: [
          'Gövdeyi aşırı geriye yatırmak.',
          'Ağırlığı kontrolsüz bırakmak.',
        ],
        alternativeExerciseIds: ['exercise_002'],
      ),
      ExerciseDetail(
        id: 'exercise_012',
        exercise: hammerCurl,
        description:
            'Biceps ve ön kol kaslarını çalıştıran '
            'dambıl hareketidir.',
        difficulty: ExerciseDifficulty.beginner,
        equipment: ExerciseEquipment.dumbbell,
        secondaryMuscles: [MuscleGroup.forearm],
        instructions: [
          'Dambılları avuç içlerin birbirine bakacak '
              'şekilde tut.',
          'Dirseklerini gövdene yakın konumlandır.',
          'Dambılları kontrollü şekilde kaldır.',
          'Başlangıç pozisyonuna dön.',
        ],
        commonMistakes: [
          'Gövdeyi sallamak.',
          'Bilekleri gereksiz şekilde bükmek.',
        ],
        alternativeExerciseIds: ['exercise_005'],
      ),
    ];
  }
}
