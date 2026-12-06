import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../model/gym_conditions.dart';
import '../model/gym_feedback.dart';
import '../model/gym_occupancy.dart';
import '../model/gym_occupancy_forecast.dart';
import '../model/live_equipment_usage.dart';
import '../model/live_exercise_usage.dart';
import '../model/smart_progress_analysis.dart';

class HomeMockData {
  const HomeMockData();

  static const String demoGymId = 'gym_001';
  static const String demoGymName = 'Power Gym';
  static const String demoMemberId = 'member_001';

  final AppStrings _strings = const AppStrings();

  // 1. Anlık salon yoğunluğu

  GymOccupancy? getGymOccupancy(String? gymId) {
    if (gymId != demoGymId) return null;

    return GymOccupancy(
      gymId: demoGymId,
      gymName: demoGymName,
      currentPeople: 36,
      capacity: 60,
      isOpen: true,
      updatedAt: DateTime.now(),
    );
  }

  // 2. Saatlik yoğunluk tahmini

  List<GymOccupancyForecast> getOccupancyForecasts(String? gymId) {
    if (gymId != demoGymId) return [];

    final DateTime now = DateTime.now();

    const List<int> hours = [6, 8, 10, 12, 14, 16, 18, 20];

    const List<List<double>> weeklyValues = [
      [12, 24, 37, 48, 76, 93, 84, 38],
      [10, 22, 35, 45, 68, 85, 78, 30],
      [12, 25, 38, 56, 78, 90, 72, 32],
      [10, 20, 30, 50, 72, 85, 70, 28],
      [15, 26, 40, 55, 80, 95, 76, 42],
      [28, 50, 72, 80, 65, 52, 40, 20],
      [20, 38, 55, 65, 48, 40, 30, 15],
    ];

    return List.generate(weeklyValues.length, (dayIndex) {
      final List<double> dailyValues = weeklyValues[dayIndex];

      return GymOccupancyForecast(
        gymId: demoGymId,
        weekday: dayIndex + 1,
        generatedAt: now,
        hourlyForecasts: List.generate(hours.length, (hourIndex) {
          final double percentage = dailyValues[hourIndex];

          return HourlyOccupancyForecast(
            hour: hours[hourIndex],
            occupancyPercentage: percentage,
            expectedPeople: (60 * percentage / 100).round(),
          );
        }),
      );
    });
  }

  GymOccupancyForecast? getForecastForDay({
    required String? gymId,
    required int weekday,
  }) {
    final List<GymOccupancyForecast> forecasts = getOccupancyForecasts(gymId);

    for (final forecast in forecasts) {
      if (forecast.weekday == weekday) {
        return forecast;
      }
    }

    return null;
  }

  // 3. Anlık hareket kullanımı

  List<LiveExerciseUsage> getLiveExerciseUsage(String? gymId) {
    if (gymId != demoGymId) return [];

    final DateTime now = DateTime.now();

    final List<LiveExerciseUsage> exercises = [
      LiveExerciseUsage(
        exerciseId: 'exercise_001',
        exercise: const Exercise(
          name: 'Bench Press',
          category: ExerciseCategory.strength,
          muscleGroup: MuscleGroup.chest,
        ),
        activePeople: 8,
        updatedAt: now,
      ),
      LiveExerciseUsage(
        exerciseId: 'exercise_002',
        exercise: const Exercise(
          name: 'Lat Pulldown',
          category: ExerciseCategory.strength,
          muscleGroup: MuscleGroup.back,
        ),
        activePeople: 6,
        updatedAt: now,
      ),
      LiveExerciseUsage(
        exerciseId: 'exercise_003',
        exercise: const Exercise(
          name: 'Squat',
          category: ExerciseCategory.strength,
          muscleGroup: MuscleGroup.leg,
        ),
        activePeople: 5,
        updatedAt: now,
      ),
      LiveExerciseUsage(
        exerciseId: 'exercise_004',
        exercise: const Exercise(
          name: 'Shoulder Press',
          category: ExerciseCategory.strength,
          muscleGroup: MuscleGroup.shoulder,
        ),
        activePeople: 4,
        updatedAt: now,
      ),
      LiveExerciseUsage(
        exerciseId: 'exercise_010',
        exercise: const Exercise(
          name: 'Leg Press',
          category: ExerciseCategory.strength,
          muscleGroup: MuscleGroup.leg,
        ),
        activePeople: 3,
        updatedAt: now,
      ),
    ];

    exercises.sort((a, b) => b.activePeople.compareTo(a.activePeople));

    return exercises;
  }

  // Anlık ekipman kullanımı

  List<LiveEquipmentUsage> getLiveEquipmentUsage(String? gymId) {
    if (gymId != demoGymId) return [];

    final DateTime now = DateTime.now();

    final List<LiveEquipmentUsage> equipment = [
      LiveEquipmentUsage(
        equipmentId: 'equipment_001',
        equipmentName: 'Bench Press İstasyonu',
        totalCount: 3,
        occupiedCount: 3,
        updatedAt: now,
        isEstimated: true,
      ),
      LiveEquipmentUsage(
        equipmentId: 'equipment_002',
        equipmentName: 'Cable Crossover',
        totalCount: 4,
        occupiedCount: 3,
        updatedAt: now,
        isEstimated: true,
      ),
      LiveEquipmentUsage(
        equipmentId: 'equipment_003',
        equipmentName: 'Leg Press',
        totalCount: 3,
        occupiedCount: 2,
        updatedAt: now,
        isEstimated: true,
      ),
      LiveEquipmentUsage(
        equipmentId: 'equipment_004',
        equipmentName: 'Squat Rack',
        totalCount: 4,
        occupiedCount: 2,
        updatedAt: now,
        isEstimated: true,
      ),
      LiveEquipmentUsage(
        equipmentId: 'equipment_005',
        equipmentName: 'Koşu Bandı',
        totalCount: 8,
        occupiedCount: 2,
        updatedAt: now,
        isEstimated: true,
      ),
    ];

    equipment.sort((a, b) => b.occupancyRatio.compareTo(a.occupancyRatio));

    return equipment;
  }

