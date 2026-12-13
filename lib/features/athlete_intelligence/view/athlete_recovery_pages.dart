import 'package:flutter/material.dart';
import 'package:gymtactx/features/athlete_intelligence/controller/athlete_controller.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_wellness.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_training_load_analyzer.dart';
import 'package:gymtactx/features/athlete_intelligence/widget/athlete_widgets.dart';
import 'package:gymtactx/features/calendar/model/scheduled_workout.dart';
import 'package:gymtactx/features/calendar/view/calendar_page.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';

class AthleteRecoveryAnalysisPage extends StatelessWidget {
  const AthleteRecoveryAnalysisPage(this.controller, {super.key});
  final AthleteController controller;
  @override
  Widget build(
    BuildContext context,
  ) => AnalysisScreen(controller, labels.aiRecovery, (context, r) {
    final training = r.training;
    final info = r.recovery.latest;
    return [
      if (!controller.coach)
        _WellnessForm(controller)
      else
        Text(labels.aiPrivate),
      if (!controller.coach)
        AnalysisBlock(labels.aiWellness, [
          stat(labels.aiRatings[0], labels.aiFatigue[r.fatigue.level.index]),
          stat(
            labels.aiRatings[1],
            number(
              r.fatigue.reports.reversed
                  .where((v) => v.rpe != null)
                  .firstOrNull
                  ?.rpe,
            ),
          ),
          stat(labels.aiRatings[2], labels.aiDuration(info.sleep?.sleep)),
          stat(labels.aiRatings[3], number(info.sleepQuality?.sleepQuality)),
          stat(labels.aiRatings[4], number(info.energy?.energy)),
          stat(labels.aiRatings[5], number(info.soreness?.soreness)),
          if (r.fatigue.reports.isEmpty) Text(labels.aiMissing),
        ]),
      if (training.total.sessions == 0)
        Text(labels.aiEmpty)
      else ...[
        AnalysisBlock(labels.aiLoad, [
          stat(labels.aiWeekLoad, kg(training.last7.current.volumeKg)),
          stat(labels.aiTodayData, kg(training.last28.current.volumeKg)),
          stat(labels.aiSessions, training.last28.current.sessions),
          stat(labels.aiRpeLoad, number(training.last28.current.sessionRpe)),
          stat(labels.aiSince, labels.aiDuration(r.recovery.overall.sinceLast)),
          Text(labels.aiTimeUTC),
          series(labels.aiDaily, training.daily),
          series(labels.aiWeeks, training.weekly),
          ExpansionTile(
            title: Text(labels.aiRest),
            children: [
              if (training.restIntervals.isEmpty) Text(labels.aiNone),
              for (final gap in training.restIntervals.reversed.take(28))
                Text(labels.aiDuration(gap)),
            ],
          ),
        ]),
        AnalysisBlock(labels.aiLast, [
          Text(labels.aiNoRecovery),
          for (final e in r.recovery.groups.entries)
            ExpansionTile(
              title: Text(e.key.title),
              subtitle: Text(date(e.value.last)),
              children: [
                stat(labels.aiSince, labels.aiDuration(e.value.sinceLast)),
                stat(labels.aiMean, labels.aiDuration(e.value.averageGap)),
                stat(labels.aiVolume, kg(e.value.recentVolumeKg)),
              ],
            ),
        ]),
      ],
    ];
  });
  Widget series(
    String title,
    Map<DateTime, TrainingLoad> data,
  ) => ExpansionTile(
    title: Text(title),
    children: [
      for (final e in data.entries.toList().reversed.take(28))
        ListTile(
          title: Text(labels.numericDate(e.key)),
          subtitle: Text(
            '${kg(e.value.volumeKg)} · ${labels.aiSessions} ${e.value.sessions} · ${labels.aiRpeLoad} ${number(e.value.sessionRpe)}',
          ),
        ),
    ],
  );
}

class _WellnessForm extends StatefulWidget {
  const _WellnessForm(this.c);
  final AthleteController c;
  @override
  State<_WellnessForm> createState() => _FormState();
}

