import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/product/search/search_normalization.dart';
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

  // Hareket detayları

  List<ExerciseDetail> getExerciseDetails() => ExerciseCatalog.shared.details;

  // Hareket filtreleme

  List<ExerciseDetail> filterExercises({
    String query = '',
    MuscleGroup? muscleGroup,
    ExerciseEquipment? equipment,
    ExerciseDifficulty? difficulty,
  }) {
    final String normalizedQuery = normalizeSearch(query);

    return getExerciseDetails().where((detail) {
      final bool matchesQuery = normalizeSearch(
        detail.exercise.name,
        trim: false,
      ).contains(normalizedQuery);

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
                exercise: ExerciseCatalog.legPress,
                setCount: 3,
                repetitions: 12,
              ),
              TemplateExercise(
                exercise: ExerciseCatalog.dumbbellPress,
                setCount: 3,
                repetitions: 10,
              ),
              TemplateExercise(
                exercise: ExerciseCatalog.latPulldown,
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
                exercise: ExerciseCatalog.legPress,
                setCount: 3,
                repetitions: 12,
              ),
              TemplateExercise(
                exercise: ExerciseCatalog.shoulderPress,
                setCount: 3,
                repetitions: 10,
              ),
              TemplateExercise(
                exercise: ExerciseCatalog.seatedCableRow,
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
                exercise: ExerciseCatalog.legPress,
                setCount: 3,
                repetitions: 12,
              ),
              TemplateExercise(
                exercise: ExerciseCatalog.dumbbellPress,
                setCount: 3,
                repetitions: 10,
              ),
              TemplateExercise(
                exercise: ExerciseCatalog.latPulldown,
                setCount: 3,
                repetitions: 12,
              ),
              TemplateExercise(
                exercise: ExerciseCatalog.hammerCurl,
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
      TemplateExercise(
        exercise: ExerciseCatalog.benchPress,
        setCount: 3,
        repetitions: 8,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.shoulderPress,
        setCount: 3,
        repetitions: 10,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.tricepsPushdown,
        setCount: 3,
        repetitions: 12,
      ),
    ],
  );

  static const TemplateWorkoutDay _pullDayA = TemplateWorkoutDay(
    dayNumber: 2,
    title: 'Pull A',
    exercises: [
      TemplateExercise(
        exercise: ExerciseCatalog.latPulldown,
        setCount: 3,
        repetitions: 10,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.seatedCableRow,
        setCount: 3,
        repetitions: 10,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.barbellCurl,
        setCount: 3,
        repetitions: 12,
      ),
    ],
  );

  static const TemplateWorkoutDay _legDayA = TemplateWorkoutDay(
    dayNumber: 3,
    title: 'Legs A',
    exercises: [
      TemplateExercise(
        exercise: ExerciseCatalog.squat,
        setCount: 3,
        repetitions: 8,
        restSeconds: 120,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.legPress,
        setCount: 3,
        repetitions: 12,
      ),
    ],
  );

  static const TemplateWorkoutDay _pushDayB = TemplateWorkoutDay(
    dayNumber: 4,
    title: 'Push B',
    exercises: [
      TemplateExercise(
        exercise: ExerciseCatalog.dumbbellPress,
        setCount: 3,
        repetitions: 10,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.shoulderPress,
        setCount: 3,
        repetitions: 10,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.tricepsPushdown,
        setCount: 3,
        repetitions: 12,
      ),
    ],
  );

  static const TemplateWorkoutDay _pullDayB = TemplateWorkoutDay(
    dayNumber: 5,
    title: 'Pull B',
    exercises: [
      TemplateExercise(
        exercise: ExerciseCatalog.latPulldown,
        setCount: 3,
        repetitions: 10,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.seatedCableRow,
        setCount: 3,
        repetitions: 12,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.hammerCurl,
        setCount: 3,
        repetitions: 12,
      ),
    ],
  );

  static const TemplateWorkoutDay _legDayB = TemplateWorkoutDay(
    dayNumber: 6,
    title: 'Legs B',
    exercises: [
      TemplateExercise(
        exercise: ExerciseCatalog.squat,
        setCount: 3,
        repetitions: 10,
        restSeconds: 120,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.legPress,
        setCount: 3,
        repetitions: 12,
      ),
    ],
  );

  // Upper Lower antrenman günleri

  static const TemplateWorkoutDay _upperDayA = TemplateWorkoutDay(
    dayNumber: 1,
    title: 'Upper A',
    exercises: [
      TemplateExercise(
        exercise: ExerciseCatalog.benchPress,
        setCount: 3,
        repetitions: 8,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.latPulldown,
        setCount: 3,
        repetitions: 10,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.shoulderPress,
        setCount: 3,
        repetitions: 10,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.barbellCurl,
        setCount: 2,
        repetitions: 12,
      ),
    ],
  );

  static const TemplateWorkoutDay _lowerDayA = TemplateWorkoutDay(
    dayNumber: 2,
    title: 'Lower A',
    exercises: [
      TemplateExercise(
        exercise: ExerciseCatalog.squat,
        setCount: 3,
        repetitions: 8,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.legPress,
        setCount: 3,
        repetitions: 12,
      ),
    ],
  );

  static const TemplateWorkoutDay _upperDayB = TemplateWorkoutDay(
    dayNumber: 3,
    title: 'Upper B',
    exercises: [
      TemplateExercise(
        exercise: ExerciseCatalog.dumbbellPress,
        setCount: 3,
        repetitions: 10,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.seatedCableRow,
        setCount: 3,
        repetitions: 10,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.shoulderPress,
        setCount: 3,
        repetitions: 10,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.tricepsPushdown,
        setCount: 2,
        repetitions: 12,
      ),
    ],
  );

  static const TemplateWorkoutDay _lowerDayB = TemplateWorkoutDay(
    dayNumber: 4,
    title: 'Lower B',
    exercises: [
      TemplateExercise(
        exercise: ExerciseCatalog.squat,
        setCount: 3,
        repetitions: 10,
      ),
      TemplateExercise(
        exercise: ExerciseCatalog.legPress,
        setCount: 3,
        repetitions: 12,
      ),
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
    final String normalizedQuery = normalizeSearch(query);

    return getWorkoutTemplates().where((program) {
      final bool matchesQuery = normalizeSearch(
        program.title,
        trim: false,
      ).contains(normalizedQuery);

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
    final String normalizedQuery = normalizeSearch(query);

    return getFitnessArticles().where((article) {
      final bool matchesQuery =
          normalizeSearch(
            article.title,
            trim: false,
          ).contains(normalizedQuery) ||
          normalizeSearch(
            article.summary,
            trim: false,
          ).contains(normalizedQuery);

      final bool matchesCategory =
          category == null || article.category == category;

      return matchesQuery && matchesCategory;
    }).toList();
  }
}
