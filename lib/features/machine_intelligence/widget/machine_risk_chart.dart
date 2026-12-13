import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../model/machine_risk_assessment.dart';
import 'machine_widgets.dart';

class MachineRiskChart extends StatelessWidget {
  const MachineRiskChart(this.forecast, {super.key, this.compact = false, this.simulation = false});
  final MachineRiskForecast forecast;
  final bool compact, simulation;

  @override
  Widget build(BuildContext context) {
    final current = forecast.assessment;
    final colors = Theme.of(context).colorScheme;
    final palette = [
      colors.primary, colors.error, colors.tertiary, colors.secondary, colors.onSurface,
    ];
    return MachineChoice<int>(7, (days, changeDays) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RiskBadge(current.score),
        const SizedBox(height: 10),
        choices([7, 15, 30], days, changeDays, mi.miDays),
        const SizedBox(height: 10),
        if (current.score.value == null) Text(mi.miMissing)
        else if (current.awaitingRelease &&
            forecast.series.values.every((s) => s.every((p) => p.score == null)))
          Text(mi.miBlocked)
        else MachineChoice<Set<RiskScenario>>(
          simulation ? forecast.series.keys.toSet() : {RiskScenario.current},
          (visible, select) {
            final history = forecast.history.reversed.take(days).toList().reversed.toList();
            final past = [...history, forecast.today];
            final series = <RiskScenario, List<MachineRiskPoint>>{
              for (final entry in forecast.series.entries)
                if (visible.contains(entry.key)) entry.key: [forecast.today, ...entry.value.take(days)],
            };
            final hasFuture = series.values.any((s) => s.skip(1).any((p) => p.score?.value != null));
            final hasHistory = history.any((p) => p.score?.value != null);
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (!compact) Wrap(spacing: 6, children: [
                for (final key in forecast.series.keys)
                  FilterChip(
                    showCheckmark: false,
                    avatar: Icon(_symbols[key.index], color: palette[key.index], size: 16),
                    label: Text(mi.miScenario[key.index]),
                    selected: visible.contains(key),
                    onSelected: (on) => select(on ? {...visible, key} : ({...visible}..remove(key))),
                  ),
              ]),
              if (!hasFuture) Text(mi.miNoForecast),
              if (hasHistory || hasFuture)
                MachineChoice<int>(days, (index, inspect) {
                  final selected = index.clamp(0, days * 2);
                  final points = selected <= days ? [past[selected]] :
                      [for (final line in series.values) line[selected - days]];
                  final events = points.expand((p) => p.events).toSet();
                  final selectedDate = date(selected <= days ? past[selected].date :
                      current.asOf.add(Duration(days: selected - days)));
                  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    const SizedBox(height: 12),
                    Wrap(alignment: WrapAlignment.spaceBetween, children: [
                      Text(mi.miPast), Text(mi.miToday), Text(mi.miFuture),
                    ]),
                    Row(children: [
                      SizedBox(height: compact ? 142 : 200, child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [for (final n in [100, 50, 0]) Text(mi.formatNumber(n),
                            style: Theme.of(context).textTheme.labelSmall)],
                      )),
                      const SizedBox(width: 8),
                      Expanded(child: LayoutBuilder(builder: (_, constraints) {
                        void pick(Offset position) => inspect(
                          (position.dx / constraints.maxWidth * days * 2).round().clamp(0, days * 2),
                        );
                        return Semantics(
                          label: mi.miRisk, value: selectedDate,
                          increasedValue: selected < days * 2
                              ? date(current.asOf.add(Duration(days: selected - days + 1))) : null,
                          decreasedValue: selected > 0
                              ? date(current.asOf.add(Duration(days: selected - days - 1))) : null,
                          onIncrease: selected < days * 2 ? () => inspect(selected + 1) : null,
                          onDecrease: selected > 0 ? () => inspect(selected - 1) : null,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTapDown: (event) => pick(event.localPosition),
                            onHorizontalDragUpdate: (event) => pick(event.localPosition),
                            child: CustomPaint(
                              size: Size(constraints.maxWidth, compact ? 142 : 200),
                              painter: _RiskPainter(past, series, selected, colors, palette),
                            ),
                          ),
                        );
                      })),
                    ]),
                    Wrap(alignment: WrapAlignment.spaceBetween, children: [
                      Text(date(past.first.date)), Text(date(current.asOf.add(Duration(days: days)))),
                    ]),
                    const SizedBox(height: 8),
                    Semantics(liveRegion: true, child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text(selectedDate, style: Theme.of(context).textTheme.labelLarge),
                        for (final point in points)
                          metric(point.scenario == null ? mi.miScale : mi.miScenario[point.scenario!.index],
                              number(point.score?.value)),
                        for (final event in events) Text(mi.miEvent[event.kind.index]),
                      ]),
                    )),
                    Text(mi.miTap, style: Theme.of(context).textTheme.bodySmall),
                    if (!compact) Wrap(spacing: 8, children: [
                      Icon(Icons.circle, size: 12, color: colors.error), Text(mi.miFault),
                      Icon(Icons.square, size: 12, color: colors.tertiary), Text(mi.miService),
                    ]),
                  ]);
                }, key: ValueKey(days)),
              if (!compact && !hasHistory) Text(mi.miArchived),
              for (final entry in series.entries) ...[
                const Divider(),
                metric(compact ? mi.miEnd : mi.miScenario[entry.key.index],
                    number(entry.value.last.score?.value)),
                if (entry.value.last.score case final end?) ...[
                  Text(mi.miArrow(mi.miLevels[current.score.level.index], mi.miLevels[end.level.index])),
                  if (!compact && end.value != null && current.score.value != null)
                    metric(mi.miChange, mi.miPoints(end.value! - current.score.value!)),
                  if (simulation)
                    metric(mi.miDaily, duration(entry.value.last.expectedUsage)),
                ]
                else if (!compact) Text(mi.miUnavailable),
              ],
            ]);
          },
        ),
        const SizedBox(height: 8),
        Text(mi.miWarning, style: Theme.of(context).textTheme.bodySmall),
      ],
    ));
  }
}

