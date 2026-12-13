import 'package:flutter/material.dart';
import '../controller/athlete_controller.dart';
import '../model/athlete_strength_forecast.dart';
import '../service/athlete_forecast_analysis.dart';
import '../service/athlete_scenario_engine.dart';
import '../widget/athlete_chart.dart';
import '../widget/athlete_widgets.dart';

class AthleteForecastPage extends StatelessWidget {
  const AthleteForecastPage(this.controller, {super.key});
  final AthleteController controller;
  @override
  Widget build(BuildContext context) =>
      _ForecastShell(controller, labels.aiForecast, (r) {
        final f = r.forecast, p = f.projection;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnalysisBlock(labels.aiEstimated, [
              AthleteChart(f.input.history.observations, forecast: f),
              stat(labels.aiCurrent, kg(f.currentStrengthKg)),
              stat(labels.aiExpected, kg(p?.expectedKg)),
              stat(
                labels.aiChange,
                '${kg(p?.changeKg)} · ${percent(p?.changePercent)}',
              ),
              stat(labels.aiRange, '${kg(p?.lowerKg)} – ${kg(p?.upperKg)}'),
              stat(labels.aiForecastData, labels.aiLevels[f.level.index]),
              if (p == null) Text(labels.aiForecastMin),
            ]),
            const SizedBox(height: 12),
            AnalysisBlock('${labels.aiMethod} · ${f.version}', [
              Text(labels.aiAssume),
              for (final limit in f.limits)
                Text('• ${labels.aiLimits[limit.index]}'),
            ]),
          ],
        );
      });
}

class AthleteGoalsPage extends StatelessWidget {
  const AthleteGoalsPage(this.controller, {super.key});
  final AthleteController controller;
  @override
  Widget build(BuildContext context) => _ForecastShell(
    controller,
    labels.aiGoals,
    (r) => _GoalEditor(
      controller,
      r,
      key: ValueKey((r.forecast.exerciseId, r.goal?.goalKg)),
    ),
  );
}

class _GoalEditor extends StatefulWidget {
  const _GoalEditor(this.c, this.report, {super.key});
  final AthleteController c;
  final AthleteForecastReport report;
  @override
  State<_GoalEditor> createState() => _GoalEditorState();
}

class _GoalEditorState extends State<_GoalEditor> {
  final key = GlobalKey<FormState>();
  double? value;
  @override
  Widget build(BuildContext context) {
    final f = widget.report.forecast, g = widget.report.goal;
    final current = f.currentStrengthKg, target = g?.goalKg;
    final progress = current == null || target == null
        ? null
        : (current / target).clamp(0.0, 1.0);
    return AnalysisBlock(labels.aiGoals, [
      if (progress != null)
        Center(
          child: Semantics(
            label: labels.aiProgress,
            child: SizedBox.square(
              dimension: 108,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 8,
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.surfaceContainerHighest,
                    ),
                  ),
                  Text(percent(progress * 100)),
                ],
              ),
            ),
          ),
        ),
      stat(labels.aiCurrent, kg(current)),
      if (g == null)
        Text(labels.aiNoGoal)
      else ...[
        stat(labels.aiAim, kg(target)),
        stat(labels.aiRemaining, kg(g.remainingKg)),
        stat(labels.aiEta, labels.aiDuration(g.estimatedTime)),
        Text(labels.aiGoalStates[g.status.index]),
      ],
      if (!widget.c.coach) ...[
        Text(labels.aiTemporary),
        Form(
          key: key,
          child: TextFormField(
            key: const ValueKey('goalKg'),
            initialValue: target?.toString(),
            decoration: InputDecoration(labelText: labels.aiTarget),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (s) {
              value = double.tryParse((s ?? '').replaceAll(',', '.'));
              return value == null || !value!.isFinite || value! <= 0
                  ? labels.aiMinGoal
                  : null;
            },
          ),
        ),
        FilledButton(
          onPressed: () {
            if (key.currentState!.validate()) {
              widget.c.saveGoal(f.exerciseId, value);
            }
          },
          child: Text(target == null ? labels.aiAddGoal : labels.aiEditGoal),
        ),
        if (target != null)
          TextButton(
            onPressed: () => widget.c.saveGoal(f.exerciseId, null),
            child: Text(labels.aiDeleteGoal),
          ),
      ],
    ]);
  }
}

class AthleteScenarioPage extends StatelessWidget {
  const AthleteScenarioPage(this.controller, {super.key});
  final AthleteController controller;
  @override
  Widget build(BuildContext context) => _ForecastShell(
    controller,
    labels.aiScenario,
    (r) => _Simulation(controller, r, key: ValueKey(r.forecast.exerciseId)),
  );
}

class _ForecastShell extends StatefulWidget {
  const _ForecastShell(this.c, this.title, this.body);
  final AthleteController c;
  final String title;
  final Widget Function(AthleteForecastReport) body;
  @override
  State<_ForecastShell> createState() => _ForecastShellState();
}

