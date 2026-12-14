import 'coach_assistant_context.dart';
import 'coach_assistant_response.dart';

enum AthleteWindow {
  week(7),
  month(30),
  quarter(90);

  const AthleteWindow(this.days);
  final int days;
}

enum AthleteGroup {
  progressing,
  possiblePlateau,
  attendanceDown,
  elevatedLoad,
  movingAwayFromGoal,
  coachReview,
  insufficientData,
}

enum AthleteReview {
  progress, exercise, distribution, schedule, load, fatigue, recovery, goal, data,
}

enum AthleteSignal {
  strength, plateau, muscleDistribution, untrained, leastTrained,
  attendance, trainingLoad, fatigue, recovery, projection, goal, history,
}

/// Null days denotes the recorded history. Forecast days are forward-looking.
final class AthleteFinding {
  AthleteFinding({
    required this.memberId,
    required this.signal,
    required this.days,
    required this.coverage,
    required this.review,
    required Map<String, Object> metrics,
    this.group,
    this.needsReview = false,
  }) : metrics = Map.unmodifiable(metrics);

  final String memberId;
  final AthleteSignal signal;
  final int? days;
  final AssistantCoverage coverage;
  final AthleteReview review;
  final Map<String, Object> metrics;
  final AthleteGroup? group;
  final bool needsReview;

  AssistantText _text(String key) => AssistantText('coach.athlete.$key', {
    ...metrics,
    'memberId': memberId,
    'coverage': coverage.name,
    if (days != null) 'days': days!,
  });

  AssistantText get finding => _text('finding.${signal.name}');
  AssistantText get recommendation => _text('review.${review.name}');
}

final class CoachAthleteEvaluation {
  CoachAthleteEvaluation(this.scope, this.memberId, this.window, this.analyzedAt,
      Iterable<AthleteFinding> evidence)
      : _findings = List.unmodifiable(evidence);

  final CoachAssistantScope scope;
  final String memberId;
  final AthleteWindow window;
  final DateTime analyzedAt;
  final List<AthleteFinding> _findings;
  List<AthleteFinding> get findings {
    scope.check();
    return _findings;
  }

  Set<AthleteGroup> get groups => {
    for (final f in findings) ...[
      if (f.group != null) f.group!,
      if (f.needsReview) AthleteGroup.coachReview,
    ],
    if (!findings.any((f) => f.signal == AthleteSignal.strength &&
        f.coverage == AssistantCoverage.sufficient))
      AthleteGroup.insufficientData,
  };

  AssistantCoverage get coverage {
    if (findings.every((f) => f.coverage == AssistantCoverage.missing)) {
      return AssistantCoverage.missing;
    }
    return findings.every((f) => f.coverage == AssistantCoverage.sufficient)
        ? AssistantCoverage.sufficient
        : AssistantCoverage.partial;
  }

  CoachAssistantResponse response() {
    scope.check();
    return CoachAssistantResponse(
      id: 'athlete-${scope.generation}-$memberId-${window.days}-'
          '${analyzedAt.microsecondsSinceEpoch}',
      type: AssistantResponseType.findings,
      category: AssistantCategory.athlete,
      summary: AssistantText('coach.athlete.summary', {
        'memberId': memberId,
        'days': window.days,
        'groups': List.unmodifiable(groups.map((g) => g.name)),
      }),
      coverage: coverage,
      analyzedAt: analyzedAt,
      scope: scope,
      issue: coverage == AssistantCoverage.sufficient
          ? null
          : coverage == AssistantCoverage.missing
              ? AssistantIssue.missing
              : AssistantIssue.incomplete,
      findings: findings.map((f) => f.finding),
      recommendations: findings.map((f) => f.recommendation),
      sources: [(source: AssistantCategory.athlete, recordId: memberId)],
    );
  }
}

final class CoachAthleteRoster {
  CoachAthleteRoster(this.window, Map<AthleteGroup, Set<String>> members,
      Iterable<String> failed)
      : groups = Map.unmodifiable({
          for (final group in AthleteGroup.values)
            group: Set<String>.unmodifiable(members[group] ?? const <String>{}),
        }),
        unavailableIds = Set.unmodifiable(failed);

  final AthleteWindow window;
  final Map<AthleteGroup, Set<String>> groups;
  final Set<String> unavailableIds;
}