const _symbols = [Icons.show_chart, Icons.arrow_upward, Icons.arrow_downward,
  Icons.build_outlined, Icons.schedule];

class _RiskPainter extends CustomPainter {
  _RiskPainter(this.past, this.series, this.selected, this.colors, this.palette);
  final List<MachineRiskPoint> past;
  final Map<RiskScenario, List<MachineRiskPoint>> series;
  final int selected;
  final ColorScheme colors;
  final List<Color> palette;
  @override
  void paint(Canvas canvas, Size size) {
    final mid = past.length - 1;
    final step = size.width / (mid * 2);
    final h = size.height;
    final paint = Paint()..strokeWidth = 1;
    canvas.drawRect(Rect.fromLTWH(size.width / 2, 0, size.width / 2, h),
        paint..color = colors.primary.withValues(alpha: 0.06));
    paint.color = colors.outlineVariant;
    for (var i = 0; i <= 4; i++) {
      canvas.drawLine(Offset(0, i * h / 4), Offset(size.width, i * h / 4), paint);
    }
    for (final i in [mid, selected]) {
      canvas.drawLine(Offset(i * step, 0), Offset(i * step, h),
          paint..color = i == mid ? colors.onSurface : colors.primary);
    }
    void draw(List<MachineRiskPoint> points, int offset, Color color, int style) {
      Offset? previous;
      for (var i = 0; i < points.length; i++) {
        final x = (i + offset) * step;
        for (final event in points[i].events) {
          if (event.kind == RiskEventKind.faultReport) {
            canvas.drawCircle(Offset(x, 6), 3, paint..color = colors.error);
          } else {
            canvas.drawRect(Rect.fromCenter(center: Offset(x, 15), width: 6, height: 6),
                paint..color = colors.tertiary);
          }
        }
        final score = points[i].score?.value;
        if (score == null) { previous = null; continue; }
        final position = Offset(x, h * (1 - score / 100));
        paint..color = color..strokeWidth = 2.4;
        if (previous != null) {
          if (offset == 0) {
            canvas.drawLine(previous, position, paint);
          } else {
            final delta = position - previous;
            final length = delta.distance;
            final dash = math.min(4.0 + style, length * 0.65);
            for (var d = 0.0; d < length; d += dash + 3) {
              canvas.drawLine(previous + delta * (d / length),
                  previous + delta * (math.min(d + dash, length) / length), paint);
            }
          }
        }
        if (i + offset == selected || i + offset == mid || previous == null ||
            i == points.length - 1) {
          canvas.drawCircle(position, i + offset == selected ? 4 : 2.5, paint);
        }
        previous = position;
      }
    }
    draw(past, 0, colors.onSurface, 0);
    for (final line in series.entries) {
      draw(line.value, mid, palette[line.key.index], line.key.index);
    }
  }

  @override
  bool shouldRepaint(_RiskPainter oldDelegate) {
    if (oldDelegate.selected != selected || oldDelegate.colors != colors ||
        oldDelegate.past.length != past.length ||
        oldDelegate.series.length != series.length ||
        oldDelegate.past.last.score != past.last.score) {
      return true;
    }
    for (var i = 0; i < past.length - 1; i++) {
      if (past[i] != oldDelegate.past[i]) return true;
    }
    for (final entry in series.entries) {
      final old = oldDelegate.series[entry.key];
      if (old == null || old.length != entry.value.length) return true;
      for (var i = 1; i < old.length; i++) {
        if (old[i] != entry.value[i]) return true;
      }
    }
    return false;
  }
}