  String? getLiveUsageSuggestion(String? gymId) {
    if (gymId != demoGymId) return null;

    return 'Bench Press istasyonları şu anda yoğun. '
        'Koşu bantlarında daha fazla boş kapasite '
        'bulunuyor.';
  }

  // 4. Akıllı gelişim analizi

  SmartProgressAnalysis? getSmartProgressAnalysis(String? memberId) {
    if (memberId != demoMemberId) return null;

    final DateTime now = DateTime.now();

    return SmartProgressAnalysis(
      id: 'analysis_001',
      title: _strings.smartProgressAnalysis,
      metricName: 'Bench Press tahmini 1RM',
      metricUnit: 'kg',
      changePercentage: 12.5,
      generatedAt: now,
      progressPoints: [
        ProgressDataPoint(
          date: now.subtract(const Duration(days: 21)),
          value: 80,
        ),
        ProgressDataPoint(
          date: now.subtract(const Duration(days: 14)),
          value: 82.5,
        ),
        ProgressDataPoint(
          date: now.subtract(const Duration(days: 7)),
          value: 85,
        ),
        ProgressDataPoint(date: now, value: 90),
      ],
      insights: [
        ProgressInsight(
          title: _strings.positiveProgress,
          description:
              'Son dört haftada Bench Press '
              'tahmini maksimum ağırlığın %12,5 arttı.',
          type: ProgressInsightType.positive,
        ),
        ProgressInsight(
          title: _strings.progressWarning,
          description:
              'Sırt antrenman hacmin geçen '
              'haftaya göre %15 azaldı.',
          type: ProgressInsightType.warning,
        ),
      ],
    );
  }

  // 5. Salon koşulları

  GymConditions? getGymConditions(String? gymId) {
    if (gymId != demoGymId) return null;

    final DateTime now = DateTime.now();

    return GymConditions(
      gymId: demoGymId,
      temperature: 23,
      humidity: 45,
      airQuality: GymAirQuality.good,
      co2Ppm: 650,
      isVentilationActive: true,
      lastCleaningAt: now.subtract(const Duration(minutes: 25)),
      updatedAt: now,
    );
  }

  // 6. Salonunu iyileştir

  List<GymFeedback> getGymFeedbacks({
    required String? gymId,
    required String? memberId,
  }) {
    if (gymId != demoGymId || memberId != demoMemberId) {
      return [];
    }

    final DateTime now = DateTime.now();

    final List<GymFeedback> feedbackEntries = [
      GymFeedback(
        id: 'feedback_001',
        gymId: demoGymId,
        memberId: demoMemberId,
        equipmentId: 'equipment_003',
        title: 'Leg Press arızası',
        description:
            'Leg Press makinesinin ağırlık ayarlama '
            'mekanizmasında sorun bulunuyor.',
        category: GymFeedbackCategory.brokenEquipment,
        status: GymFeedbackStatus.resolved,
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(hours: 3)),
        managementResponse: 'Teknik ekip tarafından onarım tamamlandı.',
      ),
      GymFeedback(
        id: 'feedback_002',
        gymId: demoGymId,
        memberId: demoMemberId,
        title: 'Havalandırma önerisi',
        description:
            'Akşam saatlerinde serbest ağırlık '
            'bölümünün havalandırılması artırılabilir.',
        category: GymFeedbackCategory.ventilation,
        status: GymFeedbackStatus.inReview,
        createdAt: now.subtract(const Duration(days: 3)),
        managementResponse:
            'Talebiniz salon yönetimi tarafından '
            'değerlendirilmektedir.',
      ),
      GymFeedback(
        id: 'feedback_003',
        gymId: demoGymId,
        memberId: demoMemberId,
        title: 'Yeni dambıl talebi',
        description:
            '30 kg ve üzeri dambıl sayısının '
            'artırılmasını öneriyorum.',
        category: GymFeedbackCategory.equipmentRequest,
        status: GymFeedbackStatus.pending,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
    ];

    feedbackEntries.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return feedbackEntries;
  }
}

class HomeGymDemoData {
  HomeGymDemoData(this.gymId);

  final String? gymId;
  final HomeMockData _mockData = const HomeMockData();

  late final occupancy = _mockData.getGymOccupancy(gymId);
  late final forecasts = _mockData.getOccupancyForecasts(gymId);
  late final exercises = _mockData.getLiveExerciseUsage(gymId);
  late final equipment = _mockData.getLiveEquipmentUsage(gymId);
  late final suggestion = _mockData.getLiveUsageSuggestion(gymId);
  late final conditions = _mockData.getGymConditions(gymId);
}

class HomeMemberDemoData {
  HomeMemberDemoData(this.memberId);

  final String? memberId;
  final HomeMockData _mockData = const HomeMockData();

  late final analysis = _mockData.getSmartProgressAnalysis(memberId);
}
