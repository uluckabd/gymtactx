enum ProgressInsightType { positive, warning, neutral }

class SmartProgressAnalysis {
  const SmartProgressAnalysis({
    required this.id,
    required this.title,
    required this.metricName,
    required this.metricUnit,
    required this.changePercentage,
    required this.progressPoints,
    required this.insights,
    required this.generatedAt,
    this.hasEnoughData = true,
  });

  final String id;
  final String title;

  final String metricName;
  final String metricUnit;

  final double changePercentage;

  final List<ProgressDataPoint> progressPoints;

  final List<ProgressInsight> insights;

  final DateTime generatedAt;

  final bool hasEnoughData;

  bool get isPositive => changePercentage > 0;

  bool get isNegative => changePercentage < 0;
}

class ProgressDataPoint {
  const ProgressDataPoint({required this.date, required this.value});

  final DateTime date;
  final double value;
}

class ProgressInsight {
  const ProgressInsight({
    required this.title,
    required this.description,
    required this.type,
  });

  final String title;
  final String description;

  final ProgressInsightType type;
}
