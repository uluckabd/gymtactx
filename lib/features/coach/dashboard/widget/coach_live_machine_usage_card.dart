import 'package:flutter/material.dart';
import 'package:gymtactx/features/home/model/live_equipment_usage.dart';
import 'package:gymtactx/features/home/widget/live_usage_card.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/constants/program_card_colors.dart';

class CoachLiveMachineUsageCard extends StatelessWidget {
  const CoachLiveMachineUsageCard({
    super.key,
    required this.equipment,
    this.isDemo = false,
  });

  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 16;

  final List<LiveEquipmentUsage> equipment;
  final bool isDemo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),

            const SizedBox(height: _spacing),

            _buildSummary(context),

            const Divider(height: 32),

            if (equipment.isEmpty)
              Center(
                child: Text(
                  _strings.noEquipmentUsage,
                  style: theme.textTheme.bodySmall,
                ),
              )
            else
              _buildMachineList(),
          ],
        ),
      ),
    );
  }

  // Kart başlığı

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.monitor_heart_outlined,
          color: theme.colorScheme.primary,
          size: 28,
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            _strings.coachLiveMachineUsage,
            style: theme.textTheme.titleMedium,
          ),
        ),

        if (isDemo)
          Text(
            _strings.coachMachineDemoData,
            style: theme.textTheme.labelSmall,
          ),
      ],
    );
  }

  // Makine istatistikleri

  Widget _buildSummary(BuildContext context) {
    final theme = Theme.of(context);
    var operationalCount = 0;
    var occupiedCount = 0;
    var availableCount = 0;
    for (final item in equipment) {
      operationalCount += item.operationalCount;
      occupiedCount += item.occupiedCount;
      availableCount += item.availableCount;
    }

    return Row(
      children: [
        _buildStatistic(
          context,
          title: _strings.coachOperationalMachines,
          value: operationalCount,
          color: theme.colorScheme.onSurface,
        ),

        _buildStatistic(
          context,
          title: _strings.coachOccupiedMachines,
          value: occupiedCount,
          color: ProgramCardColors.orange,
        ),

        _buildStatistic(
          context,
          title: _strings.coachAvailableMachines,
          value: availableCount,
          color: ProgramCardColors.turquoise,
        ),
      ],
    );
  }

  Widget _buildStatistic(
    BuildContext context, {
    required String title,
    required int value,
    required Color color,
  }) {
    final theme = Theme.of(context);

    final displayColor = theme.brightness == Brightness.dark
        ? color
        : HSLColor.fromColor(color).withLightness(0.30).toColor();

    return Expanded(
      child: Column(
        children: [
          Text(
            value.toString(),
            style: theme.textTheme.headlineSmall?.copyWith(
              color: displayColor,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  // Dinamik makine listesi

  Widget _buildMachineList() {
    final machines = [...equipment]
      ..sort((a, b) => b.occupancyRatio.compareTo(a.occupancyRatio));

    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 300),
      child: ListView.separated(
        shrinkWrap: true,
        primary: false,
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.zero,
        itemCount: machines.length,
        separatorBuilder: (context, index) {
          return const Divider(height: 28);
        },
        itemBuilder: (context, index) {
          final machine = machines[index];

          return LiveEquipmentUsageItem(
            key: ValueKey(machine.equipmentId),
            usage: machine,
          );
        },
      ),
    );
  }
}
