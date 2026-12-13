import 'package:flutter/material.dart';
import 'package:gymtactx/features/athlete_intelligence/controller/athlete_controller.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_muscle_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_plateau_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/widget/athlete_chart.dart';
import 'package:gymtactx/features/athlete_intelligence/widget/athlete_widgets.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';

class AthleteStrengthAnalysisPage extends StatefulWidget {
  const AthleteStrengthAnalysisPage(
    this.controller, {
    this.exerciseId,
    this.days = 0,
    super.key,
  });
  final AthleteController controller;
  final String? exerciseId;
  final int days;
  @override
  State<AthleteStrengthAnalysisPage> createState() => _StrengthState();
}

class _StrengthState extends State<AthleteStrengthAnalysisPage> {
  late final selection = ValueNotifier((
    widget.exerciseId ?? widget.controller.firstId,
    widget.days,
  ));
  @override
  void dispose() {
    selection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnalysisScreen(
      c,
      labels.aiStrength,
      (context, r) => [
        ValueListenableBuilder(
          valueListenable: selection,
          builder: (context, pick, _) {
            final (id, days) = pick;
            final s = c.strength(id, days);
            final points = c.chart(id, days);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                exercisePicker(c, id, (v) => selection.value = (v, days)),
                periods(days, (v) => selection.value = (id, v)),
                AnalysisBlock(labels.aiEstimated, [
                  AthleteChart(points),
                  if (s.hasData) ...[
                    stat(labels.aiInitial, kg(s.initialStrengthKg)),
                    stat(labels.aiCurrent, kg(s.currentStrengthKg)),
                    stat(labels.aiBest, kg(s.bestStrengthKg)),
                    stat(
                      labels.aiChange,
                      '${kg(s.changeKg)} · ${percent(s.changePercentage)}',
                    ),
                    stat(labels.aiWeeklyRate, kg(s.weeklyChangeKg)),
                    stat(labels.aiSessions, s.sessionCount),
                    stat(labels.aiTrend, labels.aiTrends[s.trend.index]),
                    if (s.sessionCount < 6) Text(labels.aiTrendMin),
                  ],
                ]),
              ],
            );
          },
        ),
      ],
    );
  }
}

class AthleteMuscleAnalysisPage extends StatefulWidget {
  const AthleteMuscleAnalysisPage(this.controller, {super.key});
  final AthleteController controller;
  @override
  State<AthleteMuscleAnalysisPage> createState() => _MuscleState();
}

class _MuscleState extends State<AthleteMuscleAnalysisPage> {
  final filter = ValueNotifier(30);
  @override
  void dispose() {
    filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnalysisScreen(
      c,
      labels.aiMuscles,
      (context, r) => [
        ValueListenableBuilder(
          valueListenable: filter,
          builder: (context, days, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              periods(days, (v) => filter.value = v),
              pending(c.muscles(days), c.refresh, (detail) {
                final data = detail.summary;
                return AnalysisBlock(labels.aiDistribution, [
                  if (data.total.current.sets == 0) Text(labels.aiNoSets),
                  for (final entry in data.groups.entries)
                    if (entry.value.current.sets > 0)
                      ExpansionTile(
                        key: ValueKey((entry.key, days)),
                        tilePadding: EdgeInsets.zero,
                        title: stat(
                          entry.key.title,
                          percent(entry.value.current.setSharePercent),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: AnalysisBar(
                            entry.value.current.setSharePercent,
                          ),
                        ),
                        children: [
                          ...details(entry.value),
                          for (final e in detail.exercises.keys)
                            if (e.muscleGroup == entry.key)
                              ListTile(
                                title: Text(e.name),
                                subtitle: Text(
                                  '${labels.setsLabel(detail.exercises[e]!.sets)} · ${detail.exercises[e]!.repetitions} ${labels.aiReps} · ${kg(detail.exercises[e]!.volumeKg)}',
                                ),
                                trailing: c.exercises.containsKey(e.id)
                                    ? const Icon(Icons.chevron_right)
                                    : null,
                                onTap: !c.exercises.containsKey(e.id)
                                    ? null
                                    : () => openPage(
                                        context,
                                        AthleteStrengthAnalysisPage(
                                          c,
                                          exerciseId: e.id,
                                          days: days,
                                        ),
                                      ),
                              ),
                        ],
                      ),
                  if (data.unassigned.current.sets > 0)
                    stat(labels.aiUnknown, data.unassigned.current.sets),
                  if (data.untrained.isNotEmpty)
                    Text(
                      '${labels.aiUntrained} · ${data.untrained.map((g) => g.title).join(', ')}',
                    ),
                ]);
              }),
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> details(MuscleComparison v) => [
    stat(labels.aiSets, v.current.sets),
    stat(labels.aiReps, v.current.repetitions),
    stat(labels.aiVolume, kg(v.current.volumeKg)),
    stat(labels.aiSessions, v.current.sessionCount),
    stat(labels.aiLast, date(v.current.lastWorkedAt)),
    if (v.previous != null) ...[
      const Divider(),
      stat(labels.aiPrevious, kg(v.previous!.volumeKg)),
      stat(
        labels.aiChange,
        '${kg(v.volumeKg?.delta)} · ${percent(v.volumeKg?.percent)}',
      ),
      stat(labels.aiSets, percent(v.sets?.percent)),
      stat(labels.aiReps, percent(v.repetitions?.percent)),
      stat(labels.aiSessions, percent(v.frequency?.percent)),
    ],
  ];
}

class AthletePlateauAnalysisPage extends StatelessWidget {
  const AthletePlateauAnalysisPage(this.controller, {super.key});
  final AthleteController controller;
  @override
  Widget build(BuildContext context) => AnalysisScreen(
    controller,
    labels.aiPlateau,
    (context, r) => [
      Text(labels.aiNotCause),
      if (r.plateaus.byExercise.isEmpty) Text(labels.aiFew),
      for (final status in PlateauStatus.values)
        if (r.plateaus.withStatus(status).isNotEmpty)
          AnalysisBlock(labels.aiStatuses[status.index], [
            for (final result in r.plateaus.withStatus(status))
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  controller.exercises[result.exerciseId]?.name ??
                      result.exerciseId,
                ),
                subtitle: Text(percent(result.changePercent)),
                children: [
                  if (status == PlateauStatus.insufficientData)
                    Text(labels.aiPlateauMin),
                  stat(labels.aiLastGain, date(result.lastMeaningfulGain)),
                  stat(
                    labels.aiEvaluated,
                    result.start == null
                        ? null
                        : labels.aiDuration(
                            result.end!.difference(result.start!),
                          ),
                  ),
                  stat(labels.aiSessions, result.sessionCount),
                  stat(labels.aiChange, kg(result.changeKg)),
                  AthleteChart(result.observations),
                  const Divider(),
                  Text(labels.aiFactors),
                  for (final reason in result.reasons)
                    ListTile(
                      dense: true,
                      title: Text(labels.aiReasons[reason.index]),
                    ),
                  if (result.workload?.previous != null) ...[
                    stat(
                      labels.aiVolume,
                      percent(result.workload?.volumeKg?.percent),
                    ),
                    stat(
                      labels.aiSessions,
                      percent(result.workload?.frequency?.percent),
                    ),
                  ],
                ],
              ),
          ]),
    ],
  );
}
