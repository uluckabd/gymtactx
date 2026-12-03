import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';

import '../../../product/language/app_strings.dart';
import '../model/gym_occupancy.dart';

class GymOccupancyCard extends StatelessWidget {
  const GymOccupancyCard({
    super.key,
    required this.occupancy,
    this.isDemo = false,
  });

  final GymOccupancy? occupancy;
  final bool isDemo;

  final AppStrings _strings = const AppStrings();

  final double _cardPadding = 16;
  final double _indicatorSize = 110;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(_cardPadding),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: occupancy == null
          ? _buildEmptyState(context)
          : _buildContent(context, occupancy!),
    );
  }

  Widget _buildContent(BuildContext context, GymOccupancy data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context, data),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: _buildOccupancyInformation(context, data)),
            const SizedBox(width: 12),
            if (data.capacity > 0) _buildOccupancyIndicator(context, data),
          ],
        ),
        const SizedBox(height: 16),
        _buildFooter(context, data),
      ],
    );
  }

  // Salon adı ve açık/kapalı durumu

  Widget _buildHeader(BuildContext context, GymOccupancy data) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.business_rounded,
          size: 26,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            data.gymName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 8),
        _GymStatusIndicator(isOpen: data.isOpen),
      ],
    );
  }

  // Anlık kişi sayısı
  Widget _buildOccupancyInformation(BuildContext context, GymOccupancy data) {
    final theme = Theme.of(context);

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.liveGymOccupancy,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 8),

        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: animationsDisabled ? data.currentPeople.toDouble() : 0,
            end: data.currentPeople.toDouble(),
          ),
          duration: animationsDisabled
              ? Duration.zero
              : AppAnimationDuration.progress,
          curve: AppAnimationCurve.entrance,
          builder: (context, value, child) {
            return Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${value.round()}',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(
                    text: data.capacity > 0
                        ? ' / ${data.capacity} ${_strings.person}'
                        : ' ${_strings.person}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            );
          },
        ),

        if (data.capacity > 0) ...[
          const SizedBox(height: 8),
          _buildOccupancyLevel(context, data),
        ],
      ],
    );
  }

  // Yoğunluk seviyesi

  Widget _buildOccupancyLevel(BuildContext context, GymOccupancy data) {
    final theme = Theme.of(context);

    return Text(
      data.level.title,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: _getOccupancyColor(context, data.level),
        fontWeight: FontWeight.w600,
      ),
    );
  }

  // Dairesel doluluk göstergesi

  Widget _buildOccupancyIndicator(BuildContext context, GymOccupancy data) {
    final theme = Theme.of(context);

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: animationsDisabled ? data.occupancyPercentage.toDouble() : 0,
        end: data.occupancyPercentage.toDouble(),
      ),
      duration: animationsDisabled
          ? Duration.zero
          : AppAnimationDuration.progress,
      curve: AppAnimationCurve.entrance,
      builder: (context, value, child) {
        final double progress = (value / 100).clamp(0.0, 1.0).toDouble();

        return SizedBox(
          width: _indicatorSize,
          height: _indicatorSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: _indicatorSize,
                height: _indicatorSize,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  backgroundColor: theme.colorScheme.outline.withValues(
                    alpha: 0.30,
                  ),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    theme.colorScheme.primary,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '%${value.round()}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    _strings.occupancy,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // Veri bilgisi

  Widget _buildFooter(BuildContext context, GymOccupancy data) {
    final theme = Theme.of(context);

    final String information = isDemo
        ? _strings.demoData
        : '${data.isEstimated ? '${_strings.estimatedData} · ' : ''}'
              '${_strings.lastUpdated}: '
              '${_formatTime(data.updatedAt)}';

    return Row(
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 15,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            information,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  // Veri bulunamadığında

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(Icons.groups_outlined, size: 42, color: theme.colorScheme.primary),
        const SizedBox(height: 12),
        Text(
          _strings.liveGymOccupancy,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _strings.noGymData,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Color _getOccupancyColor(BuildContext context, GymOccupancyLevel level) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    switch (level) {
      case GymOccupancyLevel.low:
        return isDark ? Colors.lightGreen : Colors.green.shade800;

      case GymOccupancyLevel.medium:
        return isDark ? Colors.amber : Colors.orange.shade900;

      case GymOccupancyLevel.high:
        return Theme.of(context).colorScheme.error;
    }
  }

  String _formatTime(DateTime date) {
    final String hour = date.hour.toString().padLeft(2, '0');

    final String minute = date.minute.toString().padLeft(2, '0');

    return '$hour:$minute';
  }
}

// Salonun açık veya kapalı olduğunu gösteren widget

class _GymStatusIndicator extends StatelessWidget {
  const _GymStatusIndicator({required this.isOpen});

  final bool isOpen;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Color statusColor = isOpen
        ? theme.brightness == Brightness.dark
              ? Colors.lightGreen
              : Colors.green.shade800
        : theme.colorScheme.error;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          isOpen ? _strings.gymOpen : _strings.gymClosed,
          style: theme.textTheme.labelMedium?.copyWith(
            color: statusColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
