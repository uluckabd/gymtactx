import '../../program/model/exercise.dart';
import '../model/exercise_detail.dart';
import '../model/fitness_article.dart';
import '../model/gym_announcement.dart';
import '../model/workout_template.dart';

class ExploreMockData {
  const ExploreMockData();

  // Salon bilgileri

  static const String demoGymId = 'gym_001';
  static const String demoGymName = 'Power Gym';

  // Salon haberleri

  List<GymAnnouncement> getGymAnnouncements(String? gymId) {
    if (gymId == null) return [];

    final DateTime now = DateTime.now();

    final List<GymAnnouncement> announcements = [
      GymAnnouncement(
        id: 'announcement_001',
        gymId: demoGymId,
        title: 'Yeni ekipmanlarımız geldi!',
        summary: 'Salonumuza yeni nesil antrenman makineleri eklendi.',
        content:
            'Salonumuza yeni leg press ve cable crossover '
            'makineleri eklenmiştir. Tüm üyelerimiz yeni '
            'ekipmanlarımızı kullanabilir.',
        type: GymAnnouncementType.equipment,
        publishedAt: now,
      ),
      GymAnnouncement(
        id: 'announcement_002',
        gymId: demoGymId,
        title: 'Çalışma saatlerimiz değişti',
        summary: 'Yeni çalışma saatlerimizi inceleyebilirsin.',
        content:
            'Salonumuz hafta içi 07.00-23.00, '
            'hafta sonu ise 09.00-21.00 saatleri arasında '
            'hizmet verecektir.',
        type: GymAnnouncementType.important,
        publishedAt: now.subtract(const Duration(days: 1)),
      ),
      GymAnnouncement(
        id: 'announcement_003',
        gymId: demoGymId,
        title: 'Grup dersleri başlıyor',
        summary: 'Yeni grup antrenmanlarımıza katılabilirsin.',
        content:
            'Pazartesi ve çarşamba günleri saat 18.00’da '
            'grup antrenmanları gerçekleştirilecektir. '
            'Katılım için salon yönetimiyle iletişime geçebilirsin.',
        type: GymAnnouncementType.event,
        publishedAt: now.subtract(const Duration(days: 2)),
      ),
    ];

    return announcements
        .where((announcement) => announcement.gymId == gymId)
        .toList()
      ..sort((a, b) => b.publishedAt.compareTo(a.publishedAt));
  }

  // Mevcut Exercise modelinden hareketler

  static const Exercise _benchPress = Exercise(
    name: 'Bench Press',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.chest,
  );

  static const Exercise _latPulldown = Exercise(
    name: 'Lat Pulldown',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.back,
  );

  static const Exercise _squat = Exercise(
    name: 'Squat',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.leg,
  );

  static const Exercise _shoulderPress = Exercise(
    name: 'Shoulder Press',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.shoulder,
  );

  static const Exercise _barbellCurl = Exercise(
    name: 'Barbell Curl',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.biceps,
  );

  static const Exercise _tricepsPushdown = Exercise(
    name: 'Triceps Pushdown',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.triceps,
  );

  static const Exercise _wristCurl = Exercise(
    name: 'Wrist Curl',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.forearm,
  );

  static const Exercise _deadlift = Exercise(
    name: 'Deadlift',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.back,
  );

  static const Exercise _dumbbellPress = Exercise(
    name: 'Dumbbell Bench Press',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.chest,
  );

  static const Exercise _legPress = Exercise(
    name: 'Leg Press',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.leg,
  );

  static const Exercise _seatedCableRow = Exercise(
    name: 'Seated Cable Row',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.back,
  );

  static const Exercise _hammerCurl = Exercise(
    name: 'Hammer Curl',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.biceps,
  );

  // Hareket detayları

