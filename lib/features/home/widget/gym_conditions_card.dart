import 'package:flutter/material.dart';
import 'package:gymtactx/product/theme/app_semantic_colors.dart';

import '../../../product/language/app_strings.dart';
import '../model/gym_conditions.dart';

class GymConditionsCard extends StatelessWidget {
  const GymConditionsCard({
    super.key,
    required this.conditions,
    this.isDemo = false,
    this.onEdit,
    this.onTemperatureTap,
    this.onHumidityTap,
    this.onAirQualityTap,
    this.onCleaningTap,
  });

  final VoidCallback? onTemperatureTap;
  final VoidCallback? onHumidityTap;
  final VoidCallback? onAirQualityTap;
  final VoidCallback? onCleaningTap;
  final GymConditions? conditions;
  final bool isDemo;
  final VoidCallback? onEdit;

  final AppStrings _strings = const AppStrings();

  final double _cardPadding = 16;
  final double _itemSpacing = 12;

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 20),

          if (conditions == null)
            _buildEmptyState(context)
          else
            _buildConditionsGrid(context, conditions!),

          const SizedBox(height: 16),
          _buildFooter(context),
        ],
      ),
    );
  }

  // Kart başlığı

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.business_rounded,
          size: 28,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            _strings.gymConditions,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (onEdit != null)
          IconButton(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            color: theme.colorScheme.primary,
          ),
      ],
    );
  }

  // Salon koşulları grid yapısı

  Widget _buildConditionsGrid(BuildContext context, GymConditions data) {
    final List<_GymConditionItemData> items = [
      _getTemperatureData(context, data),
      _getHumidityData(context, data),
      _getAirQualityData(context, data),
      _getCleaningData(context, data),
    ];

    final List<VoidCallback?> actions = [
      onTemperatureTap,
      onHumidityTap,
      onAirQualityTap,
      onCleaningTap,
    ];

    return GridView.builder(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: _itemSpacing,
        mainAxisSpacing: _itemSpacing,
        mainAxisExtent: 156,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        return _GymConditionItem(data: items[index], onTap: actions[index]);
      },
    );
  }

  // Sıcaklık bilgisi

  _GymConditionItemData _getTemperatureData(
    BuildContext context,
    GymConditions data,
  ) {
    final double? temperature = data.temperature;

    return _GymConditionItemData(
      icon: Icons.thermostat_rounded,
      title: _strings.temperature,
      value: temperature == null
          ? '—'
          : '${_formatNumber(temperature)}'
                '${_strings.temperatureUnit}',
      description: temperature == null ? _strings.noConditionData : null,
      statusColor: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }

  // Nem oranı

  _GymConditionItemData _getHumidityData(
    BuildContext context,
    GymConditions data,
  ) {
    final double? humidity = data.humidity;

    return _GymConditionItemData(
      icon: Icons.water_drop_outlined,
      title: _strings.humidity,
      value: humidity == null ? '—' : _strings.formatPercentage(humidity),
      description: humidity == null ? _strings.noConditionData : null,
      statusColor: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }

  // Hava kalitesi

  _GymConditionItemData _getAirQualityData(
    BuildContext context,
    GymConditions data,
  ) {
    final theme = Theme.of(context);

    final bool? isVentilationActive = data.isVentilationActive;

    return _GymConditionItemData(
      icon: Icons.air_rounded,
      title: _strings.airQuality,
      value: _getAirQualityTitle(data.airQuality),
      valueColor: _getAirQualityColor(context, data.airQuality),
      description: isVentilationActive == null
          ? null
          : isVentilationActive
          ? _strings.ventilationActive
          : _strings.ventilationInactive,
      statusColor: isVentilationActive == null
          ? theme.colorScheme.onSurfaceVariant
          : isVentilationActive
          ? _positiveColor(context)
          : _warningColor(context),
    );
  }

  // Son temizlik bilgisi

  _GymConditionItemData _getCleaningData(
    BuildContext context,
    GymConditions data,
  ) {
    final Duration? duration = data.timeSinceCleaning;

    return _GymConditionItemData(
      icon: Icons.cleaning_services_outlined,
      title: _strings.lastCleaning,
      value: duration == null ? '—' : _formatCleaningDuration(duration),
      description: duration == null
          ? _strings.noConditionData
          : _strings.cleaningCompleted,
      statusColor: duration == null
          ? Theme.of(context).colorScheme.onSurfaceVariant
          : _positiveColor(context),
    );
  }

  // Hava kalitesi başlığı

  String _getAirQualityTitle(GymAirQuality quality) {
    switch (quality) {
      case GymAirQuality.good:
        return _strings.good;

      case GymAirQuality.moderate:
        return _strings.moderateAirQuality;

      case GymAirQuality.poor:
        return _strings.poorAirQuality;

      case GymAirQuality.unknown:
        return '—';
    }
  }

  // Hava kalitesi rengi

  Color _getAirQualityColor(BuildContext context, GymAirQuality quality) {
    final theme = Theme.of(context);

    switch (quality) {
      case GymAirQuality.good:
        return _positiveColor(context);

      case GymAirQuality.moderate:
        return _warningColor(context);

      case GymAirQuality.poor:
        return theme.errorColor;

      case GymAirQuality.unknown:
        return theme.colorScheme.onSurfaceVariant;
    }
  }

  // Temizlik süresini formatlama

  String _formatCleaningDuration(Duration duration) {
    if (duration.inDays >= 1) {
      return _strings.daysAgoLabel(duration.inDays);
    }

    if (duration.inHours >= 1) {
      return _strings.hoursAgoLabel(duration.inHours);
    }

    return _strings.minutesAgoLabel(duration.inMinutes);
  }

  // Veri bulunamadığında

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.sensors_off_rounded,
              size: 44,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              _strings.noGymData,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Demo veri ve güncelleme bilgisi

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);

    final GymConditions? data = conditions;

    if (!isDemo && data == null) {
      return const SizedBox.shrink();
    }

    final String information = isDemo
        ? _strings.gymConditionsDemoData
        : _strings.lastUpdatedLabel(_strings.clockTime(data!.updatedAt));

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

  Color _positiveColor(BuildContext context) {
    return Theme.of(context).successColor;
  }

  Color _warningColor(BuildContext context) {
    return Theme.of(context).warningColor;
  }

  String _formatNumber(double value) => _strings.formatNumber(value);
}

// Kartların ortak veri modeli

class _GymConditionItemData {
  const _GymConditionItemData({
    required this.icon,
    required this.title,
    required this.value,
    required this.statusColor,
    this.description,
    this.valueColor,
  });

  final IconData icon;
  final String title;
  final String value;
  final String? description;

  final Color statusColor;
  final Color? valueColor;
}

// Ortak salon koşulu kartı

class _GymConditionItem extends StatelessWidget {
  const _GymConditionItem({required this.data, this.onTap});

  final _GymConditionItemData data;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.scaffoldBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(data.icon, size: 28, color: theme.colorScheme.primary),
                  const Spacer(),
                  if (onTap != null)
                    Icon(
                      Icons.edit_outlined,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                ],
              ),

              const Spacer(),

              Text(
                data.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                data.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: data.valueColor ?? theme.colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),

              if (data.description != null) ...[
                const SizedBox(height: 8),
                _buildStatus(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatus(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(
            color: data.statusColor,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            data.description!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: data.statusColor,
            ),
          ),
        ),
      ],
    );
  }
}
