import '../../coach/main/model/coach_navigation_tab.dart';
import 'coach_assistant_context.dart';
import 'coach_assistant_response.dart';

enum RecommendationCategory {
  performance, attendance, plateau, trainingLoad, fault, risk, maintenance,
  maintenanceCost, occupancy, capacity, missingData,
}

enum ReviewPriority {
  urgentTechnical, high, medium, followUp, information, insufficientData,
}

enum EvidenceKind { observed, forecast, missing }

enum BriefingSource { athletes, machines, capacity, programEquipment }

typedef ReviewTarget = ({
  CoachNavigationTab tab,
  String? memberId,
  String? machineId,
});

typedef RecommendationEvidence = ({
  BriefingSource source,
  DateTime analyzedAt,
  AssistantCoverage coverage,
  AssistantText detail,
});

final class CoachRecommendation {
  CoachRecommendation({
    required this.scope,
    required this.id,
    required this.category,
    required this.kind,
    required this.priority,
    required this.reason,
    required this.analyzedAt,
    required ReviewTarget target,
    required Iterable<RecommendationEvidence> evidence,
  }) : _target = target, _evidence = List.unmodifiable(evidence);

  final CoachAssistantScope scope;
  final String id;
  final RecommendationCategory category;
  final EvidenceKind kind;
  final ReviewPriority priority;
  final String reason;
  final DateTime analyzedAt;
  final ReviewTarget _target;
  final List<RecommendationEvidence> _evidence;

  bool get isDemo => scope.isDemo;
  ReviewTarget get target {
    scope.check();
    return _target;
  }

  List<RecommendationEvidence> get evidence {
    scope.check();
    return _evidence;
  }

  AssistantCoverage get coverage {
    final values = evidence.map((e) => e.coverage);
    if (values.every((v) => v == AssistantCoverage.sufficient)) {
      return AssistantCoverage.sufficient;
    }
    return values.toSet().length == 1 ? values.first : AssistantCoverage.partial;
  }

  AssistantText _text(String field) => AssistantText('coach.review.$reason.$field', {
    if (target.memberId case final id?) 'memberId': id,
    if (target.machineId case final id?) 'machineId': id,
    'kind': kind.name,
    'priority': priority.name,
  });

  AssistantText get title => _text('title');
  AssistantText get description => _text('description');
  AssistantText get priorityReason => _text('priorityReason');
  AssistantText get suggestedReview => _text('review');
}
