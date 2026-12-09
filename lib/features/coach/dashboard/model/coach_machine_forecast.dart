class CoachMachineForecast {
  CoachMachineForecast({
    required this.machineId,
    required this.machineName,
    required Map<int, Map<String, double>> weeklyForecasts,
  }) : weeklyForecasts = Map.unmodifiable(
         weeklyForecasts.map(
           (day, hours) =>
               MapEntry(day, Map<String, double>.unmodifiable(hours)),
         ),
       );

  final String machineId;
  final String machineName;

  final Map<int, Map<String, double>> weeklyForecasts;

  Map<String, double> getForecastsForDay(int weekday) {
    return weeklyForecasts[weekday] ?? const {};
  }

  double? getPercentage({required int weekday, required String hour}) {
    return weeklyForecasts[weekday]?[hour];
  }
}
