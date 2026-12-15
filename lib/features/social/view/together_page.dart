part of 'social_hub_page.dart';

extension _Together on _Hub {
  Widget _together() => ListenableBuilder(listenable: together, builder: (c, _) {
    if (together.loading && together.events.isEmpty) return _spinner;
    if (together.error != null && together.events.isEmpty) return _retry(together.refresh);
    if (widget.compact) {
      final slots = together.calendar.toList();
      if (slots.isEmpty) return widget.fallback ?? const SizedBox.shrink();
      return Column(children: [
        for (final slot in slots) Card(child: ListTile(
          leading: const Icon(Icons.groups_rounded),
          title: Text(slot.workout.title), subtitle: Text(_date(c, slot.workout.date)),
          onTap: () => openSocial(c, SocialArea.together, null, widget.day))),
      ]);
    }
    final pending = together.invitations.toList();
    final upcoming = together.events.where((e) => e.activeFor(uid) &&
        (e.plan.end.isAfter(DateTime.now()) || e.status == TogetherStatus.started));
    return _list([
      FilledButton.icon(onPressed: () => _plan(false),
          icon: const Icon(Icons.add), label: Text(_s.sxplan)),
      TextButton.icon(icon: const Icon(Icons.calendar_month),
        label: Text(_s.sxpickDate), onPressed: () async {
          final now = DateTime.now();
          final day = await showDatePicker(context: c, initialDate: widget.day ?? now,
              firstDate: DateTime(now.year - 10), lastDate: DateTime(now.year + 10));
          if (c.mounted && current && day != null) {
            await openSocial(c, SocialArea.together, null, day);
          }
        }),
      if (together.loading) const LinearProgressIndicator(),
      _heading(c, _s.sxincoming),
      if (pending.isEmpty) _empty(_s.sxnoInvites),
      ...pending.map(_event),
      _heading(c, _s.sxupcoming),
      if (upcoming.isEmpty) _empty(_s.sxnoPlan),
      ...upcoming.map(_event),
      for (final e in together.events)
        if (e.status == TogetherStatus.completed || e.status == TogetherStatus.cancelled)
          _event(e),
    ]);
  });

  Widget _group(BuildContext c, Iterable<String> people) => Wrap(spacing: 4,
    crossAxisAlignment: WrapCrossAlignment.center, children: [
      for (final id in people.take(5)) _avatar(c, id, size: 42),
      if (people.length > 5) Text('+${people.length - 5}'),
    ]);

