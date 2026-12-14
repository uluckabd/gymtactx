import 'coach_assistant_context.dart';
import 'coach_capacity_analysis.dart';
import 'coach_recommendation.dart';

final class CoachDailyBriefing {
  CoachDailyBriefing({
    required this.scope,
    required this.reference,
    required Iterable<CoachRecommendation> recommendations,
    required Map<BriefingSource, AssistantCoverage> sources,
    required CoachCapacityAnalysis? capacity,
  }) : _items = List.unmodifiable(recommendations),
       sources = Map.unmodifiable(sources),
       _capacity = capacity {
    scope.check();
    if (_items.any((r) => !identical(r.scope, scope)) ||
        (capacity != null && !identical(capacity.scope, scope))) {
      throw StateError('Mixed briefing scopes');
    }
  }

  final CoachAssistantScope scope;
  final DateTime reference;
  final Map<BriefingSource, AssistantCoverage> sources;
  final List<CoachRecommendation> _items;
  final CoachCapacityAnalysis? _capacity;

  List<CoachRecommendation> get recommendations {
    scope.check();
    return _items;
  }

  CoachCapacityAnalysis? get capacity {
    scope.check();
    return _capacity;
  }

  Iterable<CoachRecommendation> category(RecommendationCategory value) =>
      recommendations.where((r) => r.category == value);

  Iterable<CoachRecommendation> get important => recommendations.where((r) =>
      r.priority == ReviewPriority.urgentTechnical || r.priority == ReviewPriority.high);

  Set<String> get membersToReview => {
    for (final r in recommendations)
      if (r.kind == EvidenceKind.observed && r.priority != ReviewPriority.information &&
          r.target.memberId != null) r.target.memberId!,
  };

  Iterable<CoachRecommendation> get technicalReviews =>
      important.where((r) => r.target.machineId != null);
  Iterable<CoachRecommendation> get openFaults => category(RecommendationCategory.fault);
  Iterable<CoachRecommendation> get maintenance => category(RecommendationCategory.maintenance);
  Iterable<CoachRecommendation> get gaps => category(RecommendationCategory.missingData);
}
