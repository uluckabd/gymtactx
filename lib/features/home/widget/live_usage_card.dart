import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/language/app_strings.dart';
import '../model/gym_occupancy.dart';
import '../model/live_equipment_usage.dart';
import '../model/live_exercise_usage.dart';

enum _LiveUsageType { exercises, equipment }

class LiveUsageCard extends StatefulWidget {
  const LiveUsageCard({
    super.key,
    required this.exercises,
    required this.equipment,
    required this.totalPeople,
    this.suggestion,
    this.isDemo = false,
  });

  final List<LiveExerciseUsage> exercises;
  final List<LiveEquipmentUsage> equipment;

  final int totalPeople;

  final String? suggestion;
  final bool isDemo;

  @override
  State<LiveUsageCard> createState() => _LiveUsageCardState();
}

class _LiveUsageCardState extends State<LiveUsageCard> {
  final AppStrings _strings = const AppStrings();

  _LiveUsageType _selectedType = _LiveUsageType.exercises;

  final double _listHeight = 380;

  bool get _isExerciseSelected => _selectedType == _LiveUsageType.exercises;

  List<LiveExerciseUsage> _exerciseInput = const [];
  List<LiveEquipmentUsage> _equipmentInput = const [];
  List<LiveExerciseUsage> _sortedExercises = const [];
  List<LiveEquipmentUsage> _sortedEquipment = const [];
  Map<Key, int> _exerciseIndices = const {};
  Map<Key, int> _equipmentIndices = const {};

  @override
  void initState() {
    super.initState();
    _prepareLists();
  }

  @override
  void didUpdateWidget(covariant LiveUsageCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _prepareLists();
  }