  List<ExerciseDetail> getExerciseDetails() {
    return const [
      ExerciseDetail(
        id: 'exercise_001',
        exercise: _benchPress,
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
        exercise: _latPulldown,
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
        exercise: _squat,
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
        exercise: _shoulderPress,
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
        exercise: _barbellCurl,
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
        exercise: _tricepsPushdown,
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
        exercise: _wristCurl,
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
        exercise: _deadlift,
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
        exercise: _dumbbellPress,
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
        exercise: _legPress,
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
        exercise: _seatedCableRow,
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
        exercise: _hammerCurl,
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

  // Hareket filtreleme

  List<ExerciseDetail> filterExercises({
    String query = '',
    MuscleGroup? muscleGroup,
    ExerciseEquipment? equipment,
    ExerciseDifficulty? difficulty,
  }) {
    final String normalizedQuery = query.trim().toLowerCase();

    return getExerciseDetails().where((detail) {
      final bool matchesQuery = detail.exercise.name.toLowerCase().contains(
        normalizedQuery,
      );

      final bool matchesMuscle =
          muscleGroup == null || detail.exercise.muscleGroup == muscleGroup;

      final bool matchesEquipment =
          equipment == null || detail.equipment == equipment;

      final bool matchesDifficulty =
          difficulty == null || detail.difficulty == difficulty;

      return matchesQuery &&
          matchesMuscle &&
          matchesEquipment &&
          matchesDifficulty;
    }).toList();
  }

  // Alternatif hareketler

  List<ExerciseDetail> getAlternativeExercises(ExerciseDetail detail) {
    return getExerciseDetails()
        .where(
          (exercise) => detail.alternativeExerciseIds.contains(exercise.id),
        )
        .toList();
  }

  // Hazır antrenman programları

  List<WorkoutTemplate> getWorkoutTemplates() {
    return const [
      WorkoutTemplate(
        id: 'template_001',
        title: 'Full Body',
        description:
            'Haftada üç gün tüm vücudu çalıştırmaya '
            'yönelik başlangıç seviyesi program.',
        difficulty: ExerciseDifficulty.beginner,
        goal: WorkoutGoal.generalFitness,
        durationWeeks: 8,
        isPopular: true,
        workoutDays: [
          TemplateWorkoutDay(
            dayNumber: 1,
            title: 'Full Body A',
            exercises: [
              TemplateExercise(
                exercise: _legPress,
                setCount: 3,
                repetitions: 12,
              ),
              TemplateExercise(
                exercise: _dumbbellPress,
                setCount: 3,
                repetitions: 10,
              ),
              TemplateExercise(
                exercise: _latPulldown,
                setCount: 3,
                repetitions: 12,
              ),
            ],
          ),
          TemplateWorkoutDay(
            dayNumber: 2,
            title: 'Full Body B',
            exercises: [
              TemplateExercise(
                exercise: _legPress,
                setCount: 3,
                repetitions: 12,
              ),
              TemplateExercise(
                exercise: _shoulderPress,
                setCount: 3,
                repetitions: 10,
              ),
              TemplateExercise(
                exercise: _seatedCableRow,
                setCount: 3,
                repetitions: 12,
              ),
            ],
          ),
          TemplateWorkoutDay(
            dayNumber: 3,
            title: 'Full Body C',
            exercises: [
              TemplateExercise(
                exercise: _legPress,
                setCount: 3,
                repetitions: 12,
              ),
              TemplateExercise(
                exercise: _dumbbellPress,
                setCount: 3,
                repetitions: 10,
              ),
              TemplateExercise(
                exercise: _latPulldown,
                setCount: 3,
                repetitions: 12,
              ),
              TemplateExercise(
                exercise: _hammerCurl,
                setCount: 2,
                repetitions: 12,
              ),
            ],
          ),
        ],
      ),
      WorkoutTemplate(
        id: 'template_002',
        title: 'Push Pull Legs',
        description:
            'İtiş, çekiş ve bacak antrenmanlarından '
            'oluşan orta seviye program.',
        difficulty: ExerciseDifficulty.intermediate,
        goal: WorkoutGoal.muscleGain,
        durationWeeks: 12,
        isPopular: true,
        workoutDays: [
          _pushDayA,
          _pullDayA,
          _legDayA,
          _pushDayB,
          _pullDayB,
          _legDayB,
        ],
      ),
      WorkoutTemplate(
        id: 'template_003',
        title: 'Upper / Lower',
        description:
            'Üst ve alt vücut antrenmanlarını '
            'ayıran dört günlük program.',
        difficulty: ExerciseDifficulty.intermediate,
        goal: WorkoutGoal.muscleGain,
        durationWeeks: 8,
        isPopular: true,
        workoutDays: [_upperDayA, _lowerDayA, _upperDayB, _lowerDayB],
      ),
    ];
  }

  // Push Pull Legs antrenman günleri

  static const TemplateWorkoutDay _pushDayA = TemplateWorkoutDay(
    dayNumber: 1,
    title: 'Push A',
    exercises: [
      TemplateExercise(exercise: _benchPress, setCount: 3, repetitions: 8),
      TemplateExercise(exercise: _shoulderPress, setCount: 3, repetitions: 10),
      TemplateExercise(
        exercise: _tricepsPushdown,
        setCount: 3,
        repetitions: 12,
      ),
    ],
  );

  static const TemplateWorkoutDay _pullDayA = TemplateWorkoutDay(
    dayNumber: 2,
    title: 'Pull A',
    exercises: [
      TemplateExercise(exercise: _latPulldown, setCount: 3, repetitions: 10),
      TemplateExercise(exercise: _seatedCableRow, setCount: 3, repetitions: 10),
      TemplateExercise(exercise: _barbellCurl, setCount: 3, repetitions: 12),
    ],
  );

  static const TemplateWorkoutDay _legDayA = TemplateWorkoutDay(
    dayNumber: 3,
    title: 'Legs A',
    exercises: [
      TemplateExercise(
        exercise: _squat,
        setCount: 3,
        repetitions: 8,
        restSeconds: 120,
      ),
      TemplateExercise(exercise: _legPress, setCount: 3, repetitions: 12),
    ],
  );

  static const TemplateWorkoutDay _pushDayB = TemplateWorkoutDay(
    dayNumber: 4,
    title: 'Push B',
    exercises: [
      TemplateExercise(exercise: _dumbbellPress, setCount: 3, repetitions: 10),
      TemplateExercise(exercise: _shoulderPress, setCount: 3, repetitions: 10),
      TemplateExercise(
        exercise: _tricepsPushdown,
        setCount: 3,
        repetitions: 12,
      ),
    ],
  );

  static const TemplateWorkoutDay _pullDayB = TemplateWorkoutDay(
    dayNumber: 5,
    title: 'Pull B',
    exercises: [
      TemplateExercise(exercise: _latPulldown, setCount: 3, repetitions: 10),
      TemplateExercise(exercise: _seatedCableRow, setCount: 3, repetitions: 12),
      TemplateExercise(exercise: _hammerCurl, setCount: 3, repetitions: 12),
    ],
  );

  static const TemplateWorkoutDay _legDayB = TemplateWorkoutDay(
    dayNumber: 6,
    title: 'Legs B',
    exercises: [
      TemplateExercise(
        exercise: _squat,
        setCount: 3,
        repetitions: 10,
        restSeconds: 120,
      ),
      TemplateExercise(exercise: _legPress, setCount: 3, repetitions: 12),
    ],
  );

  // Upper Lower antrenman günleri

  static const TemplateWorkoutDay _upperDayA = TemplateWorkoutDay(
    dayNumber: 1,
    title: 'Upper A',
    exercises: [
      TemplateExercise(exercise: _benchPress, setCount: 3, repetitions: 8),
      TemplateExercise(exercise: _latPulldown, setCount: 3, repetitions: 10),
      TemplateExercise(exercise: _shoulderPress, setCount: 3, repetitions: 10),
      TemplateExercise(exercise: _barbellCurl, setCount: 2, repetitions: 12),
    ],
  );

  static const TemplateWorkoutDay _lowerDayA = TemplateWorkoutDay(
    dayNumber: 2,
    title: 'Lower A',
    exercises: [
      TemplateExercise(exercise: _squat, setCount: 3, repetitions: 8),
      TemplateExercise(exercise: _legPress, setCount: 3, repetitions: 12),
    ],
  );

  static const TemplateWorkoutDay _upperDayB = TemplateWorkoutDay(
    dayNumber: 3,
    title: 'Upper B',
    exercises: [
      TemplateExercise(exercise: _dumbbellPress, setCount: 3, repetitions: 10),
      TemplateExercise(exercise: _seatedCableRow, setCount: 3, repetitions: 10),
      TemplateExercise(exercise: _shoulderPress, setCount: 3, repetitions: 10),
      TemplateExercise(
        exercise: _tricepsPushdown,
        setCount: 2,
        repetitions: 12,
      ),
    ],
  );

  static const TemplateWorkoutDay _lowerDayB = TemplateWorkoutDay(
    dayNumber: 4,
    title: 'Lower B',
    exercises: [
      TemplateExercise(exercise: _squat, setCount: 3, repetitions: 10),
      TemplateExercise(exercise: _legPress, setCount: 3, repetitions: 12),
    ],
  );

  // Popüler programlar

  List<WorkoutTemplate> getPopularPrograms() {
    return getWorkoutTemplates().where((program) => program.isPopular).toList();
  }

  // Program filtreleme

  List<WorkoutTemplate> filterPrograms({
    String query = '',
    ExerciseDifficulty? difficulty,
    WorkoutGoal? goal,
  }) {
    final String normalizedQuery = query.trim().toLowerCase();

    return getWorkoutTemplates().where((program) {
      final bool matchesQuery = program.title.toLowerCase().contains(
        normalizedQuery,
      );

      final bool matchesDifficulty =
          difficulty == null || program.difficulty == difficulty;

      final bool matchesGoal = goal == null || program.goal == goal;

      return matchesQuery && matchesDifficulty && matchesGoal;
    }).toList();
  }

  // Fitness rehberi

  List<FitnessArticle> getFitnessArticles() {
    final DateTime now = DateTime.now();

    return [
      FitnessArticle(
        id: 'article_001',
        title: 'Kas gelişiminde uykunun önemi',
        summary:
            'Düzenli uykunun toparlanma ve '
            'antrenman performansındaki rolü.',
        content:
            'Uyku, antrenman sonrası toparlanmanın önemli '
            'bir parçasıdır.\n\n'
            'Çoğu yetişkin için gecede 7-9 saat uyku '
            'genel bir hedef olabilir. Düzenli bir uyku '
            'programı oluşturmak ve dinlenmeye zaman '
            'ayırmak antrenman performansını destekler.',
        category: FitnessArticleCategory.recovery,
        readingTimeMinutes: 1,
        publishedAt: now,
      ),
      FitnessArticle(
        id: 'article_002',
        title: 'Progressive Overload nedir?',
        summary:
            'Antrenman performansını zaman içerisinde '
            'kademeli olarak geliştirme yöntemi.',
        content:
            'Progressive Overload, antrenman zorluğunun '
            'zaman içerisinde kademeli olarak '
            'artırılmasıdır.\n\n'
            'Ağırlık, tekrar veya set sayısı artırılarak '
            'uygulanabilir. Hareket tekniğini korumak '
            've yeterli toparlanma sağlamak önemlidir.',
        category: FitnessArticleCategory.training,
        readingTimeMinutes: 1,
        publishedAt: now.subtract(const Duration(days: 1)),
      ),
      FitnessArticle(
        id: 'article_003',
        title: 'Protein hakkında bilmen gerekenler',
        summary:
            'Proteinin kas gelişimi ve '
            'toparlanmadaki rolü.',
        content:
            'Protein, kas dokusunun korunması ve '
            'onarılmasında önemli bir besin öğesidir.\n\n'
            'Yumurta, süt ürünleri, balık, et ve '
            'baklagiller protein kaynakları arasındadır. '
            'Protein ihtiyacı kişinin fiziksel aktivitesine '
            've bireysel özelliklerine göre değişebilir.',
        category: FitnessArticleCategory.nutrition,
        readingTimeMinutes: 1,
        publishedAt: now.subtract(const Duration(days: 2)),
      ),
      FitnessArticle(
        id: 'article_004',
        title: 'Serbest ağırlık mı, makine mi?',
        summary:
            'Farklı antrenman ekipmanlarının '
            'temel özelliklerini keşfet.',
        content:
            'Serbest ağırlıklar hareket sırasında '
            'denge ve koordinasyon gerektirir.\n\n'
            'Makineler ise belirli hareket yolları '
            'sunabilir. Her iki ekipman türü de uygun '
            'teknik ve programlama ile kullanılabilir.',
        category: FitnessArticleCategory.equipment,
        readingTimeMinutes: 1,
        publishedAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }

  // Fitness rehberi filtreleme

  List<FitnessArticle> filterArticles({
    String query = '',
    FitnessArticleCategory? category,
  }) {
    final String normalizedQuery = query.trim().toLowerCase();

    return getFitnessArticles().where((article) {
      final bool matchesQuery =
          article.title.toLowerCase().contains(normalizedQuery) ||
          article.summary.toLowerCase().contains(normalizedQuery);

      final bool matchesCategory =
          category == null || article.category == category;

      return matchesQuery && matchesCategory;
    }).toList();
  }
}
