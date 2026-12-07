import 'package:flutter/material.dart';
import 'package:gymtactx/features/program_requests/data/program_request_mock_data.dart';
import 'package:gymtactx/features/program_requests/model/program_request.dart';
import 'package:gymtactx/features/program_requests/model/program_request_status.dart';
import 'package:gymtactx/features/program_requests/widget/program_request_card.dart';
import 'package:gymtactx/features/program_requests/widget/program_request_filter.dart';
import 'package:gymtactx/features/program_requests/widget/program_request_summary.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class ProgramRequestsPage extends StatefulWidget {
  const ProgramRequestsPage({super.key, required this.gymId});

  final String gymId;

  @override
  State<ProgramRequestsPage> createState() => _ProgramRequestsPageState();
}

class _ProgramRequestsPageState extends State<ProgramRequestsPage> {
  static const _strings = AppStrings();
  static const double _padding = 16;
  static const double _spacing = 16;

  late List<ProgramRequest> _requests;

  final _selectedStatus = ValueNotifier<ProgramRequestStatus>(
    ProgramRequestStatus.pending,
  );

  @override
  void initState() {
    super.initState();

    _requests = ProgramRequestMockData.getRequests(widget.gymId);
  }

  int _countRequests(ProgramRequestStatus status) {
    return _requests.where((request) => request.status == status).length;
  }

  List<ProgramRequest> _filterRequests(ProgramRequestStatus status) {
    return _requests.where((request) => request.status == status).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.coachProgramRequests)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: Column(
            children: [
              FadeSlideAnimation(child: _buildSummary()),

              const SizedBox(height: _spacing),

              FadeSlideAnimation(
                delay: AppAnimationDuration.staggerInterval,
                child: _buildFilter(),
              ),

              const SizedBox(height: _spacing),

              Expanded(child: _buildRequests()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummary() {
    return ProgramRequestSummary(
      pendingCount: _countRequests(ProgramRequestStatus.pending),
      inProgressCount: _countRequests(ProgramRequestStatus.inProgress),
      completedCount: _countRequests(ProgramRequestStatus.completed),
    );
  }

  Widget _buildFilter() {
    return ValueListenableBuilder<ProgramRequestStatus>(
      valueListenable: _selectedStatus,
      builder: (context, status, child) {
        return ProgramRequestFilter(
          selectedStatus: status,
          onChanged: (value) {
            _selectedStatus.value = value;
          },
        );
      },
    );
  }

  Widget _buildRequests() {
    return ValueListenableBuilder<ProgramRequestStatus>(
      valueListenable: _selectedStatus,
      builder: (context, status, child) {
        final requests = _filterRequests(status);

        if (requests.isEmpty) {
          return _buildEmptyState(context);
        }

        return ListView.separated(
          key: ValueKey(status),
          itemCount: requests.length,
          separatorBuilder: (context, index) {
            return const SizedBox(height: _spacing);
          },
          itemBuilder: (context, index) {
            final request = requests[index];
            final animationIndex = index > 3 ? 3 : index;

            return FadeSlideAnimation(
              key: ValueKey(request.id),
              delay: AppAnimationDuration.staggerInterval * animationIndex,
              child: ProgramRequestCard(request: request),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 48,
            color: theme.colorScheme.primary,
          ),

          const SizedBox(height: 12),

          Text(
            _strings.programRequestEmpty,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _selectedStatus.dispose();
    super.dispose();
  }
}