  Widget _event(TogetherEvent e) {
    final owner = e.owner == uid;
    final planned = e.status == TogetherStatus.planned;
    final started = e.status == TogetherStatus.started;
    final mine = e.participants[uid];
    final active = mine == Attendance.accepted;
    final now = DateTime.now();
    final plan = e.plan;
    final members = e.participants.entries.where((p) =>
        p.value == Attendance.completed || p.value == Attendance.accepted);
    final workouts = session.workoutHistory.sessions.where((s) =>
        s.startedAt != null && !s.startedAt!.isBefore(plan.start) &&
        s.startedAt!.isBefore(plan.end) && s.completedSetCount > 0);
    Future<void> act(TogetherAction action) async {
      await run(() async {
        final result = await together.apply(e, action);
        if (result == null) {
          final failure = together.error;
          await together.refresh();
          throw failure ?? TogetherFailure.conflict;
        }
        if (mounted && current) _toast(context, _warning(together.warnings));
      });
    }
    return _box(context, [
      Text(_s.sxeventState.split('|')[e.status.index]),
      _heading(context, plan.title),
      Text('${_date(context, plan.start)} · ${plan.estimatedDuration.inMinutes} ${_s.sxmins}'),
      if (plan.weekly) Text(_s.sxweekly),
      if (plan.description case final text?) Text(text),
      const SizedBox(height: 10),
      _group(context, members.map((p) => p.key)),
      ExpansionTile(tilePadding: EdgeInsets.zero,
        title: Text('${_s.sxparticipants} · ${members.length}/${plan.capacity}'),
        children: [
          for (final p in e.participants.entries)
            ListTile(title: Text(name(p.key)), subtitle: Text(
              _s.sxattendance.split('|')[p.value.index])),
        ]),
      Wrap(spacing: 6, children: [
        if (mine == Attendance.pending && planned) ...[
          FilledButton(onPressed: () => act(const RespondTogether(Attendance.accepted)),
            child: Text(_s.sxaccept)),
          TextButton(onPressed: () => act(const RespondTogether(Attendance.declined)),
            child: Text(_s.sxreject)),
        ],
        if (owner && planned) ...[
          TextButton(onPressed: () => _plan(false, edit: e), child: Text(_s.sxedit)),
          if (now.isBefore(plan.start) && friends.any((id) => !e.participants.containsKey(id)))
            TextButton(onPressed: () => _sheet<void>(context, (c) =>
              Column(children: [for (final id in friends)
                if (!e.participants.containsKey(id)) ListTile(title: Text(name(id)),
                  onTap: () { Navigator.pop(c); act(InviteFriend(id)); })])),
                child: Text(_s.sxinvite)),
          if (!now.isBefore(plan.start) && now.isBefore(plan.end))
            FilledButton(onPressed: () => act(const StartTogether()), child: Text(_s.sxstart)),
        ],
        if (started && active) TextButton(onPressed: () =>
          _sheet<void>(context, (c) => Column(children: [
            if (workouts.isEmpty) _empty(_s.sxunverified),
            for (final s in workouts) ListTile(title: Text(s.title),
              subtitle: Text(_date(c, s.startedAt!)), onTap: () {
                Navigator.pop(c); act(LinkWorkout(s.id));
              }),
          ])), child: Text(_s.sxlink)),
        if (owner && started)
          FilledButton(onPressed: () => act(const FinishTogether()), child: Text(_s.sxfinish)),
        if (!owner && active && (planned || started))
          TextButton(onPressed: () => act(const RespondTogether(Attendance.left)),
              child: Text(_s.sxleave)),
        if (owner && (planned || started) && !e.participants.containsValue(Attendance.completed))
          for (final series in [false, if (plan.weekly) true])
            TextButton(onPressed: () async {
              if (await _confirm(context, series ? _s.sxseries : _s.sxcancel)) {
                await act(CancelTogether(series: series));
              }
            }, child: Text(series ? _s.sxseries : _s.sxcancel)),
        if (e.status == TogetherStatus.completed && together.completedTeamWorkout(e.id) != null)
          TextButton(onPressed: () => openSocial(context, SocialArea.story,
              (kind: StoryKind.teamWorkout, id: e.id, recordId: null)), child: Text(_s.sxdesign)),
      ]),
    ]);
  }

  String _warning(Set<PlanWarning> warnings) => warnings.isEmpty ? _s.sxsaved :
      warnings.map((w) => _s.sxwarnings.split('|')[w.index]).join(' ');

  Future<void> _plan(bool vs, {TogetherEvent? edit}) async {
    final choices = <String, String>{};
    final ready = await run(() async {
      if (edit == null) {
        if (vs) {
          for (final p in await social.service.search('')) {
            if (!current) return;
            if (await battle.service.canInvite(p.userId)) choices[p.userId] = p.displayName;
          }
        } else {
          for (final id in friends) {
            choices[id] = name(id);
          }
        }
      }
    });
    if (!ready || !mounted || !current) return;
    await _sheet<void>(context, (c) => _Planner(
      hub: this, vs: vs, edit: edit, choices: choices));
  }
}

class _Planner extends StatefulWidget {
  const _Planner({required this.hub, required this.vs, required this.choices, this.edit});
  final _Hub hub;
  final bool vs;
  final TogetherEvent? edit;
  final Map<String, String> choices;
  @override
  State<_Planner> createState() => _PlannerState();
}

class _PlannerState extends State<_Planner> {
  final selected = <String>{};
  late DateTime start = widget.edit?.plan.start ?? DateTime.now().add(const Duration(hours: 1));
  late int minutes = widget.edit?.plan.estimatedDuration.inMinutes ?? 60;
  String title = '', note = '';
  int target = 1;
  bool weekly = false, sharing = false, saving = false;
  ExerciseCategory category = ExerciseCategory.strength;
  BattleKind kind = BattleKind.weekly;
  String? error;
  _Hub get hub => widget.hub;
  bool get vs => widget.vs;

