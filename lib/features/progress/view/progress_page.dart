import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../model/body_measurement.dart';
import '../widget/measurement_bottom_sheet.dart';

enum _ChartPeriod { threeMonths, sixMonths, all }

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage>
    with SingleTickerProviderStateMixin {
  final _strings = const AppStrings();

  final Map<MeasurementType, ValueNotifier<List<BodyMeasurement>>>
  _measurementsByType = {
    for (final type in MeasurementType.values)
      type: ValueNotifier<List<BodyMeasurement>>(const <BodyMeasurement>[]),
  };

  late final TabController _tabController;
  bool _isMeasurementSheetOpen = false;

  final double _buttonHeight = 52;
  final double _horizontalPadding = 24;
  final double _verticalPadding = 12;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: MeasurementType.values.length,
      vsync: this,
      initialIndex: MeasurementType.weight.index,
      animationDuration: AppAnimationDuration.pageTransition,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildAddButton(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(title: Text(_strings.progressTitle), bottom: _buildTabBar());
  }

  TabBar _buildTabBar() {
    return TabBar(
      controller: _tabController,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      tabs: MeasurementType.values.map((type) {
        return Tab(text: type.title);
      }).toList(),
    );
  }

  Widget _buildBody() {
    return TabBarView(
      controller: _tabController,
      children: MeasurementType.values.map((type) {
        return ValueListenableBuilder<List<BodyMeasurement>>(
          key: ValueKey(type),
          valueListenable: _measurementsByType[type]!,
          builder: (context, measurements, child) =>
              _MeasurementView(type: type, measurements: measurements),
        );
      }).toList(),
    );
  }

  Widget _buildAddButton() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _horizontalPadding,
          vertical: _verticalPadding,
        ),
        child: SizedBox(
          height: _buttonHeight,
          child: ScaleTapAnimation(
            pressedScale: 0.96,
            child: ElevatedButton.icon(
              onPressed: _handleAddMeasurement,
              icon: const Icon(Icons.add),
              label: Text(_strings.addMeasurement),
            ),
          ),
        ),
      ),
    );
  }

  List<BodyMeasurement> _getMeasurements(MeasurementType type) {
    return _measurementsByType[type]!.value;
  }

  Future<void> _handleAddMeasurement() async {
    if (!mounted || _isMeasurementSheetOpen) return;

    _isMeasurementSheetOpen = true;

    try {
      final MeasurementType currentType =
          MeasurementType.values[_tabController.index];

      final BodyMeasurement? measurement =
          await showModalBottomSheet<BodyMeasurement>(
            context: context,
            isScrollControlled: true,
            showDragHandle: true,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
            builder: (context) {
              return MeasurementBottomSheet(initialType: currentType);
            },
          );

      if (!mounted || measurement == null) return;

      _saveMeasurement(measurement);

      _tabController.animateTo(
        measurement.type.index,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppAnimationDuration.pageTransition,
        curve: AppAnimationCurve.smooth,
      );
    } finally {
      _isMeasurementSheetOpen = false;
    }
  }

  void _saveMeasurement(BodyMeasurement measurement) {
    final measurements = List<BodyMeasurement>.of(
      _getMeasurements(measurement.type),
    );
    measurements.removeWhere(
      (item) => DateUtils.isSameDay(item.date, measurement.date),
    );
    measurements.add(measurement);
    measurements.sort((first, second) => first.date.compareTo(second.date));

    _measurementsByType[measurement.type]!.value =
        List<BodyMeasurement>.unmodifiable(measurements);
  }

  @override
  void dispose() {
    _tabController.dispose();
    for (final notifier in _measurementsByType.values) {
      notifier.dispose();
    }
    super.dispose();
  }
}

// Her ölçüm türü için kullanılan ortak sayfa

class _MeasurementView extends StatefulWidget {
  const _MeasurementView({required this.type, required this.measurements});

  final MeasurementType type;
  final List<BodyMeasurement> measurements;

  @override
  State<_MeasurementView> createState() => _MeasurementViewState();
}

