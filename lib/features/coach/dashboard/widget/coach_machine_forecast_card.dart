import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/dashboard/model/coach_machine_forecast.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_machine_hourly_chart.dart';
import 'package:gymtactx/product/constants/program_card_colors.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachMachineForecastCard extends StatefulWidget {
  const CoachMachineForecastCard({
    super.key,
    required this.forecasts,
    this.isDemo = false,
  });

  final List<CoachMachineForecast> forecasts;
  final bool isDemo;

  @override
  State<CoachMachineForecastCard> createState() =>
      _CoachMachineForecastCardState();
}

class _CoachMachineForecastCardState extends State<CoachMachineForecastCard> {
  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 16;

  final _selectedDay = ValueNotifier<int>(DateTime.now().weekday);

  final _selectedHour = ValueNotifier<String>('18:00');
  late final _selectedMachineId = ValueNotifier<String?>(
    widget.forecasts.firstOrNull?.machineId,
  );

  late final Listenable _selectionListenable;
  late final Listenable _chartListenable;
  final _hoursByDay = <int, List<String>>{};

  @override
  void initState() {
    super.initState();

    _selectionListenable = Listenable.merge([_selectedDay, _selectedHour]);
    _chartListenable = Listenable.merge([_selectedDay, _selectedMachineId]);
  }

  @override
  void didUpdateWidget(covariant CoachMachineForecastCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.forecasts, widget.forecasts)) {
      _hoursByDay.clear();
      if (!widget.forecasts.any(
        (machine) => machine.machineId == _selectedMachineId.value,
      )) {
        _selectedMachineId.value = widget.forecasts.firstOrNull?.machineId;
      }
    }
  }

  List<String> _getAvailableHours(int weekday) {
    return _hoursByDay.putIfAbsent(weekday, () {
      final hours = <String>{};
      for (final forecast in widget.forecasts) {
        hours.addAll(forecast.getForecastsForDay(weekday).keys);
      }

      return hours.toList()..sort();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),

            const SizedBox(height: _spacing),

            ListenableBuilder(
              listenable: _selectionListenable,
              builder: (context, child) {
                final day = _selectedDay.value;
                final hours = _getAvailableHours(day);

                final selectedHour = hours.contains(_selectedHour.value)
                    ? _selectedHour.value
                    : hours.firstOrNull;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildWeekdaySelector(),

                    const SizedBox(height: _spacing),

                    if (selectedHour == null)
                      Center(child: Text(_strings.noOccupancyForecast))
                    else ...[
                      _buildHourSelector(hours, selectedHour),

                      const SizedBox(height: _spacing),

                      _buildMachineList(day, selectedHour),
                    ],
                  ],
                );
              },
            ),

            if (widget.forecasts.isNotEmpty) ...[
              const Divider(height: _spacing * 2),
              _buildHourlyChart(),
            ],

            if (widget.isDemo) ...[
              const SizedBox(height: _spacing),

              Text(
                _strings.coachMachineForecastDemo,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHourlyChart() {
    return ListenableBuilder(
      listenable: _chartListenable,
      builder: (context, child) {
        final machine = widget.forecasts.firstWhere(
          (forecast) => forecast.machineId == _selectedMachineId.value,
        );
        final day = _selectedDay.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _strings.coachMachineHourlyForecast,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            DropdownButton<String>(
              key: const ValueKey('coachForecastMachine'),
              value: machine.machineId,
              isExpanded: true,
              borderRadius: BorderRadius.circular(12),
              items: [
                for (final forecast in widget.forecasts)
                  DropdownMenuItem(
                    value: forecast.machineId,
                    child: Text(
                      forecast.machineName,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (machineId) {
                if (widget.forecasts.any(
                  (forecast) => forecast.machineId == machineId,
                )) {
                  _selectedMachineId.value = machineId;
                }
              },
            ),
            const SizedBox(height: _spacing),
            CoachMachineHourlyChart(forecast: machine, weekday: day),
          ],
        );
      },
    );
  }

  // Kart başlığı

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.calendar_month_outlined,
          color: theme.colorScheme.primary,
          size: 28,
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _strings.coachMachineForecastTitle,
                style: theme.textTheme.titleMedium,
              ),

              const SizedBox(height: 4),

              Text(
                _strings.coachMachineForecastDescription,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Dinamik gün seçici

  Widget _buildWeekdaySelector() {
    return Row(
      children: List.generate(
        _strings.coachForecastWeekdays.length,
        (index) => Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: _buildDayButton(index),
          ),
        ),
      ),
    );
  }

  Widget _buildDayButton(int index) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final weekday = index + 1;
    final isSelected = _selectedDay.value == weekday;

    return Semantics(
      selected: isSelected,
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => _selectedDay.value = weekday,
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? colors.primary
                : colors.onSurface.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _strings.coachForecastWeekdays[index],
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isSelected ? colors.onPrimary : colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // Saat seçici

  Widget _buildHourSelector(List<String> hours, String selectedHour) {
    return Row(
      children: [
        Expanded(child: Text(_strings.coachMachineForecastHour)),

        DropdownButton<String>(
          key: const ValueKey('coachForecastHour'),
          value: selectedHour,
          borderRadius: BorderRadius.circular(12),
          items: hours.map((hour) {
            return DropdownMenuItem<String>(value: hour, child: Text(hour));
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              _selectedHour.value = value;
            }
          },
        ),
      ],
    );
  }

  // Dinamik makine listesi

  Widget _buildMachineList(int weekday, String hour) {
    final machines = widget.forecasts
        .where(
          (machine) =>
              machine.getPercentage(weekday: weekday, hour: hour) != null,
        )
        .toList();

    return ListView.separated(
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: machines.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: 16);
      },
      itemBuilder: (context, index) {
        final machine = machines[index];

        final percentage = machine.getPercentage(weekday: weekday, hour: hour)!;

        return _MachineForecastItem(
          key: ValueKey(machine.machineId),
          machineName: machine.machineName,
          percentage: percentage,
        );
      },
    );
  }

  @override
  void dispose() {
    _selectedDay.dispose();
    _selectedHour.dispose();
    _selectedMachineId.dispose();

    super.dispose();
  }
}

// Ortak makine tahmin satırı

class _MachineForecastItem extends StatelessWidget {
  const _MachineForecastItem({
    super.key,
    required this.machineName,
    required this.percentage,
  });

  final String machineName;
  final double percentage;

  Color _getColor(BuildContext context) {
    final Color color;

    if (percentage >= 80) {
      color = ProgramCardColors.red;
    } else if (percentage >= 60) {
      color = ProgramCardColors.orange;
    } else if (percentage >= 35) {
      color = ProgramCardColors.yellow;
    } else {
      color = ProgramCardColors.turquoise;
    }

    if (Theme.of(context).brightness == Brightness.dark) {
      return color;
    }

    return HSLColor.fromColor(color).withLightness(0.30).toColor();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getColor(context);

    return Column(
      children: [
        Row(
          children: [
            Icon(Icons.fitness_center, color: color, size: 20),

            const SizedBox(width: 10),

            Expanded(
              child: Text(machineName, style: theme.textTheme.bodyMedium),
            ),

            const SizedBox(width: 8),

            Text(
              '%${percentage.round()}',
              style: theme.textTheme.titleSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        LinearProgressIndicator(
          value: (percentage / 100).clamp(0.0, 1.0).toDouble(),
          minHeight: 7,
          borderRadius: BorderRadius.circular(8),
          color: color,
          backgroundColor: theme.colorScheme.onSurface.withValues(alpha: 0.08),
        ),
      ],
    );
  }
}