  Future<void> _save() async {
    if (saving || !hub.current) return;
    setState(() { saving = true; error = null; });
    try {
      if (vs) {
        final bingo = kind == BattleKind.bingo;
        final days = kind == BattleKind.monthly ? 30 : 7;
        await hub.battle.create(BattlePlan(
          title: title, description: note, start: start,
          end: start.add(Duration(days: days)), kind: kind,
          target: bingo || kind == BattleKind.record ? 1 : target,
          capacity: selected.length + (hub.coach ? 0 : 1),
          visibility: BattleVisibility.participants,
          board: bingo ? BingoBoard(columns: 2, tasks: const [
            BingoTask.planned, BingoTask.logged, BingoTask.together, BingoTask.programGoal,
          ]) : null,
        ), selected, shareContribution: sharing);
      } else {
        final old = widget.edit;
        final end = start.add(Duration(minutes: minutes));
        final plan = old?.plan.at(start, end) ?? TogetherPlan(
          title: title, description: note.isEmpty ? null : note, start: start, end: end,
          category: category, capacity: 1 + hub.friends.length, weekly: weekly);
        final warnings = await hub.together.service.preview(plan, except: old?.id);
        if (!mounted || !hub.current) return;
        if (warnings.isNotEmpty && !await _confirm(context, hub._warning(warnings))) return;
        if (!mounted || !hub.current) return;
        final event = old == null ? await hub.together.create(plan, guests: selected) :
            await hub.together.apply(old, MoveTogether(start, end));
        if (event == null) throw hub.together.error ?? TogetherFailure.invalidPlan;
      }
      if (mounted && hub.current) {
        Navigator.pop(context);
        _toast(hub.context, _s.sxsaved);
      }
    } catch (e) {
      if (mounted) setState(() => error = _failure(e));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final edit = widget.edit != null;
    final minimum = vs && hub.coach ? 2 : 1;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _heading(context, edit ? _s.sxedit : vs ? _s.sxchallenge : _s.sxplan),
      if (!edit) ...[
        TextField(maxLength: 60, onChanged: (v) => title = v.trim(),
          decoration: InputDecoration(labelText: _s.sxtitle)),
        TextField(maxLength: 180, onChanged: (v) => note = v.trim(),
          decoration: InputDecoration(labelText: _s.sxnote)),
        if (vs) ...[
          Wrap(spacing: 6, children: [for (final k in BattleKind.values)
            ChoiceChip(label: Text(_kind(k)), selected: k == kind,
              onSelected: (_) => setState(() { kind = k; target = 1; }))]),
          Text(kind == BattleKind.monthly ? _s.sxmonth :
            _s.sxweek),
          if (kind != BattleKind.bingo && kind != BattleKind.record)
            _targets(target, (v) => setState(() => target = v), kind),
          if (!hub.coach) SwitchListTile(title: Text(_s.sxshareScore),
              value: sharing, onChanged: (v) => setState(() => sharing = v)),
        ] else Wrap(spacing: 6, children: [for (final k in ExerciseCategory.values)
          ChoiceChip(label: Text(_s.sxcategories.split('|')[k.index]),
            selected: category == k, onSelected: (_) => setState(() => category = k))]),
      ],
      ListTile(leading: const Icon(Icons.calendar_month), title: Text(_date(context, start)),
        onTap: () async {
          final now = DateTime.now();
          final day = await showDatePicker(context: context, firstDate: now,
              lastDate: DateTime(now.year + 5), initialDate: start.isBefore(now) ? now : start);
          if (day == null || !context.mounted) return;
          final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(start));
          if (time != null && mounted) {
            setState(() => start = DateTime(day.year, day.month, day.day, time.hour, time.minute));
          }
        }),
      if (!vs) ...[
        Wrap(spacing: 6, children: [for (final m in {30, 45, 60, 90, 120, minutes})
          ChoiceChip(label: Text('$m ${_s.sxmins}'), selected: m == minutes,
              onSelected: (_) => setState(() => minutes = m))]),
        if (!edit) SwitchListTile(title: Text(_s.sxweekly), value: weekly,
            onChanged: (v) => setState(() => weekly = v)),
        if (edit) Text(_s.sxreconfirm),
      ],
      if (!edit) ...[
        _heading(context, _s.sxparticipants),
        if (widget.choices.length < minimum) _empty(vs ?
            (hub.coach ? _s.sxcoachMissing : _s.sxnoRivals) : _s.sxdiscover),
        if (minimum == 2) Text(_s.sxcoachMin),
        for (final item in widget.choices.entries)
          CheckboxListTile(title: Text(item.value), value: selected.contains(item.key),
            onChanged: (v) => setState(() {
              if (v == true) { selected.add(item.key); } else { selected.remove(item.key); }
            })),
      ],
      if (error != null) _empty(error!),
      if (saving) _spinner else FilledButton(
        onPressed: !edit && selected.length < minimum ? null : _save,
        child: Text(edit ? _s.sxedit : _s.sxcreate)),
    ]);
  }
}