class _MeasurementViewState extends State<_MeasurementView>
    with AutomaticKeepAliveClientMixin {
  final _strings = const AppStrings();

  final double _horizontalPadding = 24;
  final double _verticalPadding = 20;
  final double _sectionSpacing = 24;
  final double _itemSpacing = 12;

  final ValueNotifier<_ChartPeriod> _selectedPeriod =
      ValueNotifier<_ChartPeriod>(_ChartPeriod.all);
  final Map<_ChartPeriod, List<BodyMeasurement>> _periodCache = {};
  DateTime? _periodCacheDate;
  late List<_MonthlyChange> _monthlyChanges;
  late Map<Key, int> _monthlyIndices;
  late Map<Key, int> _historyIndices;

  @override
  void initState() {
    super.initState();
    _prepareLists();
  }

  @override
  void didUpdateWidget(covariant _MeasurementView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.measurements, widget.measurements)) {
      _prepareLists();
    }
  }

  @override
  void dispose() {
    _selectedPeriod.dispose();
    super.dispose();
  }

  void _prepareLists() {
    _periodCache.clear();
    _monthlyChanges = _calculateMonthlyChanges();
    _monthlyIndices = {
      for (int index = 0; index < _monthlyChanges.length; index++)
        _monthKey(_monthlyChanges[index]): index,
    };
    final measurements = widget.measurements;
    _historyIndices = {
      for (int index = 0; index < measurements.length; index++)
        ValueKey(DateUtils.dateOnly(measurements[index].date)):
            measurements.length - 1 - index,
    };
  }

  Key _monthKey(_MonthlyChange item) =>
      ValueKey(DateTime(item.current.date.year, item.current.date.month));

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.normal,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.center,
          children: [
            for (final child in previousChildren)
              IgnorePointer(child: ExcludeSemantics(child: child)),
            if (currentChild != null) currentChild,
          ],
        );
      },
      child: widget.measurements.isEmpty
          ? KeyedSubtree(
              key: const ValueKey('empty'),
              child: _buildEmptyState(),
            )
          : KeyedSubtree(
              key: const ValueKey('content'),
              child: _buildContent(),
            ),
    );
  }

  Widget _buildContent() {
    return CustomScrollView(
      key: PageStorageKey(widget.type),
      slivers: [
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            _horizontalPadding,
            _verticalPadding,
            _horizontalPadding,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeSlideAnimation(child: _buildCurrentMeasurement()),
                SizedBox(height: _sectionSpacing),
                FadeSlideAnimation(
                  delay: AppAnimationDuration.staggerInterval,
                  child: _buildChartCard(),
                ),
                SizedBox(height: _sectionSpacing),
                FadeSlideAnimation(
                  delay: AppAnimationDuration.staggerInterval * 2,
                  child: _buildSummary(),
                ),
                SizedBox(height: _sectionSpacing),
              ],
            ),
          ),
        ),
        if (_monthlyChanges.isNotEmpty) ...[
          _buildSliverTitle(_strings.monthlyChange, 3),
          _buildMonthlyChanges(),
        ],
        SliverToBoxAdapter(child: SizedBox(height: _sectionSpacing)),
        _buildSliverTitle(_strings.measurementHistory, 4),
        _buildMeasurementHistory(),
        SliverToBoxAdapter(child: SizedBox(height: _verticalPadding)),
      ],
    );
  }

  Widget _buildSliverTitle(String title, int delayIndex) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(
        _horizontalPadding,
        0,
        _horizontalPadding,
        _itemSpacing,
      ),
      sliver: SliverToBoxAdapter(
        child: FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval * delayIndex,
          child: _buildSectionTitle(title),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(_horizontalPadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.65, end: 1),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppAnimationDuration.slow,
              curve: AppAnimationCurve.softBounce,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Icon(
                Icons.show_chart,
                size: 64,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            SizedBox(height: _itemSpacing),
            Text(
              _strings.noMeasurement,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: _itemSpacing),
            Text(
              _strings.noMeasurementDescription,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentMeasurement() {
    final BodyMeasurement first = widget.measurements.first;

    final BodyMeasurement last = widget.measurements.last;

    final double change = last.value - first.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.currentMeasurement,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        SizedBox(height: _itemSpacing),
        Row(
          children: [
            Expanded(
              child: _AnimatedMeasurementValue(
                value: last.value,
                formatter: _formatMeasurement,
                style: Theme.of(context).textTheme.headlineLarge,
              ),
            ),
            _buildTotalChange(change),
          ],
        ),
      ],
    );
  }

  Widget _buildTotalChange(double change) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(_itemSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                AnimatedSwitcher(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : AppAnimationDuration.counter,
                  child: Icon(
                    _getChangeIcon(change),
                    key: ValueKey(_getChangeIcon(change)),
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 6),
                _AnimatedMeasurementValue(
                  value: change,
                  formatter: _formatChange,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            Text(
              _strings.totalChange,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  // Grafik işlemleri

  Widget _buildChartCard() {
    return ValueListenableBuilder<_ChartPeriod>(
      valueListenable: _selectedPeriod,
      builder: (context, period, child) => _buildPeriodChartCard(period),
    );
  }

  Widget _buildPeriodChartCard(_ChartPeriod period) {
    final measurements = _getFilteredMeasurements(period);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(_itemSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _strings.progressChart,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: _itemSpacing),
            _buildPeriodSelector(period),
            SizedBox(height: _sectionSpacing),
            AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppAnimationDuration.normal,
              child: _buildChartContent(measurements),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartContent(List<BodyMeasurement> measurements) {
    if (measurements.length < 2) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text(
            _strings.insufficientMeasurements,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return _MeasurementChart(measurements: measurements);
  }

  Widget _buildPeriodSelector(_ChartPeriod selectedPeriod) {
    return Row(
      children: _ChartPeriod.values.map((period) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: ScaleTapAnimation(
              pressedScale: 0.94,
              child: ChoiceChip(
                label: Center(child: Text(_getPeriodTitle(period))),
                selected: selectedPeriod == period,
                showCheckmark: false,
                selectedColor: Theme.of(context).colorScheme.primary,
                labelStyle: TextStyle(
                  color: _getPeriodTextColor(period, selectedPeriod),
                ),
                onSelected: (selected) {
                  if (selected) {
                    _handlePeriodChanged(period);
                  }
                },
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _getPeriodTextColor(_ChartPeriod period, _ChartPeriod selectedPeriod) {
    final colorScheme = Theme.of(context).colorScheme;

    if (selectedPeriod == period) {
      return colorScheme.onPrimary;
    } else {
      return colorScheme.onSurface;
    }
  }

  String _getPeriodTitle(_ChartPeriod period) {
    switch (period) {
      case _ChartPeriod.threeMonths:
        return _strings.threeMonths;

      case _ChartPeriod.sixMonths:
        return _strings.sixMonths;

      case _ChartPeriod.all:
        return _strings.allMeasurements;
    }
  }

  void _handlePeriodChanged(_ChartPeriod period) {
    if (_selectedPeriod.value == period) return;
    _selectedPeriod.value = period;
  }

  List<BodyMeasurement> _getFilteredMeasurements(_ChartPeriod period) {
    if (period == _ChartPeriod.all) return widget.measurements;

    final now = DateUtils.dateOnly(DateTime.now());
    if (_periodCacheDate != now) {
      _periodCache.clear();
      _periodCacheDate = now;
    }
    return _periodCache.putIfAbsent(period, () => _filterByPeriod(period, now));
  }

  List<BodyMeasurement> _filterByPeriod(_ChartPeriod period, DateTime now) {
    final int monthCount = period == _ChartPeriod.threeMonths ? 3 : 6;

    final DateTime targetMonth = DateTime(now.year, now.month - monthCount, 1);

    final int lastDayOfMonth = DateTime(
      targetMonth.year,
      targetMonth.month + 1,
      0,
    ).day;

    final DateTime startDate = DateTime(
      targetMonth.year,
      targetMonth.month,
      math.min(now.day, lastDayOfMonth),
    );

    return widget.measurements.where((measurement) {
      return !measurement.date.isBefore(startDate);
    }).toList();
  }

  // İlk ve son ölçüm

  Widget _buildSummary() {
    return Row(
      children: [
        Expanded(
          child: _MeasurementSummaryCard(
            title: _strings.firstMeasurement,
            value: widget.measurements.first.value,
            formatter: _formatMeasurement,
          ),
        ),
        SizedBox(width: _itemSpacing),
        Expanded(
          child: _MeasurementSummaryCard(
            title: _strings.lastMeasurement,
            value: widget.measurements.last.value,
            formatter: _formatMeasurement,
          ),
        ),
      ],
    );
  }

  // Aylık değişim işlemleri

  Widget _buildMonthlyChanges() {
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final item = _monthlyChanges[index];
            return FadeSlideAnimation(
              key: _monthKey(item),
              delay:
                  AppAnimationDuration.staggerInterval *
                  (index > 3 ? 3 : index),
              child: _buildMonthlyChangeItem(item),
            );
          },
          childCount: _monthlyChanges.length,
          findChildIndexCallback: (key) => _monthlyIndices[key],
        ),
      ),
    );
  }

  List<_MonthlyChange> _calculateMonthlyChanges() {
    final Map<DateTime, BodyMeasurement> monthlyData = {};

    for (final measurement in widget.measurements) {
      final DateTime month = DateTime(
        measurement.date.year,
        measurement.date.month,
      );

      monthlyData[month] = measurement;
    }

    final List<BodyMeasurement> measurements = monthlyData.values.toList();

    final List<_MonthlyChange> changes = [];

    for (int index = 1; index < measurements.length; index++) {
      final BodyMeasurement previous = measurements[index - 1];

      final BodyMeasurement current = measurements[index];

      changes.add(_MonthlyChange(previous: previous, current: current));
    }

    return changes.reversed.toList();
  }

  Widget _buildMonthlyChangeItem(_MonthlyChange item) {
    final double change = item.current.value - item.previous.value;

    return Card(
      margin: EdgeInsets.only(bottom: _itemSpacing),
      child: ListTile(
        leading: Icon(
          _getChangeIcon(change),
          color: Theme.of(context).colorScheme.primary,
        ),
        title: Text(
          '${_formatMonth(item.previous.date)}'
          ' - ${_formatMonth(item.current.date)}',
        ),
        subtitle: Text(
          '${_formatMeasurement(item.previous.value)}'
          ' → ${_formatMeasurement(item.current.value)}',
        ),
        trailing: Text(
          _formatChange(change),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }

  // Ölçüm geçmişi

  Widget _buildMeasurementHistory() {
    final measurements = widget.measurements;
    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final measurement = measurements[measurements.length - 1 - index];
            return FadeSlideAnimation(
              key: ValueKey(DateUtils.dateOnly(measurement.date)),
              delay:
                  AppAnimationDuration.staggerInterval *
                  (index > 3 ? 3 : index),
              child: _buildHistoryItem(measurement),
            );
          },
          childCount: measurements.length,
          findChildIndexCallback: (key) => _historyIndices[key],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(BodyMeasurement measurement) {
    return Card(
      margin: EdgeInsets.only(bottom: _itemSpacing),
      child: ListTile(
        leading: const Icon(Icons.calendar_today_outlined),
        title: Text(_formatDate(measurement.date)),
        trailing: Text(
          _formatMeasurement(measurement.value),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }

  // Yardımcı methodlar

  Widget _buildSectionTitle(String title) {
    return Text(title, style: Theme.of(context).textTheme.titleLarge);
  }

  IconData _getChangeIcon(double change) {
    if (change > 0) {
      return Icons.trending_up;
    } else if (change < 0) {
      return Icons.trending_down;
    } else {
      return Icons.remove;
    }
  }

  String _formatMeasurement(double value) {
    return '${value.toStringAsFixed(1)} ${widget.type.unit}';
  }

  String _formatChange(double value) {
    if (value > 0) {
      return '+${_formatMeasurement(value)}';
    }

    return _formatMeasurement(value);
  }

  String _formatMonth(DateTime date) {
    return '${_strings.monthNames[date.month - 1]} '
        '${date.year}';
  }

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');

    final String month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }
}

// Grafik widget'ımız

class _MeasurementChart extends StatefulWidget {
  const _MeasurementChart({required this.measurements});

  final List<BodyMeasurement> measurements;

  @override
  State<_MeasurementChart> createState() => _MeasurementChartState();
}

class _MeasurementChartState extends State<_MeasurementChart> {
  final double _chartHeight = 230;
  final double _lineWidth = 3;
  final double _areaOpacity = 0.15;

  List<BodyMeasurement> get measurements => widget.measurements;
  late List<FlSpot> _spots;
  late double _minY;
  late double _maxY;

  LineChartData? _cachedChartData;

  @override
  void initState() {
    super.initState();
    _prepareChartData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cachedChartData = null;
  }

  @override
  void didUpdateWidget(covariant _MeasurementChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.measurements, measurements)) {
      _prepareChartData();
      _cachedChartData = null;
    }
  }

  void _prepareChartData() {
    final firstDate = measurements.first.date;
    double minValue = measurements.first.value;
    double maxValue = minValue;
    _spots = [
      for (final measurement in measurements)
        FlSpot(
          _daysBetween(firstDate, measurement.date).toDouble(),
          measurement.value,
        ),
    ];
    for (final spot in _spots) {
      minValue = math.min(minValue, spot.y);
      maxValue = math.max(maxValue, spot.y);
    }
    final padding = math.max((maxValue - minValue) * 0.20, 1.0);
    _minY = math.max(0.0, minValue - padding);
    _maxY = maxValue + padding;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _chartHeight,
      child: LineChart(
        _cachedChartData ??= _buildChartData(context),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppAnimationDuration.chart,
        curve: AppAnimationCurve.smooth,
      ),
    );
  }

  LineChartData _buildChartData(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return LineChartData(
      minX: 0,
      maxX: _spots.last.x,
      minY: _minY,
      maxY: _maxY,
      gridData: _buildGridData(context),
      titlesData: _buildTitlesData(context),
      borderData: FlBorderData(show: false),
      lineTouchData: _buildTouchData(),
      lineBarsData: [
        LineChartBarData(
          spots: _spots,
          isCurved: false,
          color: primaryColor,
          barWidth: _lineWidth,
          isStrokeCapRound: true,
          dotData: const FlDotData(show: true),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                primaryColor.withValues(alpha: _areaOpacity),
                primaryColor.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ],
    );
  }

  int _daysBetween(DateTime first, DateTime last) {
    final DateTime start = DateTime.utc(first.year, first.month, first.day);

    final DateTime end = DateTime.utc(last.year, last.month, last.day);

    return end.difference(start).inDays;
  }

  FlGridData _buildGridData(BuildContext context) {
    final gridLine = FlLine(
      color: Theme.of(context).colorScheme.outlineVariant,
      strokeWidth: 0.7,
      dashArray: const [4, 4],
    );

    return FlGridData(
      show: true,
      drawVerticalLine: false,
      getDrawingHorizontalLine: (_) => gridLine,
    );
  }

  FlTitlesData _buildTitlesData(BuildContext context) {
    final double interval = math.max(1.0, (_spots.last.x / 4).ceilToDouble());

    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 44,
          getTitlesWidget: (value, meta) {
            return _buildLeftTitle(context, value);
          },
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 36,
          interval: interval,
          getTitlesWidget: (value, meta) {
            return _buildBottomTitle(context, value);
          },
        ),
      ),
    );
  }

  Widget _buildLeftTitle(BuildContext context, double value) {
    return Text(
      value.toStringAsFixed(1),
      style: Theme.of(context).textTheme.bodySmall,
    );
  }

  Widget _buildBottomTitle(BuildContext context, double value) {
    final DateTime first = measurements.first.date;

    final DateTime date = DateTime(
      first.year,
      first.month,
      first.day + value.round(),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        '${date.day}.${date.month}',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }

  LineTouchData _buildTouchData() {
    return LineTouchData(
      enabled: true,
      touchTooltipData: LineTouchTooltipData(
        getTooltipItems: (spots) {
          return spots.map((spot) {
            return LineTooltipItem(
              '${spot.y.toStringAsFixed(1)} '
              '${measurements.first.type.unit}',
              const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            );
          }).toList();
        },
      ),
    );
  }
}

// İlk ve son ölçüm kartlarımız

class _MeasurementSummaryCard extends StatelessWidget {
  const _MeasurementSummaryCard({
    required this.title,
    required this.value,
    required this.formatter,
  });

  final String title;
  final double value;
  final String Function(double) formatter;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            _AnimatedMeasurementValue(
              value: value,
              formatter: formatter,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
      ),
    );
  }
}

// Ölçüm değerleri için ortak geçiş animasyonu.
class _AnimatedMeasurementValue extends StatelessWidget {
  const _AnimatedMeasurementValue({
    required this.value,
    required this.formatter,
    this.style,
  });

  final double value;
  final String Function(double) formatter;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text(formatter(value), style: style);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: value, end: value),
      duration: AppAnimationDuration.progress,
      curve: AppAnimationCurve.entrance,
      builder: (context, animatedValue, child) {
        return Text(formatter(animatedValue), style: style);
      },
    );
  }
}

// Aylık karşılaştırma verisi

class _MonthlyChange {
  const _MonthlyChange({required this.previous, required this.current});

  final BodyMeasurement previous;
  final BodyMeasurement current;
}
