import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../data/statistics_mock_data.dart';
import '../model/personal_record.dart';

class PersonalRecordsView extends StatefulWidget {
  const PersonalRecordsView({super.key, required this.onRecordSelected});

  final ValueChanged<Exercise> onRecordSelected;

  @override
  State<PersonalRecordsView> createState() => _PersonalRecordsViewState();
}

class _PersonalRecordsViewState extends State<PersonalRecordsView>
    with AutomaticKeepAliveClientMixin {
  final _strings = const AppStrings();
  final _mockData = const StatisticsMockData();

  final double _padding = 16;
  final double _sectionSpacing = 24;
  final double _itemSpacing = 12;

  late final List<PersonalRecord> _records;

  MuscleGroup? _selectedMuscleGroup;

  @override
  void initState() {
    super.initState();
    _records = _mockData.personalRecords;
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(_padding, _padding, _padding, _padding + 50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FadeSlideAnimation(child: _buildSummaryCard()),

          SizedBox(height: _sectionSpacing),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 100),
            child: ScaleTapAnimation(
              pressedScale: 0.97,
              child: _buildMuscleGroupFilter(),
            ),
          ),

          SizedBox(height: _sectionSpacing),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 200),
            child: _buildRecordsTitle(),
          ),

          SizedBox(height: _itemSpacing),

          _buildRecordsList(),
        ],
      ),
    );
  }

  // Rekor hesaplamaları

  int get _newRecordsThisMonth {
    final now = DateTime.now();

    return _records.where((record) {
      return record.previousWeight != null &&
          record.recordDate.year == now.year &&
          record.recordDate.month == now.month;
    }).length;
  }

  List<PersonalRecord> get _filteredRecords {
    if (_selectedMuscleGroup == null) {
      return _records;
    }

    return _records.where((record) {
      return record.exercise.muscleGroup == _selectedMuscleGroup;
    }).toList();
  }

  // Rekor özeti

  Widget _buildSummaryCard() {
    return Container(
      padding: EdgeInsets.all(_padding),
      decoration: _buildDecoration(),
      child: Column(
        children: [
          _buildSummaryHeader(),
          SizedBox(height: _sectionSpacing),
          _buildSummaryMetrics(),
        ],
      ),
    );
  }

  BoxDecoration _buildDecoration() {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colorScheme.outline),
    );
  }

  Widget _buildSummaryHeader() {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.65,
              end: 1.0,
            ),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.achievement,
            curve: AppAnimationCurve.softBounce,
            builder: (context, scale, child) {
              return Transform.scale(scale: scale, child: child);
            },
            child: Icon(
              Icons.emoji_events_outlined,
              color: theme.colorScheme.primary,
              size: 32,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_strings.personalRecords, style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(
                _strings.personalRecordsDescription,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryMetrics() {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryMetric(
            value: _records.length,
            title: _strings.exercisesWithRecords,
          ),
        ),
        SizedBox(
          height: 54,
          child: VerticalDivider(color: Theme.of(context).colorScheme.outline),
        ),
        Expanded(
          child: _buildSummaryMetric(
            value: _newRecordsThisMonth,
            title: _strings.newRecordsThisMonth,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryMetric({required int value, required String title}) {
    final theme = Theme.of(context);

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: animationsDisabled ? value.toDouble() : 0,
            end: value.toDouble(),
          ),
          duration: animationsDisabled
              ? Duration.zero
              : AppAnimationDuration.progress,
          curve: AppAnimationCurve.entrance,
          builder: (context, animatedValue, child) {
            return Text(
              '${animatedValue.round()}',
              style: theme.textTheme.headlineMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  // Kas grubu filtresi

  Widget _buildMuscleGroupFilter() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: _buildDecoration(),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<MuscleGroup?>(
          value: _selectedMuscleGroup,
          isExpanded: true,
          dropdownColor: theme.colorScheme.surface,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: theme.colorScheme.primary,
          ),
          items: [
            DropdownMenuItem<MuscleGroup?>(
              value: null,
              child: Text(_strings.allTime),
            ),
            ...MuscleGroup.values.map((muscleGroup) {
              return DropdownMenuItem<MuscleGroup?>(
                value: muscleGroup,
                child: Text(muscleGroup.title),
              );
            }),
          ],
          onChanged: _handleMuscleGroupChanged,
        ),
      ),
    );
  }

  void _handleMuscleGroupChanged(MuscleGroup? muscleGroup) {
    setState(() {
      _selectedMuscleGroup = muscleGroup;
    });
  }

  // Kişisel rekor listesi

  Widget _buildRecordsTitle() {
    return Text(
      _strings.allTimeBest,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }

  Widget _buildRecordsList() {
    final records = _filteredRecords;

    if (records.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.separated(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: records.length,
      separatorBuilder: (context, index) {
        return SizedBox(height: _itemSpacing);
      },
      itemBuilder: (context, index) {
        final record = records[index];
        final int delayIndex = index > 4 ? 4 : index;

        return FadeSlideAnimation(
          key: ValueKey(record.exercise.name),
          delay: AppAnimationDuration.staggerInterval * delayIndex,
          child: ScaleTapAnimation(
            pressedScale: 0.97,
            child: _PersonalRecordCard(
              record: record,
              onTap: () {
                widget.onRecordSelected(record.exercise);
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: _buildDecoration(),
      child: Column(
        children: [
          Icon(
            Icons.emoji_events_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(_strings.noPersonalRecords, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _PersonalRecordCard extends StatelessWidget {
  const _PersonalRecordCard({required this.record, required this.onTap});

  final PersonalRecord record;
  final VoidCallback onTap;

  final _strings = const AppStrings();

  final double _padding = 16;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          padding: EdgeInsets.all(_padding),
          decoration: _buildDecoration(context),
          child: Column(
            children: [
              _buildHeader(context),
              const Divider(height: 28),
              _buildWeightComparison(context),
              const SizedBox(height: 16),
              _buildRecordInformation(context),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration _buildDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colorScheme.outline),
    );
  }

  // Hareket bilgileri

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            Icons.emoji_events_outlined,
            color: theme.colorScheme.primary,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(record.exercise.name, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                record.exercise.muscleGroup?.title ?? '',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
      ],
    );
  }

  // Önceki ve güncel rekor karşılaştırması

  Widget _buildWeightComparison(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(child: _buildPreviousRecord(context)),
        Icon(
          Icons.arrow_forward,
          size: 20,
          color: colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 12),
        Expanded(child: _buildCurrentRecord(context)),
        const SizedBox(width: 8),
        _buildImprovement(context),
      ],
    );
  }

  Widget _buildPreviousRecord(BuildContext context) {
    final theme = Theme.of(context);
    final previousWeight = record.previousWeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_strings.previousRecord, style: theme.textTheme.bodySmall),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            previousWeight == null ? '-' : _formatWeight(previousWeight),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCurrentRecord(BuildContext context) {
    final theme = Theme.of(context);

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_strings.currentRecord, style: theme.textTheme.bodySmall),

        const SizedBox(height: 6),

        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: animationsDisabled ? record.currentWeight : 0,
            end: record.currentWeight,
          ),
          duration: animationsDisabled
              ? Duration.zero
              : AppAnimationDuration.progress,
          curve: AppAnimationCurve.entrance,
          builder: (context, value, child) {
            return FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _formatWeight(value),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildImprovement(BuildContext context) {
    final improvement = record.improvement;

    if (improvement == null || improvement <= 0) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: animationsDisabled ? 1.0 : 0.75, end: 1.0),
      duration: animationsDisabled
          ? Duration.zero
          : AppAnimationDuration.achievement,
      curve: AppAnimationCurve.softBounce,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '+${_formatWeight(improvement)}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  // Rekor tarihi ve tekrar sayısı

  Widget _buildRecordInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.calendar_today_outlined,
          size: 15,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            _formatDate(record.recordDate),
            style: theme.textTheme.bodySmall,
          ),
        ),
        Icon(Icons.repeat, size: 16, color: theme.colorScheme.primary),
        const SizedBox(width: 4),
        Text(
          '${record.repetitions} ${_strings.repetition}',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  String _formatWeight(double weight) {
    final value = weight.toStringAsFixed(
      weight == weight.roundToDouble() ? 0 : 1,
    );

    return '${value.replaceAll('.', ',')} '
        '${_strings.kilogram}';
  }

  String _formatDate(DateTime date) {
    return '${date.day} '
        '${_strings.monthNames[date.month - 1]} '
        '${date.year}';
  }
}
