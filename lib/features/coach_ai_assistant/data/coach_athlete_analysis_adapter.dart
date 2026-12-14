import '../../athlete_intelligence/controller/athlete_controller.dart';
import '../../athlete_intelligence/model/athlete_plateau_analysis.dart';
import '../../athlete_intelligence/model/athlete_strength_forecast.dart';
import '../../athlete_intelligence/model/athlete_strength_progress.dart';
import '../../athlete_intelligence/model/athlete_wellness.dart';
import '../../athlete_intelligence/service/athlete_goal_analyzer.dart';
import '../model/coach_assistant_context.dart';
import '../model/coach_athlete_evaluation.dart';
import 'coach_assistant_adapters.dart';

final class CoachAthleteAnalysisAdapter {
  CoachAthleteAnalysisAdapter(this.source, this.scope);

  final DemoAssistantAthletes source;
  final CoachAssistantScope scope;

  Set<String> get assignedIds => source.assignedIds(scope);

  Future<CoachAthleteEvaluation> evaluate(String id, AthleteWindow window) =>
      source.readMember(scope, id, (c) => _collect(c, window));

  Future<CoachAthleteEvaluation> _collect(
    AthleteController c,
    AthleteWindow window,
  ) async {
    final report = c.report!;
    final days = window.days;
    final evidence = <AthleteFinding>[];
    void add(
      AthleteSignal signal,
      int? period,
      AthleteReview review,
      Map<String, Object> metrics, {
      AssistantCoverage coverage = AssistantCoverage.sufficient,
      AthleteGroup? group,
      bool inspect = false,
    }) {
      evidence.add(AthleteFinding(
        memberId: report.memberId,
        signal: signal,
        days: period,
        coverage: coverage,
        review: review,
        metrics: metrics,
        group: group,
        needsReview: inspect,
      ));
    }

    final attendance = days == 7 ? report.adherence.weekly : report.adherence.monthly;
    final change = attendance.attendanceChangePoints;
    final dropping = change != null && change < 0;
    add(AthleteSignal.attendance, days == 7 ? 7 : 30, AthleteReview.schedule, {
      'planned': attendance.current.planned,
      'completed': attendance.current.completed,
      'missed': attendance.current.missed,
      'unresolved': attendance.current.unresolved,
      if (attendance.current.attendancePercent case final percent?)
        'attendancePercent': percent,
      if (change != null) 'changePoints': change,
    }, coverage: attendance.current.attendancePercent == null
        ? AssistantCoverage.missing
        : change == null ? AssistantCoverage.partial : AssistantCoverage.sufficient,
       group: dropping ? AthleteGroup.attendanceDown : null,
       inspect: dropping);

    final load = days == 7 ? report.training.last7 : report.training.last28;
    // Relative change only. The upstream report has no absolute high-load band.
    final elevated = load.previous.volumeKg > 0 &&
        (load.volumeDeltaKg ?? 0) > 0 && (load.frequencyDelta ?? 0) > 0;
    add(AthleteSignal.trainingLoad, days == 7 ? 7 : 28, AthleteReview.load, {
      'sessions': load.current.sessions,
      'sets': load.current.sets,
      'volumeKg': load.current.volumeKg,
      if (load.volumeDeltaKg case final delta?) 'volumeDeltaKg': delta,
      if (load.frequencyDelta case final delta?) 'frequencyDelta': delta,
      if (load.rpeDelta case final delta?) 'rpeDelta': delta,
    }, coverage: load.current.sessions == 0 ? AssistantCoverage.missing
        : load.previous.sessions == 0 ? AssistantCoverage.partial
        : AssistantCoverage.sufficient,
       group: elevated ? AthleteGroup.elevatedLoad : null,
       inspect: elevated);

    final fatigue = report.fatigue;
    add(AthleteSignal.fatigue, report.policy.lookback.inDays, AthleteReview.fatigue, {
      'level': fatigue.level.name,
      'trend': fatigue.trend.name,
      'reports': fatigue.trendEvidence.length,
    }, coverage: fatigue.level == FatigueLevel.insufficient
        ? AssistantCoverage.missing
        : fatigue.trend == FatigueTrend.insufficient
            ? AssistantCoverage.partial : AssistantCoverage.sufficient,
       inspect: fatigue.level == FatigueLevel.high ||
           fatigue.trend == FatigueTrend.increasing);

    final rest = report.recovery.overall;
    add(AthleteSignal.recovery, null, AthleteReview.recovery, {
      if (rest.sinceLast case final gap?) 'sinceLastHours': gap.inHours,
      if (rest.averageGap case final gap?) 'averageGapHours': gap.inHours,
    }, coverage: rest.last == null ? AssistantCoverage.missing
        : rest.averageGap == null ? AssistantCoverage.partial
        : AssistantCoverage.sufficient);

    final muscles = (await c.muscles(days)).summary;
    scope.check();
    final known = muscles.groups.values.any((m) => m.current.sets > 0);
    final complete = muscles.unassigned.current.sets == 0;
    final least = muscles.leastTrained;
    final most = muscles.mostTrained;
    if (!known) {
      add(AthleteSignal.muscleDistribution, days, AthleteReview.data, {
        'unassignedSets': muscles.unassigned.current.sets,
      }, coverage: AssistantCoverage.missing);
    } else {
      for (final entry in muscles.groups.entries) {
        final m = entry.value;
        final low = least.contains(entry.key) && !most.contains(entry.key);
        final absent = muscles.untrained.contains(entry.key);
        add(absent ? AthleteSignal.untrained :
            low ? AthleteSignal.leastTrained : AthleteSignal.muscleDistribution,
            days, AthleteReview.distribution, {
          'muscle': entry.key.name,
          'sets': m.current.sets,
          'volumeKg': m.current.volumeKg,
          if (m.current.setSharePercent case final share?) 'setSharePercent': share,
          if (m.sets case final sets?) 'setsDelta': sets.delta,
          if (m.volumeKg case final volume?) 'volumeDeltaKg': volume.delta,
        }, coverage: complete ? AssistantCoverage.sufficient : AssistantCoverage.partial,
           inspect: complete && (absent || low));
      }
    }

    if (report.strength.isEmpty) {
      add(AthleteSignal.history, days, AthleteReview.data, {
        'exercises': 0,
      }, coverage: AssistantCoverage.missing);
    }
    for (final id in report.strength.keys) {
      scope.check();
      final strength = c.strength(id, days);
      final trend = strength.trend;
      final plateau = report.plateaus.byExercise[id]!;
      final recent = plateau.end != null &&
          report.reference.difference(plateau.end!) < Duration(days: days);
      final progressing = trend == AthletePerformanceTrend.rising &&
          plateau.status == PlateauStatus.improving;
      add(AthleteSignal.strength, days, AthleteReview.progress, {
        'exerciseId': id,
        'sessions': strength.sessionCount,
        'strengthSamples': List<({DateTime date, double? value})>.unmodifiable(
          strength.points.reversed.take(12).toList().reversed.map((point) =>
              (date: point.recordedAt, value: point.estimatedOneRepMaxKg)),
        ),
        'trend': trend.name,
        if (strength.changeKg case final kg?) 'changeKg': kg,
        if (strength.changePercentage case final percent?) 'changePercent': percent,
        if (strength.recentChangePercentage case final percent?)
          'recentChangePercent': percent,
      }, coverage: !strength.hasComparison ? AssistantCoverage.missing
          : trend == AthletePerformanceTrend.insufficientData
              ? AssistantCoverage.partial : AssistantCoverage.sufficient,
         group: progressing ? AthleteGroup.progressing : null,
         inspect: trend == AthletePerformanceTrend.falling);

      final stalled = recent && plateau.status == PlateauStatus.possiblePlateau;
      add(AthleteSignal.plateau, null, AthleteReview.exercise, {
        'exerciseId': id,
        'status': plateau.status.name,
        'sessions': plateau.sessionCount,
        'sessionsWithoutGain': plateau.sessionsWithoutGain,
        if (plateau.start case final start?) 'start': start,
        if (plateau.end case final end?) 'end': end,
        if (plateau.changePercent case final delta?) 'changePercent': delta,
      }, coverage: switch (plateau.level) {
        PlateauDataLevel.insufficient => AssistantCoverage.missing,
        PlateauDataLevel.limited => AssistantCoverage.partial,
        PlateauDataLevel.sufficient => AssistantCoverage.sufficient,
      }, group: stalled ? AthleteGroup.possiblePlateau : null,
         inspect: stalled || (recent && plateau.status == PlateauStatus.declining));

      if (!c.exercises.containsKey(id) || !recent) continue;
      final result = await c.forecast(id, days);
      scope.check();
      final forecast = result.forecast;
      final projection = forecast.projection;
      add(AthleteSignal.projection, days, AthleteReview.progress, {
        'exerciseId': id,
        'targetDate': forecast.target,
        'level': forecast.level.name,
        if (projection != null) ...{
          'expectedKg': projection.expectedKg,
          'lowerKg': projection.lowerKg,
          'upperKg': projection.upperKg,
        },
      }, coverage: projection == null ? AssistantCoverage.missing
          : forecast.level == ForecastLevel.limited
              ? AssistantCoverage.partial : AssistantCoverage.sufficient);

      final goal = result.goal;
      if (goal == null) continue;
      final away = goal.trend == AthletePerformanceTrend.falling &&
          (goal.remainingKg ?? 0) > 0;
      add(AthleteSignal.goal, days, AthleteReview.goal, {
        'exerciseId': id,
        'status': goal.status.name,
        'trend': goal.trend.name,
        if (goal.goalKg case final kg?) 'goalKg': kg,
        if (goal.remainingKg case final kg?) 'remainingKg': kg,
        if (goal.projectedDate case final date?) 'projectedDate': date,
      }, coverage: goal.remainingKg == null ? AssistantCoverage.missing
          : goal.status == GoalStatus.unsupported ? AssistantCoverage.partial
          : AssistantCoverage.sufficient,
         group: away ? AthleteGroup.movingAwayFromGoal : null,
         inspect: away);
    }
    if (!identical(report, c.report)) throw StateError('Expired assessment');
    return CoachAthleteEvaluation(scope, report.memberId, window, report.reference, evidence);
  }
}
