import 'athlete_plateau_analysis.dart';

enum ForecastHorizon {
  week(7),
  fortnight(14),
  month(30),
  twoMonths(60),
  quarter(90);

  const ForecastHorizon(this.days);
  final int days;
}

enum ForecastLevel { insufficient, limited, sufficient }

enum ForecastLimit {
  tooFewSessions,
  sparseDates,
  shortHistory,
  staleHistory,
  unsupportedHorizon,
  invalidNumbers,
  unknownAdherence,
  changedWorkload,
  plateau,
  uncalibratedRange,
  extrapolation,
}

enum ForecastAssumption { unchangedRoutine, dampedTrend, flatPlateau }

enum ForecastMethod { weightedDateRegression }

final class ForecastPolicy {
  ForecastPolicy({
    this.minSessions = 6,
    this.minDays = 21,
    this.maxDays = 90,
    this.maxIdleDays = 21,
    this.decayDays = 30,
    this.maxChangeFraction = 0.20,
    this.responseDays = 14,
    this.minWindows = 4,
    this.minValidation = 3,
    this.validationLimit = 20,
    this.forecastDaysPerInterval = 7,
    this.bandFloorFraction = 0.05,
    this.baselineDays = 28,
    this.minimumBaselineDays = 7,
    this.minimumBaselineSessions = 2,
  }) {
    if (minSessions < 6 ||
        minDays < 1 ||
        maxDays < 1 ||
        maxDays > 3650 ||
        maxIdleDays < 0 ||
        decayDays < 1 ||
        forecastDaysPerInterval < 1 ||
        !(bandFloorFraction > 0 && bandFloorFraction < 1) ||
        minimumBaselineDays < 1 ||
        baselineDays < minimumBaselineDays ||
        minimumBaselineSessions < 2 ||
        !(maxChangeFraction > 0 && maxChangeFraction < 1) ||
        responseDays < 2 ||
        minWindows < 3 ||
        minValidation < 2 ||
        validationLimit < minValidation) {
      throw ArgumentError('Invalid forecast policy');
    }
  }
  final int minSessions,
      minDays,
      maxDays,
      maxIdleDays,
      decayDays,
      responseDays,
      minWindows,
      minValidation,
      validationLimit;
  final int forecastDaysPerInterval,
      baselineDays,
      minimumBaselineDays,
      minimumBaselineSessions;
  final double maxChangeFraction, bandFloorFraction;
}

typedef ForecastInput = ({
  AthletePlateauAnalysis history,
  DateTime reference,
  Duration horizon,
  double? adherencePercent,
  ForecastPolicy policy,
});

typedef StrengthProjection = ({
  double expectedKg,
  double lowerKg,
  double upperKg,
  double changeKg,
  double changePercent,
  double residualKg,
  double dailySlopeKg,
  double longSlopeKg,
  double recentSlopeKg,
  double weeklyFrequency,
});

final class AthleteStrengthForecast {
  AthleteStrengthForecast({
    required this.input,
    required this.projection,
    required this.level,
    required this.method,
    required this.version,
    required Set<ForecastLimit> limits,
    required Set<ForecastAssumption> assumptions,
  }) : limits = Set.unmodifiable(limits),
       assumptions = Set.unmodifiable(assumptions);
  final ForecastInput input;
  final StrengthProjection? projection;
  final ForecastLevel level;
  final ForecastMethod method;
  final String version;
  final Set<ForecastLimit> limits;
  final Set<ForecastAssumption> assumptions;
  String get exerciseId => input.history.exerciseId;
  int get sessionCount => input.history.sessionCount;
  double? get currentStrengthKg => input.history.currentStrengthKg;
  DateTime get start => input.reference.toUtc();
  DateTime get target => start.add(input.horizon);
}

typedef ForecastTrial = ({
  DateTime cutoff,
  DateTime target,
  double lastValueKg,
  double expectedKg,
  double observedKg,
});

final class ForecastValidation {
  ForecastValidation(
    List<ForecastTrial> trials,
    this.maeKg,
    this.mape, {
    this.lastValueMaeKg,
    this.lastValueMape,
  }) : trials = List.unmodifiable(trials);
  final List<ForecastTrial> trials;
  final double? maeKg, mape;
  final double? lastValueMaeKg, lastValueMape;
  bool get sufficient => maeKg != null;
}
