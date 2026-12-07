import 'package:flutter/material.dart';
import 'package:gymtactx/features/program_requests/model/program_request_status.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/widgets/app_status_filter.dart';

class ProgramRequestFilter extends StatelessWidget {
  const ProgramRequestFilter({
    super.key,
    required this.selectedStatus,
    required this.onChanged,
  });

  final ProgramRequestStatus selectedStatus;
  final ValueChanged<ProgramRequestStatus> onChanged;

  static const _strings = AppStrings();

  @override
  Widget build(BuildContext context) {
    return AppStatusFilter<ProgramRequestStatus>(
      selectedValue: selectedStatus,
      onChanged: onChanged,
      segments: [
        ButtonSegment(
          value: ProgramRequestStatus.pending,
          label: Text(_strings.programRequestPending),
        ),
        ButtonSegment(
          value: ProgramRequestStatus.inProgress,
          label: Text(_strings.programRequestInProgress),
        ),
        ButtonSegment(
          value: ProgramRequestStatus.completed,
          label: Text(_strings.programRequestCompleted),
        ),
      ],
    );
  }
}