  void _prepareLists() {
    if (!listEquals(_exerciseInput, widget.exercises)) {
      _exerciseInput = List.of(widget.exercises);
      _sortedExercises = [..._exerciseInput]
        ..sort((a, b) => b.activePeople.compareTo(a.activePeople));
      _exerciseIndices = {
        for (final (index, usage) in _sortedExercises.reversed.indexed)
          ValueKey(usage.exerciseId): _sortedExercises.length - index - 1,
      };
    }
    if (!listEquals(_equipmentInput, widget.equipment)) {
      _equipmentInput = List.of(widget.equipment);
      _sortedEquipment = [..._equipmentInput]
        ..sort((a, b) => b.occupancyRatio.compareTo(a.occupancyRatio));
      _equipmentIndices = {
        for (final (index, usage) in _sortedEquipment.reversed.indexed)
          ValueKey(usage.equipmentId): _sortedEquipment.length - index - 1,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildTabSelector(),
          const SizedBox(height: 16),
          _buildListDescription(),
          const SizedBox(height: 16),
          _buildSelectedList(),

          if (widget.suggestion != null &&
              widget.suggestion!.trim().isNotEmpty) ...[
            const SizedBox(height: 20),
            _buildSmartSuggestion(),
          ],

          if (widget.isDemo) ...[
            const SizedBox(height: 14),
            _buildDemoInformation(),
          ],
        ],
      ),
    );
  }

  // Kart başlığı

  Widget _buildHeader() {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.monitor_heart_outlined,
          size: 28,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _strings.liveUsage,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _strings.liveUsageDescription,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Hareketler ve ekipmanlar sekmeleri

  Widget _buildTabSelector() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: _LiveUsageTab(
              title: _strings.exercises,
              isSelected: _isExerciseSelected,
              onTap: () => _selectType(_LiveUsageType.exercises),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _LiveUsageTab(
              title: _strings.equipment,
              isSelected: !_isExerciseSelected,
              onTap: () => _selectType(_LiveUsageType.equipment),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListDescription() {
    final theme = Theme.of(context);

    return Text(
      _isExerciseSelected
          ? _strings.liveExercisesDescription
          : _strings.liveEquipmentDescription,
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }

  // Seçili sekmenin listesi

  Widget _buildSelectedList() {
    if (_isExerciseSelected) {
      return _buildExerciseList();
    }

    return _buildEquipmentList();
  }

  // Anlık hareket listesi

  Widget _buildExerciseList() {
    final List<LiveExerciseUsage> exercises = _sortedExercises;

    if (exercises.isEmpty) {
      return _buildEmptyState(_strings.noActiveExercises);
    }

    return SizedBox(
      height: _listHeight,
      child: ListView.builder(
        key: const PageStorageKey<String>('live_exercises'),
        primary: false,
        padding: EdgeInsets.zero,
        itemCount: exercises.length,
        findChildIndexCallback: (key) => _exerciseIndices[key],
        itemBuilder: (context, index) {
          final LiveExerciseUsage usage = exercises[index];

          return Padding(
            key: ValueKey(usage.exerciseId),
            padding: const EdgeInsets.only(bottom: 16),
            child: FadeSlideAnimation(
              delay:
                  AppAnimationDuration.staggerInterval *
                  index.clamp(0, 4).toInt(),
              child: _LiveExerciseUsageItem(
                usage: usage,
                rank: index + 1,
                totalPeople: widget.totalPeople,
              ),
            ),
          );
        },
      ),
    );
  }

  // Anlık ekipman listesi

  Widget _buildEquipmentList() {
    final List<LiveEquipmentUsage> equipment = _sortedEquipment;

    if (equipment.isEmpty) {
      return _buildEmptyState(_strings.noEquipmentUsage);
    }

    return SizedBox(
      height: _listHeight,
      child: ListView.builder(
        key: const PageStorageKey<String>('live_equipment'),
        primary: false,
        padding: EdgeInsets.zero,
        itemCount: equipment.length,
        findChildIndexCallback: (key) => _equipmentIndices[key],
        itemBuilder: (context, index) {
          final LiveEquipmentUsage usage = equipment[index];

          return Padding(
            key: ValueKey(usage.equipmentId),
            padding: const EdgeInsets.only(bottom: 16),
            child: FadeSlideAnimation(
              delay:
                  AppAnimationDuration.staggerInterval *
                  index.clamp(0, 4).toInt(),
              child: _LiveEquipmentUsageItem(usage: usage),
            ),
          );
        },
      ),
    );
  }

  // Yapay zekâ önerisi

  Widget _buildSmartSuggestion() {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _strings.gymtactAi,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            widget.suggestion!,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  // Veri bulunamadığında

  Widget _buildEmptyState(String message) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.fitness_center_outlined,
              size: 42,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 14),
            Text(
              message,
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

  Widget _buildDemoInformation() {
    final theme = Theme.of(context);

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
            _strings.liveUsageDemoData,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  void _selectType(_LiveUsageType type) {
    if (_selectedType == type) return;

    setState(() {
      _selectedType = type;
    });
  }
}

// Sekme butonu

class _LiveUsageTab extends StatelessWidget {
  const _LiveUsageTab({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: isSelected ? theme.colorScheme.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(9),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelLarge?.copyWith(
              color: isSelected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// Hareket kullanım satırı

class _LiveExerciseUsageItem extends StatelessWidget {
  const _LiveExerciseUsageItem({
    required this.usage,
    required this.rank,
    required this.totalPeople,
  });

  final LiveExerciseUsage usage;
  final int rank;
  final int totalPeople;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Row(
          children: [
            Text(
              rank.toString().padLeft(2, '0'),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 8),
            _UsageImage(imagePath: usage.imagePath),
            const SizedBox(width: 10),
            Expanded(child: _buildInformation(context)),
            const SizedBox(width: 6),
            _buildPeopleCount(context),
          ],
        ),
        const SizedBox(height: 10),
        _AnimatedUsageProgress(
          value: usage.progressValue(totalPeople),
          color: theme.colorScheme.primary,
        ),
      ],
    );
  }

  Widget _buildInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          usage.exerciseName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          usage.isEstimated ? _strings.estimatedData : _strings.activeExercise,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildPeopleCount(BuildContext context) {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: areAnimationsDisabled ? usage.activePeople.toDouble() : 0,
        end: usage.activePeople.toDouble(),
      ),
      duration: areAnimationsDisabled
          ? Duration.zero
          : AppAnimationDuration.chart,
      curve: AppAnimationCurve.entrance,
      builder: (context, value, child) {
        return Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '${value.round()}',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(
                text: ' ${_strings.person}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Ekipman kullanım satırı

class _LiveEquipmentUsageItem extends StatelessWidget {
  const _LiveEquipmentUsageItem({required this.usage});

  final LiveEquipmentUsage usage;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final Color statusColor = _getStatusColor(context);

    return Column(
      children: [
        Row(
          children: [
            _UsageImage(imagePath: usage.imagePath),
            const SizedBox(width: 12),
            Expanded(child: _buildInformation(context, statusColor)),
            const SizedBox(width: 8),
            _buildEquipmentCount(context),
          ],
        ),
        const SizedBox(height: 10),
        _AnimatedUsageProgress(value: usage.progressValue, color: statusColor),
      ],
    );
  }

  Widget _buildInformation(BuildContext context, Color statusColor) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          usage.equipmentName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _statusText,
          style: theme.textTheme.labelSmall?.copyWith(
            color: statusColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        if (usage.isEstimated) ...[
          const SizedBox(height: 3),
          Text(
            _strings.estimatedData,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEquipmentCount(BuildContext context) {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: areAnimationsDisabled ? usage.occupiedCount.toDouble() : 0,
        end: usage.occupiedCount.toDouble(),
      ),
      duration: areAnimationsDisabled
          ? Duration.zero
          : AppAnimationDuration.chart,
      curve: AppAnimationCurve.entrance,
      builder: (context, value, child) {
        return Text(
          '${value.round()}/${usage.operationalCount}',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        );
      },
    );
  }

  String get _statusText {
    if (usage.isUnavailable) {
      return _strings.equipmentUnavailable;
    }

    if (usage.isFullyOccupied) {
      return _strings.fullyOccupied;
    }

    return _strings.availableEquipmentLabel(usage.availableCount);
  }

  Color _getStatusColor(BuildContext context) {
    final theme = Theme.of(context);

    final bool isDark = theme.brightness == Brightness.dark;

    if (usage.isUnavailable) {
      return theme.colorScheme.error;
    }

    switch (usage.level) {
      case GymOccupancyLevel.low:
        return isDark ? Colors.lightGreen : Colors.green.shade800;

      case GymOccupancyLevel.medium:
        return isDark ? Colors.amber : Colors.orange.shade900;

      case GymOccupancyLevel.high:
        return theme.colorScheme.error;
    }
  }
}

// Ortak hareket ve ekipman görseli

class _UsageImage extends StatelessWidget {
  const _UsageImage({this.imagePath});

  final String? imagePath;

  final double _imageSize = 42;

  @override
  Widget build(BuildContext context) {
    final String? path = imagePath;

    if (path == null || path.isEmpty) {
      return _buildPlaceholder(context);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        path,
        width: _imageSize,
        height: _imageSize,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder(context);
        },
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: _imageSize,
      height: _imageSize,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(
        Icons.fitness_center_rounded,
        size: 22,
        color: theme.colorScheme.primary,
      ),
    );
  }
}

// Animasyonlu kullanım göstergesi

class _AnimatedUsageProgress extends StatelessWidget {
  const _AnimatedUsageProgress({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);
    final double target = value.clamp(0.0, 1.0).toDouble();

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: areAnimationsDisabled ? target : 0,
        end: target,
      ),
      duration: areAnimationsDisabled
          ? Duration.zero
          : AppAnimationDuration.chart,
      curve: AppAnimationCurve.entrance,
      builder: (context, progress, child) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: theme.colorScheme.outline.withValues(alpha: 0.25),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        );
      },
    );
  }
}
