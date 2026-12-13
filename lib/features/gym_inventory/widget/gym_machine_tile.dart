import 'package:flutter/material.dart';
import 'package:gymtactx/features/gym_inventory/model/gym_machine.dart';
import 'package:gymtactx/features/gym_inventory/widget/gym_machine_status.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class GymMachineTile extends StatelessWidget {
  const GymMachineTile({super.key, required this.machine, this.onImageTap, this.onTap});

  static const _strings = AppStrings();

  final GymMachine machine;
  final VoidCallback? onImageTap;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      leading: _buildMachineIcon(context),
      title: Text(machine.name, style: theme.textTheme.titleSmall),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),

          Text(
            '${machine.code} · ${machine.area}',
            style: theme.textTheme.bodySmall,
          ),

          const SizedBox(height: 6),

          _buildStatus(context),
        ],
      ),
      trailing: IconButton(
        onPressed: onImageTap,
        tooltip: _strings.gymMachineViewImage,
        icon: const Icon(Icons.image_outlined),
      ),
    );
  }

  Widget _buildMachineIcon(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.fitness_center_outlined,
        color: theme.colorScheme.primary,
      ),
    );
  }

  Widget _buildStatus(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getStatusColor(theme);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 7, color: color),

        const SizedBox(width: 6),

        Flexible(child: Text(
          _getStatusLabel(),
          style: theme.textTheme.labelSmall?.copyWith(color: color),
        )),
      ],
    );
  }

  String _getStatusLabel() {
    switch (machine.status) {
      case GymMachineStatus.active:
        return _strings.gymMachineActive;

      case GymMachineStatus.faulty:
        return _strings.gymMachineFaulty;

      case GymMachineStatus.underMaintenance:
        return _strings.gymMachineMaintenance;
    }
  }

  Color _getStatusColor(ThemeData theme) {
    switch (machine.status) {
      case GymMachineStatus.active:
        return theme.colorScheme.primary;

      case GymMachineStatus.faulty:
        return theme.colorScheme.error;

      case GymMachineStatus.underMaintenance:
        return theme.colorScheme.tertiary;
    }
  }
}
