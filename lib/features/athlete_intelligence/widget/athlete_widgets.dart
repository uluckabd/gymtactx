import 'package:flutter/material.dart';
import '../../../product/animation/app_page_transition.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/language/app_strings.dart';
import '../../../product/theme/app_card_decoration.dart';
import '../controller/athlete_controller.dart';
import '../model/athlete_assessment.dart';

const labels = AppStrings();
String kg(num? v) =>
    v == null ? labels.aiNone : labels.formatWeight(v, decimalPlaces: 1);
String percent(num? v) =>
    v == null ? labels.aiNone : labels.formatPercentage(v, decimalPlaces: 1);
String number(num? v) =>
    v == null ? labels.aiNone : labels.formatNumber(v, decimalPlaces: 1);
String date(DateTime? v) =>
    v == null ? labels.aiNone : labels.numericDate(v.toLocal());
void openPage(BuildContext context, Widget page) =>
    Navigator.of(context).push(AppPageTransition<void>(page: page));

class AnalysisLink extends StatelessWidget {
  const AnalysisLink(
    this.title,
    this.subtitle,
    this.icon,
    this.onTap, {
    super.key,
  });
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: Icon(icon, color: scheme.primary),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class AnalysisBlock extends StatelessWidget {
  const AnalysisBlock(this.title, this.children, {super.key});
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppCardDecoration.outlined(theme.colorScheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          for (final child in children)
            Padding(padding: const EdgeInsets.only(top: 10), child: child),
        ],
      ),
    );
  }
}

Widget stat(String label, Object? value) => Row(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Expanded(child: Text(label)),
    const SizedBox(width: 8),
    Flexible(
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          '${value ?? labels.aiNone}',
          textAlign: TextAlign.end,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
    ),
  ],
);

Widget retry(VoidCallback action) => Center(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(labels.aiError),
      OutlinedButton.icon(
        onPressed: action,
        icon: const Icon(Icons.refresh),
        label: Text(labels.coachDashboardRetry),
      ),
    ],
  ),
);

Widget pending<T>(
  Future<T> future,
  VoidCallback refresh,
  Widget Function(T) builder,
) => FutureBuilder<T>(
  future: future,
  builder: (context, snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const LinearProgressIndicator();
    }
    if (snapshot.hasError || !snapshot.hasData) return retry(refresh);
    return builder(snapshot.requireData);
  },
);

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen(this.controller, this.title, this.content, {super.key});
  final AthleteController controller;
  final String title;
  final List<Widget> Function(BuildContext, AthleteAssessment) content;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final c = controller;
      final report = c.report;
      return Scaffold(
        appBar: AppBar(
          title: Text(c.active ? title : labels.aiTitle),
          actions: [
            if (c.active)
              IconButton(
                tooltip: labels.coachDashboardRetry,
                onPressed: c.refresh,
                icon: const Icon(Icons.refresh),
              ),
          ],
        ),
        body: SafeArea(
          child: !c.active
              ? Center(child: Text(labels.aiClosed))
              : c.state == AnalysisState.failed
              ? retry(c.refresh)
              : report == null
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: c.refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                    children: [
                      if (c.coach)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(
                            labels.aiDemo,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      for (final item in content(context, report))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: FadeSlideAnimation(child: item),
                        ),
                    ],
                  ),
                ),
        ),
      );
    },
  );
}

Widget exercisePicker(
  AthleteController c,
  String id,
  ValueChanged<String> change,
) => DropdownButtonFormField<String>(
  key: ValueKey(id),
  value: c.exercises.containsKey(id) ? id : null,
  isExpanded: true,
  decoration: InputDecoration(labelText: labels.aiExercise),
  items: [
    for (final exercise in c.exercises.values)
      DropdownMenuItem(
        value: exercise.id,
        child: Text(exercise.name, overflow: TextOverflow.ellipsis),
      ),
  ],
  onChanged: (v) {
    if (v != null && v != id) change(v);
  },
);

Widget periods(
  int value,
  ValueChanged<int> change, {
  List<int> days = const [7, 30, 90, 0],
}) => Wrap(
  spacing: 6,
  children: [
    for (final d in days)
      ChoiceChip(
        label: Text(d == 0 ? labels.aiAll : labels.aiDays(d)),
        selected: value == d,
        showCheckmark: false,
        onSelected: (_) {
          if (value != d) change(d);
        },
      ),
  ],
);

class AnalysisBar extends StatelessWidget {
  const AnalysisBar(this.value, {super.key});
  final double? value;
  @override
  Widget build(BuildContext context) => value == null
      ? Text(labels.aiNone)
      : LinearProgressIndicator(
          minHeight: 9,
          borderRadius: BorderRadius.circular(8),
          value: (value! / 100).clamp(0, 1),
          backgroundColor: Theme.of(
            context,
          ).colorScheme.surfaceContainerHighest,
        );
}
