import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/dashboard/controller/coach_dashboard_controller.dart';
import 'package:gymtactx/features/coach/dashboard/model/dashboard_load_status.dart';
import 'package:gymtactx/features/home/model/gym_occupancy.dart';
import 'package:gymtactx/features/home/widget/gym_occupancy_card.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachOccupancySection extends StatelessWidget {
  const CoachOccupancySection({
    super.key,
    required this.controller,
    this.isDemo = false,
  });

  final CoachDashboardController controller;
  final bool isDemo;

  static const _strings = AppStrings();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GymOccupancy?>(
      valueListenable: controller.occupancy,
      builder: (context, occupancy, child) {
        if (occupancy != null) {
          return Column(
            children: [
              GymOccupancyCard(occupancy: occupancy, isDemo: isDemo),
              ValueListenableBuilder<DashboardLoadStatus>(
                valueListenable: controller.loadStatus,
                builder: (context, status, child) {
                  if (status != DashboardLoadStatus.error) {
                    return const SizedBox.shrink();
                  }

                  return _buildError(context);
                },
              ),
            ],
          );
        }

        return ValueListenableBuilder<DashboardLoadStatus>(
          valueListenable: controller.loadStatus,
          builder: (context, status, child) {
            switch (status) {
              case DashboardLoadStatus.initial:
              case DashboardLoadStatus.loading:
                return _buildLoading();

              case DashboardLoadStatus.error:
                return _buildError(context);

              case DashboardLoadStatus.success:
                return GymOccupancyCard(occupancy: null, isDemo: isDemo);
            }
          },
        );
      },
    );
  }

  Widget _buildLoading() {
    return const Card(
      margin: EdgeInsets.zero,
      child: SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }

  Widget _buildError(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 36,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              _strings.coachDashboardLoadError,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () {
                controller.loadDashboard();
              },
              child: Text(_strings.coachDashboardRetry),
            ),
          ],
        ),
      ),
    );
  }
}