class _FormState extends State<_WellnessForm> {
  final key = GlobalKey<FormState>();
  final values = List<double?>.filled(6, null);
  String? session;
  final error = ValueNotifier(false);
  @override
  void dispose() {
    error.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Card(
    child: ExpansionTile(
      leading: const Icon(Icons.add_circle_outline),
      title: Text(labels.aiEnter),
      maintainState: true,
      childrenPadding: const EdgeInsets.all(14),
      children: [
        Form(
          key: key,
          child: Column(
            children: [
              Text(labels.aiTemporary),
              Text(labels.aiOptional),
              if (widget.c.sessions.isNotEmpty)
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  decoration: InputDecoration(labelText: labels.aiSession),
                  items: [
                    DropdownMenuItem(value: '', child: Text(labels.aiChoose)),
                    for (final s in widget.c.sessions)
                      DropdownMenuItem(
                        value: s.id,
                        child: Text(
                          '${date(s.finishedAt)} · ${s.title}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => session = v == '' ? null : v,
                ),
              for (var i = 0; i < 6; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: TextFormField(
                    key: ValueKey('rating$i'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(labelText: labels.aiRatings[i]),
                    validator: (text) {
                      final raw = text?.trim() ?? '';
                      final n = double.tryParse(raw.replaceAll(',', '.'));
                      if (raw.isNotEmpty &&
                          (n == null ||
                              !n.isFinite ||
                              n < 0 ||
                              n > (i == 2 ? 24 : 10))) {
                        return labels.aiInvalid;
                      }
                      if (i == 1 && n != null && session == null) {
                        return labels.aiRpeHelp;
                      }
                      values[i] = n;
                      return null;
                    },
                  ),
                ),
              ValueListenableBuilder(
                valueListenable: error,
                builder: (_, visible, _) =>
                    visible ? Text(labels.aiInvalid) : const SizedBox.shrink(),
              ),
              FilledButton(
                onPressed: () {
                  if (!key.currentState!.validate()) return;
                  error.value = values.every((v) => v == null);
                  if (error.value) return;
                  widget.c.saveReport(
                    AthleteWellness(
                      memberId: widget.c.memberId,
                      recordedAt: widget.c.clock(),
                      sessionId: session,
                      fatigue: values[0],
                      rpe: values[1],
                      sleep: values[2] == null
                          ? null
                          : Duration(minutes: (values[2]! * 60).round()),
                      sleepQuality: values[3],
                      energy: values[4],
                      soreness: values[5],
                    ),
                  );
                },
                child: Text(labels.save),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class AthleteAdherencePage extends StatefulWidget {
  const AthleteAdherencePage(this.controller, {super.key});
  final AthleteController controller;
  @override
  State<AthleteAdherencePage> createState() => _AdherenceState();
}

class _AdherenceState extends State<AthleteAdherencePage> {
  final selected = ValueNotifier(DateUtils.dateOnly(DateTime.now()));
  @override
  void dispose() {
    selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return AnalysisScreen(c, labels.aiAdherence, (context, r) {
      final a = r.adherence, t = a.total;
      final known = t.limits.isEmpty;
      final free = c.sessions.where((s) => s.isFreeWorkout).length;
      final recordsByDay =
          <DateTime, List<({String title, bool isFreeWorkout})>>{};
      for (final session in c.sessions) {
        final end = session.finishedAt;
        if (end == null) continue;
        (recordsByDay[DateUtils.dateOnly(end.toLocal())] ??= []).add((
          title: session.title,
          isFreeWorkout: session.isFreeWorkout,
        ));
      }
      final completedDays = recordsByDay.keys.toSet();
      return [
        AnalysisBlock(labels.aiAdherence, [
          if (!known) Text(labels.aiPlanMissing),
          stat(labels.aiAdherence, percent(t.attendancePercent)),
          AnalysisBar(t.attendancePercent),
          stat(labels.aiPlanned, known ? t.planned : null),
          stat(labels.aiCompleted, known ? t.completed : null),
          stat(labels.aiPartial, known ? t.partial : null),
          stat(labels.aiMissed, known ? t.missed : null),
          stat(labels.aiPlannedSets, known ? t.plannedSets : null),
          stat(labels.aiActualSets, known ? t.completedSets : null),
          stat(labels.aiStreak, known ? t.longestStreak : null),
          for (final e in {
            labels.aiWeek: a.weekly,
            labels.aiMonth: a.monthly,
          }.entries) ...[
            const Divider(),
            stat(e.key, percent(e.value.current.attendancePercent)),
            AnalysisBar(e.value.current.attendancePercent),
            stat(
              labels.aiPrevious,
              percent(e.value.previous.attendancePercent),
            ),
            AnalysisBar(e.value.previous.attendancePercent),
            stat(labels.aiPeriodChange, number(e.value.attendanceChangePoints)),
          ],
        ]),
        AnalysisBlock(labels.aiRegistered, [
          stat(labels.aiFree, free),
          stat(labels.aiPlannedActual, c.sessions.length - free),
        ]),
        ValueListenableBuilder(
          valueListenable: selected,
          builder: (context, day, _) {
            final records = recordsByDay[day] ?? const [];
            return Column(
              children: [
                workoutCalendarCard(
                  selected: day,
                  workouts: c.calendar,
                  completedDays: completedDays,
                  onChanged: (value) => selected.value = value,
                ),
                if (records.isEmpty)
                  Text(c.calendar[day]?.status.title ?? labels.aiNoPlan),
                for (final record in records)
                  ListTile(
                    title: Text(record.title),
                    subtitle: Text(
                      record.isFreeWorkout
                          ? labels.aiFree
                          : labels.aiPlannedActual,
                    ),
                  ),
              ],
            );
          },
        ),
      ];
    });
  }
}
