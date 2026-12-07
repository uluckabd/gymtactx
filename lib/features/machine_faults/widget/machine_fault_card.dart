import 'package:flutter/material.dart';
import 'package:gymtactx/features/machine_faults/model/machine_fault.dart';
import 'package:gymtactx/features/machine_faults/model/machine_fault_status.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/theme/app_semantic_colors.dart';

class MachineFaultCard extends StatelessWidget {
  const MachineFaultCard({
    super.key,
    required this.fault,
    this.onPhotosTap,
    this.onUpdateStatus,
  });

  final MachineFault fault;
  final VoidCallback? onPhotosTap;
  final VoidCallback? onUpdateStatus;

  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 12;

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
            const Divider(),
            const SizedBox(height: _spacing),

            _buildDescription(context),

            const SizedBox(height: _spacing),

            _buildInformationRow(
              context,
              icon: Icons.person_outline_rounded,
              text: fault.reportedByMemberName,
            ),

            const SizedBox(height: 8),

            _buildInformationRow(
              context,
              icon: Icons.access_time_rounded,
              text: _createdTime,
            ),

            const SizedBox(height: _spacing),

            _buildPhotosSection(context),

            if (!fault.isResolved) ...[
              const SizedBox(height: _spacing),
              _buildActionButton(),
            ],
          ],
        ),
      ),
    );
  }

  // Makine başlığı ve arıza durumu

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor(context);

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.build_rounded, color: statusColor, size: 26),
        ),

        const SizedBox(width: _spacing),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                fault.machineName,
                style: theme.textTheme.titleMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 4),

              Text(
                '${fault.machineCode} · ${fault.machineArea}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        _buildStatus(context),
      ],
    );
  }

  Widget _buildStatus(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getStatusColor(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),

        const SizedBox(width: 5),

        Text(
          _statusTitle,
          style: theme.textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Arıza açıklaması

  Widget _buildDescription(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.machineFaultDescription,
          style: theme.textTheme.bodySmall,
        ),

        const SizedBox(height: 6),

        Text(
          fault.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  // Bildiren üye ve bildirim zamanı

  Widget _buildInformationRow(
    BuildContext context, {
    required IconData icon,
    required String text,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 17, color: theme.colorScheme.onSurfaceVariant),

        const SizedBox(width: 8),

        Expanded(child: Text(text, style: theme.textTheme.bodySmall)),
      ],
    );
  }

  // Arıza fotoğrafları

  Widget _buildPhotosSection(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Material(
      color: theme.scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: fault.hasPhotos ? onPhotosTap : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                fault.hasPhotos
                    ? Icons.photo_library_outlined
                    : Icons.image_not_supported_outlined,
                color: fault.hasPhotos
                    ? colors.primary
                    : colors.onSurfaceVariant,
                size: 26,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fault.hasPhotos
                          ? _strings.machineFaultViewPhotos
                          : _strings.machineFaultNoPhotos,
                      style: theme.textTheme.titleSmall,
                    ),

                    if (fault.hasPhotos) ...[
                      const SizedBox(height: 4),
                      Text(
                        _strings.machineFaultPhotoCount(fault.photoCount),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),

              if (fault.hasPhotos)
                Icon(Icons.chevron_right_rounded, color: colors.primary),
            ],
          ),
        ),
      ),
    );
  }

  // Durum güncelleme butonu

  Widget _buildActionButton() {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onUpdateStatus,
        child: Text(_strings.machineFaultUpdateStatus),
      ),
    );
  }

  // Durum metinleri

  String get _statusTitle {
    switch (fault.status) {
      case MachineFaultStatus.reported:
        return _strings.machineFaultReported;

      case MachineFaultStatus.underMaintenance:
        return _strings.machineFaultMaintenance;

      case MachineFaultStatus.resolved:
        return _strings.machineFaultResolved;
    }
  }

  // Semantik durum renkleri

  Color _getStatusColor(BuildContext context) {
    final theme = Theme.of(context);

    switch (fault.status) {
      case MachineFaultStatus.reported:
        return theme.colorScheme.error;

      case MachineFaultStatus.underMaintenance:
        return theme.warningColor;

      case MachineFaultStatus.resolved:
        return theme.successColor;
    }
  }

  // Bildirim zamanı

  String get _createdTime {
    final difference = DateTime.now().difference(fault.createdAt);

    if (difference.inDays >= 1) {
      return _strings.daysAgoLabel(difference.inDays);
    }

    if (difference.inHours >= 1) {
      return _strings.hoursAgoLabel(difference.inHours);
    }

    return _strings.minutesAgoLabel(
      difference.isNegative ? 0 : difference.inMinutes,
    );
  }
}
