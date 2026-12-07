import 'package:flutter/material.dart';
import 'package:gymtactx/features/machine_faults/model/machine_fault_status.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/widgets/app_status_filter.dart';

class MachineFaultFilter extends StatelessWidget {
  const MachineFaultFilter({
    super.key,
    required this.selectedStatus,
    required this.onChanged,
  });

  final MachineFaultStatus selectedStatus;
  final ValueChanged<MachineFaultStatus> onChanged;

  static const _strings = AppStrings();

  @override
  Widget build(BuildContext context) {
    return AppStatusFilter<MachineFaultStatus>(
      selectedValue: selectedStatus,
      onChanged: onChanged,
      segments: [
        ButtonSegment(
          value: MachineFaultStatus.reported,
          label: Text(_strings.machineFaultReported),
        ),
        ButtonSegment(
          value: MachineFaultStatus.underMaintenance,
          label: Text(_strings.machineFaultMaintenance),
        ),
        ButtonSegment(
          value: MachineFaultStatus.resolved,
          label: Text(_strings.machineFaultResolved),
        ),
      ],
    );
  }
}
