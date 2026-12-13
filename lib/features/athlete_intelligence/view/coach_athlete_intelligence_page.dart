import 'package:flutter/material.dart';
import 'package:gymtactx/features/athlete_intelligence/controller/athlete_controller.dart';
import 'package:gymtactx/features/athlete_intelligence/data/coach_athlete_demo_repository.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_plateau_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/view/athlete_intelligence_page.dart';
import 'package:gymtactx/features/athlete_intelligence/widget/athlete_widgets.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/members/model/gym_member.dart';
import 'package:gymtactx/product/widgets/app_search_field.dart';

class CoachAnalysisLink extends StatelessWidget {
  const CoachAnalysisLink(this.gymId, this.coachId, {this.member, super.key});
  final String gymId, coachId;
  final GymMember? member;
  @override
  Widget build(BuildContext context) {
    final repo = CoachAthleteDemoRepository(AppSession.shared, gymId, coachId);
    if (!repo.active || (member != null && !repo.allows(member!))) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: AnalysisLink(
        labels.aiTitle,
        labels.aiDemo,
        Icons.insights,
        () => openPage(
          context,
          member == null
              ? CoachAthleteIntelligencePage(repo)
              : CoachAthleteDetailPage(repo, member!),
        ),
      ),
    );
  }
}

class CoachAthleteDetailPage extends StatelessWidget {
  const CoachAthleteDetailPage(this.repository, this.member, {super.key});
  final CoachAthleteRepository repository;
  final GymMember member;
  @override
  Widget build(BuildContext context) {
    if (!repository.allows(member)) {
      return Scaffold(body: Center(child: Text(labels.aiClosed)));
    }
    return _Detail(repository, member, key: ValueKey((repository, member.id)));
  }
}

class _Detail extends StatefulWidget {
  const _Detail(this.repository, this.member, {super.key});
  final CoachAthleteRepository repository;
  final GymMember member;
  @override
  State<_Detail> createState() => _DetailState();
}

class _DetailState extends State<_Detail> {
  late final controller = widget.repository.open(widget.member);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      AthleteOverview(controller, widget.member.fullName);
}

class CoachAthleteIntelligencePage extends StatefulWidget {
  const CoachAthleteIntelligencePage(this.repository, {super.key});
  final CoachAthleteRepository repository;
  @override
  State<CoachAthleteIntelligencePage> createState() => _CoachPanelState();
}

class _CoachPanelState extends State<CoachAthleteIntelligencePage> {
  final search = TextEditingController();
  final selection = ValueNotifier((0, false, ''));
  late Map<GymMember, AthleteController> members;
  void load() {
    members = {
      for (final member in widget.repository.members)
        member: widget.repository.open(member),
    };
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(CoachAthleteIntelligencePage old) {
    super.didUpdateWidget(old);
    if (old.repository != widget.repository) {
      for (final c in members.values) {
        c.dispose();
      }
      load();
    }
  }

  @override
  void dispose() {
    for (final c in members.values) {
      c.dispose();
    }
    search.dispose();
    selection.dispose();
    super.dispose();
  }

  Set<int> flags(AthleteController c) {
    final report = c.report!;
    final results = report.plateaus.byExercise.values;
    return {
      0,
      if (results.any((x) => x.status != PlateauStatus.insufficientData)) 1,
      if (results.any((x) => x.status == PlateauStatus.improving)) 2,
      if (results.any((x) => x.status == PlateauStatus.declining)) 3,
      if (results.any((x) => x.status == PlateauStatus.possiblePlateau)) 4,
      if ((report.adherence.weekly.attendanceChangePoints ?? 0) < 0) 5,
      if (results.isEmpty ||
          results.every((x) => x.status == PlateauStatus.insufficientData))
        6,
    };
  }

  int rank(Set<int> flags) => flags.contains(3)
      ? 0
      : flags.contains(4)
      ? 1
      : flags.contains(5)
      ? 2
      : 3;
  void query(String v) => selection.value = (
    selection.value.$1,
    selection.value.$2,
    v.trim().toLowerCase(),
  );
  @override
  Widget build(BuildContext context) {
    final repo = widget.repository;
    final names = [
      labels.filterAll,
      labels.aiAnalyzable,
      labels.aiStatuses[0],
      labels.aiStatuses[3],
      labels.aiStatuses[2],
      labels.aiDecline,
      labels.aiStatuses[4],
    ];
    return Scaffold(
      appBar: AppBar(title: Text(labels.aiCoach)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([
            repo.session,
            ...members.values,
            selection,
          ]),
          builder: (context, _) {
            if (!repo.active) return Center(child: Text(labels.aiClosed));
            if (members.values.any((c) => c.state == AnalysisState.failed)) {
              return retry(() {
                for (final c in members.values) {
                  c.refresh();
                }
              });
            }
            if (members.values.any((c) => c.report == null)) {
              return const Center(child: CircularProgressIndicator());
            }
            final (filter, alphabetic, term) = selection.value;
            final data = {
              for (final e in members.entries) e.key: flags(e.value),
            };
            final shown =
                members.keys
                    .where(
                      (m) =>
                          m.fullName.toLowerCase().contains(term) &&
                          data[m]!.contains(filter),
                    )
                    .toList()
                  ..sort(
                    (a, b) => alphabetic
                        ? a.fullName.compareTo(b.fullName)
                        : rank(data[a]!).compareTo(rank(data[b]!)),
                  );
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  labels.aiDemo,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(labels.aiCoachInfo),
                const SizedBox(height: 12),
                AppSearchField(
                  controller: search,
                  hintText: labels.aiSearch,
                  onChanged: query,
                  onSubmitted: query,
                  onClear: () {
                    search.clear();
                    query('');
                  },
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < names.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(
                              '${names[i]} · ${data.values.where((v) => v.contains(i)).length}',
                            ),
                            selected: i == filter,
                            onSelected: (_) =>
                                selection.value = (i, alphabetic, term),
                          ),
                        ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () =>
                      selection.value = (filter, !alphabetic, term),
                  icon: const Icon(Icons.sort),
                  label: Text(alphabetic ? labels.aiName : labels.aiPriority),
                ),
                if (shown.isEmpty) Text(labels.aiNoMember),
                for (final m in shown)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AnalysisLink(
                      m.fullName,
                      [
                        for (final i in data[m]!)
                          if (i > 1) names[i],
                        if (data[m]!.length == 2 && data[m]!.contains(1))
                          labels.aiStatuses[1],
                        kg(
                          members[m]!
                              .report!
                              .strength
                              .values
                              .firstOrNull
                              ?.currentStrengthKg,
                        ),
                        percent(
                          members[m]!
                              .report!
                              .adherence
                              .weekly
                              .current
                              .attendancePercent,
                        ),
                      ].join(' · '),
                      rank(data[m]!) < 3
                          ? Icons.flag_outlined
                          : Icons.person_outline,
                      () => openPage(
                        context,
                        CoachAthleteDetailPage(repo, m, key: ValueKey(m.id)),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
