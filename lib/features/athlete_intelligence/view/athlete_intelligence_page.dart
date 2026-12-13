import 'package:flutter/material.dart';
import '../../auth/session/app_session.dart';
import '../controller/athlete_controller.dart';
import '../widget/athlete_widgets.dart';
import 'athlete_performance_pages.dart';
import 'athlete_recovery_pages.dart';
import 'athlete_forecast_pages.dart';

class AthleteIntelligencePage extends StatefulWidget {
  const AthleteIntelligencePage({super.key, this.session});
  final AppSession? session;
  @override
  State<AthleteIntelligencePage> createState() =>
      _AthleteIntelligencePageState();
}

class _AthleteIntelligencePageState extends State<AthleteIntelligencePage> {
  late AthleteController controller = AthleteController.member(
    widget.session ?? AppSession.shared,
  );
  @override
  void didUpdateWidget(AthleteIntelligencePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.session != widget.session) {
      controller.dispose();
      controller = AthleteController.member(
        widget.session ?? AppSession.shared,
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AthleteOverview(controller, labels.aiTitle, key: ObjectKey(controller));
}

class AthleteOverview extends StatelessWidget {
  const AthleteOverview(this.controller, this.title, {super.key});
  final AthleteController controller;
  final String title;
  @override
  Widget build(BuildContext context) {
    final c = controller;
    return AnalysisScreen(c, title, (context, r) {
      final load = r.training.last28.current;
      final review = r.plateaus.reviewFirst;
      final theme = Theme.of(context);
      Widget link(String name, String sub, IconData icon, Widget page) =>
          AnalysisLink(name, sub, icon, () => openPage(context, page));
      return [
        AnalysisBlock(labels.aiOverview, [
          Text(labels.aiTodayData, style: theme.textTheme.labelMedium),
          Text(
            load.sessions == 0 ? labels.aiNoHistory : kg(load.volumeKg),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (r.training.total.sessions == 0)
            Text(labels.aiEmpty)
          else ...[
            stat(labels.aiSessions, load.sessions),
            stat(labels.aiSets, load.sets),
            stat(labels.aiWeekLoad, kg(r.training.last7.current.volumeKg)),
            for (final item in r.plateaus.byExercise.values.take(3))
              stat(
                c.exercises[item.exerciseId]?.name ?? item.exerciseId,
                labels.aiStatuses[item.status.index],
              ),
          ],
          for (final finding in r.findings)
            Text(
              '${c.exercises[finding.exerciseId]?.name ?? finding.exerciseId} · ${labels.aiPaired}',
            ),
        ]),
        link(
          labels.aiStrength,
          labels.aiTrend,
          Icons.show_chart,
          AthleteStrengthAnalysisPage(c),
        ),
        link(
          labels.aiMuscles,
          labels.aiDistribution,
          Icons.bar_chart,
          AthleteMuscleAnalysisPage(c),
        ),
        link(
          labels.aiPlateau,
          '${labels.aiReview} · ${review.length}',
          Icons.troubleshoot,
          AthletePlateauAnalysisPage(c),
        ),
        link(
          labels.aiRecovery,
          c.coach
              ? labels.aiPrivate
              : '${labels.aiRatings.first} · ${labels.aiFatigue[r.fatigue.level.index]}',
          Icons.bolt,
          AthleteRecoveryAnalysisPage(c),
        ),
        link(
          labels.aiAdherence,
          r.adherence.total.attendancePercent == null
              ? labels.aiPlanMissing
              : percent(r.adherence.total.attendancePercent),
          Icons.calendar_month,
          AthleteAdherencePage(c),
        ),
        Text(labels.aiForecastTitle, style: theme.textTheme.titleLarge),
        link(
          labels.aiForecast,
          labels.aiMethod,
          Icons.timeline,
          AthleteForecastPage(c),
        ),
        link(
          labels.aiGoals,
          labels.aiProgress,
          Icons.track_changes,
          AthleteGoalsPage(c),
        ),
        link(
          labels.aiScenario,
          labels.aiPlan,
          Icons.tune,
          AthleteScenarioPage(c),
        ),
      ];
    });
  }
}