class _ForecastShellState extends State<_ForecastShell> {
  late final filter = ValueNotifier((widget.c.firstId, 30));
  @override
  void dispose() {
    filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    return AnalysisScreen(
      c,
      widget.title,
      (context, _) => [
        ValueListenableBuilder(
          valueListenable: filter,
          builder: (context, state, _) {
            final (id, days) = state;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                exercisePicker(c, id, (v) => filter.value = (v, days)),
                const SizedBox(height: 12),
                Text(labels.aiHorizon),
                periods(
                  days,
                  (v) => filter.value = (id, v),
                  days: ForecastHorizon.values.map((v) => v.days).toList(),
                ),
                const SizedBox(height: 8),
                if (!c.exercises.containsKey(id))
                  Text(labels.aiFew)
                else
                  pending(c.forecast(id, days), c.refresh, widget.body),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _Simulation extends StatefulWidget {
  const _Simulation(this.c, this.report, {super.key});
  final AthleteController c;
  final AthleteForecastReport report;
  @override
  State<_Simulation> createState() => _SimulationState();
}

class _SimulationState extends State<_Simulation> {
  final active = ValueNotifier(0);
  late final scenarios = ValueNotifier(
    widget.c.scenariosFor(widget.report.forecast.exerciseId),
  );
  @override
  void dispose() {
    active.dispose();
    scenarios.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.report.comparison!.baseline.initial;
    final rate = base.weeklySessions;
    if (rate == null || rate <= 0) return Text(labels.aiSimMin);
    return ValueListenableBuilder(
      valueListenable: scenarios,
      builder: (context, items, _) {
        final comparison = widget.c.compare(widget.report, items);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AnalysisBlock(labels.aiScenario, [
              ValueListenableBuilder(
                valueListenable: active,
                builder: (context, index, _) {
                  final current = items[index];
                  void update({
                    double? frequency,
                    double? volume,
                    double? attendance,
                    int? pause,
                    bool reset = false,
                  }) {
                    scenarios.value = List.of(items)
                      ..[index] = AthleteScenario(
                        id: current.id,
                        frequencyFactor: frequency ?? current.frequencyFactor,
                        volumePerSessionFactor:
                            volume ?? current.volumePerSessionFactor,
                        adherencePercent: reset
                            ? null
                            : attendance ?? current.adherencePercent,
                        pause: Duration(days: pause ?? current.pause.inDays),
                      );
                    widget.c.keepScenarios(
                      widget.report.forecast.exerciseId,
                      scenarios.value,
                    );
                  }

                  return Column(
                    children: [
                      Wrap(
                        spacing: 10,
                        children: [
                          for (var i = 0; i < 2; i++)
                            ChoiceChip(
                              label: Text(
                                i == 0 ? labels.aiSimA : labels.aiSimB,
                              ),
                              selected: i == index,
                              onSelected: (_) => active.value = i,
                            ),
                        ],
                      ),
                      slider(
                        labels.aiFrequency,
                        rate * current.frequencyFactor,
                        0,
                        rate > 14 ? rate : 14,
                        28,
                        (v) => update(frequency: v / rate),
                      ),
                      slider(
                        labels.aiVolShift,
                        (current.volumePerSessionFactor - 1) * 100,
                        -100,
                        100,
                        40,
                        (v) => update(volume: 1 + v / 100),
                        pct: true,
                      ),
                      if (base.adherencePercent != null ||
                          current.adherencePercent != null)
                        slider(
                          labels.aiAdherence,
                          current.adherencePercent ?? base.adherencePercent!,
                          0,
                          100,
                          20,
                          (v) => update(attendance: v),
                          pct: true,
                        )
                      else
                        TextButton(
                          onPressed: () => update(attendance: 100),
                          child: Text(labels.aiAdherence),
                        ),
                      if (current.adherencePercent != null)
                        TextButton(
                          onPressed: () => update(reset: true),
                          child: Text(labels.cancel),
                        ),
                      slider(
                        labels.aiPause,
                        current.pause.inDays.toDouble(),
                        0,
                        widget.report.forecast.input.horizon.inDays.toDouble(),
                        widget.report.forecast.input.horizon.inDays,
                        (v) => update(pause: v.round()),
                        days: true,
                      ),
                    ],
                  );
                },
              ),
            ]),
            for (final row in [
              comparison.baseline,
              ...comparison.alternatives.values,
            ]) ...[
              const SizedBox(height: 10),
              AnalysisBlock(
                row.scenario.id == 'current'
                    ? labels.aiBase
                    : row.scenario.id == 'A'
                    ? labels.aiSimA
                    : labels.aiSimB,
                [
                  stat(labels.aiFrequency, number(row.weeklySessions)),
                  stat(labels.aiSessions, number(row.sessions)),
                  stat(labels.aiVolume, kg(row.volumeKg)),
                  stat(
                    labels.aiVolShift,
                    percent((row.scenario.volumePerSessionFactor - 1) * 100),
                  ),
                  stat(
                    labels.aiPause,
                    labels.aiDays(row.scenario.pause.inDays),
                  ),
                  stat(labels.aiAdherence, percent(row.adherencePercent)),
                  stat(
                    labels.aiChange,
                    '${number(row.sessionDelta)} · ${kg(row.volumeDeltaKg)}',
                  ),
                  stat(
                    labels.aiExpected,
                    kg(row.strength?.projection?.expectedKg),
                  ),
                  if (row.limits.contains(ScenarioLimit.missingAdherence))
                    Text(labels.aiNoAdherence),
                ],
              ),
            ],
            Text(labels.aiSimNote),
            Text(labels.aiSimLimit),
          ],
        );
      },
    );
  }

  Widget slider(
    String label,
    double value,
    double min,
    double max,
    int divisions,
    ValueChanged<double> change, {
    bool pct = false,
    bool days = false,
  }) => Column(
    children: [
      stat(
        label,
        pct
            ? percent(value)
            : days
            ? labels.aiDays(value.round())
            : number(value),
      ),
      Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        onChanged: change,
        semanticFormatterCallback: (v) => '$label ${number(v)}',
      ),
    ],
  );
}
