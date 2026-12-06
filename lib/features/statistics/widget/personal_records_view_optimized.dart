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

  final Map<MuscleGroup, List<PersonalRecord>> _recordsByGroup = {};
  final Map<(int, int), int> _monthlyRecordCounts = {};
  final ValueNotifier<MuscleGroup?> _selectedMuscleGroup =
      ValueNotifier<MuscleGroup?>(null);

  @override
  void initState() {
    super.initState();
    _records = List.unmodifiable(_mockData.personalRecords);
    for (final record in _records) {
      final group = record.exercise.muscleGroup;
      if (group != null) {
        (_recordsByGroup[group] ??= []).add(record);
      }
      if (record.previousWeight != null) {
        final month = (record.recordDate.year, record.recordDate.month);
        _monthlyRecordCounts.update(month, (count) => count + 1,
            ifAbsent: () => 1);
      }
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return ValueListenableBuilder<MuscleGroup?>(
      valueListenable: _selectedMuscleGroup,
      builder: (context, group, child) {
        return CustomScrollView(
          key: const PageStorageKey('personal_records_scroll'),
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(_padding, _padding, _padding, 0),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FadeSlideAnimation(child: _buildSummaryCard()),
                    SizedBox(height: _sectionSpacing),
                    FadeSlideAnimation(
                      delay: const Duration(milliseconds: 100),
                      child: ScaleTapAnimation(
                        pressedScale: 0.97,
                        child: _buildMuscleGroupFilter(group),
                      ),
                    ),
                    SizedBox(height: _sectionSpacing),
                    FadeSlideAnimation(
                      delay: const Duration(milliseconds: 200),
                      child: _buildRecordsTitle(),
                    ),
                    SizedBox(height: _itemSpacing),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(_padding, 0, _padding, 0),
              sliver: _buildRecordsList(group),
            ),
            SliverToBoxAdapter(child: SizedBox(height: _padding + 50)),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _selectedMuscleGroup.dispose();
    super.dispose();
  }

  int get _newRecordsThisMonth {
    final now = DateTime.now();
    return _monthlyRecordCounts[(now.year, now.month)] ?? 0;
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

  Widget _buildMuscleGroupFilter(MuscleGroup? group) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: _buildDecoration(),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<MuscleGroup?>(
          value: group,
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
    if (_selectedMuscleGroup.value == muscleGroup) return;
    _selectedMuscleGroup.value = muscleGroup;
  }

  // Kişisel rekor listesi

  Widget _buildRecordsTitle() {
    return Text(
      _strings.allTimeBest,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }

  Widget _buildRecordsList(MuscleGroup? group) {
    final records = group == null
        ? _records
        : _recordsByGroup[group] ?? const <PersonalRecord>[];

    if (records.isEmpty) {
      return SliverToBoxAdapter(child: _buildEmptyState());
    }

    final indices = Map<PersonalRecord, int>.identity();
    for (int index = 0; index < records.length; index++) {
      indices[records[index]] = index;
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final record = records[index];
          final int delayIndex = index > 3 ? 3 : index;

          return Padding(
            key: ObjectKey(record),
            padding: EdgeInsets.only(
              bottom: index == records.length - 1 ? 0 : _itemSpacing,
            ),
            child: FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * delayIndex,
              child: ScaleTapAnimation(
                pressedScale: 0.97,
                child: _PersonalRecordCard(
                  record: record,
                  onTap: () => widget.onRecordSelected(record.exercise),
                ),
              ),
            ),
          );
        },
        childCount: records.length,
        findChildIndexCallback: (key) {
          if (key is ObjectKey && key.value is PersonalRecord) {
            return indices[key.value as PersonalRecord];
          }
          return null;
        },
      ),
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
