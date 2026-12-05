import 'package:flutter/material.dart';
import 'package:gymtactx/features/workout/controller/workout_controller_optimized.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';

import '../../../product/language/app_strings.dart';

import '../../../product/animation/app_animation_duration.dart';

class WorkoutProgressCard extends StatelessWidget {
  const WorkoutProgressCard({super.key, required this.controller});

  final WorkoutController controller;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _buildDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ProgressValueBuilder<String>(
            controller: controller,
            selector: () => controller.session.title,
            builder: (context, title) => _buildTitle(context),
          ),
          const SizedBox(height: 16),
          _buildStatistics(),
          const SizedBox(height: 16),
          _ProgressValueBuilder<double>(
            controller: controller,
            selector: () =>
                controller.session.progress.clamp(0.0, 1.0).toDouble(),
            builder: (context, progress) => _buildProgress(context),
          ),
        ],
      ),
    );
  }

  BoxDecoration _buildDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      color: colorScheme.onSurface.withValues(alpha: 0.055),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colorScheme.outline.withValues(alpha: 0.25)),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      controller.session.title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: _ProgressValueBuilder<String>(
            controller: controller,
            selector: () => _formattedDuration,
            builder: (context, duration) {
              return _ProgressStatistic(
                icon: Icons.timer_outlined,
                value: duration,
                title: _strings.duration,
                animateDigits: true,
              );
            },
          ),
        ),
        Expanded(
          child: _ProgressValueBuilder<String>(
            controller: controller,
            selector: () =>
                '${controller.session.completedSetCount}/'
                '${controller.session.totalSetCount}',
            builder: (context, sets) {
              return _ProgressStatistic(
                icon: Icons.layers_outlined,
                value: sets,
                title: _strings.set,
                animateDigits: true,
              );
            },
          ),
        ),
        Expanded(
          child: _ProgressValueBuilder<double>(
            controller: controller,
            selector: () => controller.session.totalVolume,
            builder: (context, volume) {
              return _ProgressStatistic(
                icon: Icons.monitor_weight_outlined,
                value:
                    '${_formatVolume(volume)} '
                    '${_strings.kilogram}',
                title: _strings.workoutVolume,
                numericValue: volume,
                valueFormatter: (value) =>
                    '${_formatVolume(value)} '
                    '${_strings.kilogram}',
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProgress(BuildContext context) {
    final theme = Theme.of(context);
    final session = controller.session;

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    final double progress = session.progress.clamp(0.0, 1.0).toDouble();

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: animationsDisabled ? progress : 0,
        end: progress,
      ),
      duration: animationsDisabled ? Duration.zero : AppAnimationDuration.slow,
      curve: AppAnimationCurve.entrance,
      builder: (context, value, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 6,
                color: theme.colorScheme.primary,
                backgroundColor: theme.colorScheme.onSurface.withValues(
                  alpha: 0.10,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${_strings.workoutProgress} · '
              '%${(value * 100).round()}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        );
      },
    );
  }

  String get _formattedDuration {
    final duration = controller.elapsedDuration;

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    final minuteText = minutes.toString().padLeft(2, '0');

    final secondText = seconds.toString().padLeft(2, '0');

    if (hours > 0) {
      return '$hours:$minuteText:$secondText';
    }

    return '$minuteText:$secondText';
  }

  String _formatVolume(double value) {
    if (value == value.truncateToDouble()) {
      return value.toStringAsFixed(0);
    }

    return value.toStringAsFixed(1);
  }
}

class _ProgressStatistic extends StatelessWidget {
  const _ProgressStatistic({
    required this.icon,
    required this.value,
    required this.title,
    this.animateDigits = false,
    this.numericValue,
    this.valueFormatter,
  });

  final IconData icon;
  final String value;
  final String title;

  final bool animateDigits;
  final double? numericValue;
  final String Function(double)? valueFormatter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, size: 24, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        FittedBox(fit: BoxFit.scaleDown, child: _buildAnimatedValue(context)),
        const SizedBox(height: 4),
        Text(
          title,
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAnimatedValue(BuildContext context) {
    final theme = Theme.of(context);

    final style = theme.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.bold,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    final number = numericValue;
    final formatter = valueFormatter;

    if (animationsDisabled) {
      return Text(value, style: style);
    }

    if (number != null && formatter != null) {
      return TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: number),
        duration: AppAnimationDuration.slow,
        curve: AppAnimationCurve.entrance,
        builder: (context, animatedValue, child) {
          return Text(formatter(animatedValue), style: style);
        },
      );
    }

    if (animateDigits) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(value.length, (index) {
          final character = value[index];

          return AnimatedSwitcher(
            duration: AppAnimationDuration.counter,
            switchInCurve: AppAnimationCurve.entrance,
            switchOutCurve: AppAnimationCurve.exit,
            transitionBuilder: (child, animation) {
              return ClipRect(
                child: FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.4),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
              );
            },
            child: Text(character, key: ValueKey(character), style: style),
          );
        }),
      );
    }

    return Text(value, style: style);
  }
}

class _ProgressValueBuilder<T> extends StatefulWidget {
  const _ProgressValueBuilder({
    required this.controller,
    required this.selector,
    required this.builder,
  });

  final WorkoutController controller;
  final T Function() selector;
  final Widget Function(BuildContext context, T value) builder;

  @override
  State<_ProgressValueBuilder<T>> createState() =>
      _ProgressValueBuilderState<T>();
}

class _ProgressValueBuilderState<T> extends State<_ProgressValueBuilder<T>> {
  late T _value;

  @override
  void initState() {
    super.initState();

    _value = widget.selector();
    widget.controller.addListener(_handleChange);
  }

  @override
  void didUpdateWidget(covariant _ProgressValueBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleChange);
      widget.controller.addListener(_handleChange);
    }

    _value = widget.selector();
  }

  void _handleChange() {
    if (!mounted) return;

    final newValue = widget.selector();

    if (_value == newValue) return;

    setState(() {
      _value = newValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(context, _value);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleChange);
    super.dispose();
  }
}
