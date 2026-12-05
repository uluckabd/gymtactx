import 'package:flutter/material.dart';
import 'package:gymtactx/features/statistics/widget/exercise_performance_view_optimized.dart';
import 'package:gymtactx/features/statistics/widget/personal_records_view_optimized.dart';

import '../../product/animation/app_animation_duration.dart';
import '../../product/animation/app_animation_curve.dart';
import '../../product/animation/fade_slide_animation.dart';
import '../../product/language/app_strings.dart';
import '../program/model/exercise.dart';
import 'widget/statistics_overview.dart';

class StatisticsPage extends StatefulWidget {
  const StatisticsPage({super.key});

  @override
  State<StatisticsPage> createState() => _StatisticsPageState();
}

class _StatisticsPageState extends State<StatisticsPage>
    with SingleTickerProviderStateMixin {
  final _strings = const AppStrings();

  final int _tabCount = 3;
  final double _tabHeight = 44;
  final double _padding = 16;

  late final TabController _tabController;

  final ValueNotifier<Exercise?> _selectedRecordExercise =
      ValueNotifier<Exercise?>(null);

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: _tabCount,
      vsync: this,
      animationDuration: AppAnimationDuration.pageTransition,
    );
  }

  @override
  void dispose() {
    _selectedRecordExercise.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(context), body: _buildBody());
  }

  AppBar _buildAppBar(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AppBar(
      leading: Icon(Icons.bolt, color: colorScheme.primary),
      title: Text(_strings.statistics),
      bottom: _buildTabBar(context),
    );
  }

  PreferredSize _buildTabBar(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return PreferredSize(
      preferredSize: Size.fromHeight(_tabHeight + 16),
      child: FadeSlideAnimation(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: _padding, vertical: 8),
          child: Container(
            height: _tabHeight,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colorScheme.outline),
            ),
            child: TabBar(
              controller: _tabController,
              dividerColor: Colors.transparent,
              indicatorSize: TabBarIndicatorSize.tab,
              indicatorAnimation: TabIndicatorAnimation.linear,
              indicator: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              labelColor: colorScheme.onPrimary,
              unselectedLabelColor: colorScheme.onSurfaceVariant,
              labelPadding: EdgeInsets.zero,
              labelStyle: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
              tabs: [
                Tab(text: _strings.overview),
                Tab(text: _strings.performance),
                Tab(text: _strings.records),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return SafeArea(
      child: TabBarView(
        controller: _tabController,
        children: [
          const StatisticsOverview(),

          ValueListenableBuilder<Exercise?>(
            valueListenable: _selectedRecordExercise,
            builder: (context, selectedExercise, child) {
              return ExercisePerformanceView(
                selectedExercise: selectedExercise,
                onExerciseChanged: _handleExerciseChanged,
              );
            },
          ),

          PersonalRecordsView(onRecordSelected: _handleRecordSelected),
        ],
      ),
    );
  }

  void _handleExerciseChanged(Exercise exercise) {
    if (_selectedRecordExercise.value == exercise) return;

    _selectedRecordExercise.value = exercise;
  }

  void _handleRecordSelected(Exercise exercise) {
    _handleExerciseChanged(exercise);

    _tabController.animateTo(
      1,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.pageTransition,
      curve: AppAnimationCurve.smooth,
    );
  }
}
