part of 'social_hub_page.dart';

String _kind(BattleKind kind) =>
    _s.sxkinds.split('|')[kind.index];

Widget _targets(int target, ValueChanged<int> select, BattleKind kind) =>
    Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Text(kind == BattleKind.monthly ? _s.sxweeks : _s.sxdays),
      for (var i = 1; i <= (kind == BattleKind.monthly ? 4 : 6); i++)
        ChoiceChip(label: Text('$i'), selected: i == target, onSelected: (_) => select(i)),
    ]);

extension _Battles on _Hub {
  Widget _battle() => ListenableBuilder(listenable: battle, builder: (c, _) {
    if (battle.loading && battle.battles.isEmpty) return _spinner;
    if (battle.error != null) return _retry(battle.refresh);
    return _list([
      FilledButton.icon(onPressed: () => _plan(true), icon: const Icon(Icons.add),
          label: Text(_s.sxnewBattle)),
      for (final state in [BattleStatus.active, BattleStatus.inviting,
          BattleStatus.completed, BattleStatus.cancelled]) ...[
        if (state != BattleStatus.cancelled || battle.battles.any((b) => b.status == state))
          _heading(c, _s.sxstates.split('|')[state.index]),
        if (state != BattleStatus.cancelled && !battle.battles.any((b) => b.status == state))
          _empty(_s.sxnothing),
        for (final item in battle.battles.where((b) => b.status == state)) _match(item),
      ],
    ]);
  });

  Widget _side(String id, GymBattle b) {
    final score = b.contributions[id];
    return Expanded(child: Column(children: [
      _avatar(context, id, size: 62, progress: score),
      const SizedBox(height: 8),
      Text(name(id), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
      Text(score == null ? _s.sxprivate : '%${(score * 100).round()}'),
    ]));
  }

  void _duel(String id) {
    _sheet<void>(context, (ctx) => ListenableBuilder(listenable: battle,
      builder: (_, _) {
        final match = battle.battles.where((b) => b.id == id).firstOrNull;
        if (match == null || !current) return _empty(_s.sxdenied);
        return _match(match, detail: true);
      }));
  }

  Widget _match(GymBattle b, {bool detail = false}) {
    final state = b.status;
    final owner = b.owner == uid;
    final me = b.participants[uid];
    final joined = b.participants.keys.where((k) => b.participants[k] == BattleMember.joined).toList();
    final closed = state == BattleStatus.completed || state == BattleStatus.cancelled;
    final bingo = b.mine?.bingo;
    final plan = b.plan;
    Future<void> act(BattleAction action) async {
      var target = plan.target;
      var shared = false;
      if (action == BattleAction.accept) {
        final ok = await _sheet<bool>(context, (ctx) => StatefulBuilder(builder: (ctx, change) =>
          Column(children: [
            _heading(ctx, plan.title),
            if (plan.kind != BattleKind.record && plan.kind != BattleKind.bingo)
              _targets(target, (v) => change(() => target = v), plan.kind),
            SwitchListTile(title: Text(_s.sxshareScore), value: shared,
                onChanged: (v) => change(() => shared = v)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(_s.sxaccept)),
          ])));
        if (ok != true) return;
      }
      if (!mounted || !current) return;
      if ((action == BattleAction.cancel || action == BattleAction.leave) &&
          !await _confirm(context, owner ? _s.sxcancelBattle : _s.sxleave)) {
        return;
      }
      await run(() => battle.act(b, action, personalTarget: target,
          shareContribution: shared), message: _s.sxsaved);
    }
    return _box(context, [
      Text(_kind(plan.kind)), _heading(context, plan.title),
      if (plan.description.isNotEmpty) Text(plan.description),
      Text('${_date(context, plan.start)} – ${_date(context, plan.end)}'),
      const SizedBox(height: 16),
      if (joined.length == 2 && b.team == null)
        Row(children: [_side(joined.first, b),
          Text(_s.sxvs, style: Theme.of(context).textTheme.headlineSmall),
          _side(joined.last, b)])
      else _group(context, joined),
      if (!detail && joined.length == 2 && b.team == null)
        TextButton.icon(icon: const Icon(Icons.open_in_full),
            onPressed: () => _duel(b.id), label: Text(_s.sxduel)),
      if (b.team case final team?) ...[
        _heading(context, '${_s.sxparticipants} · ${team.size}'),
        Text('${_s.sxteamProgress} %${(team.progress*100).round()} / %${(team.goal*100).round()}'),
      ],
      if (b.mine case final mine?)
        ListTile(contentPadding: EdgeInsets.zero,
          leading: _avatar(context, uid, progress: mine.fraction),
          title: Text(_s.sxpersonal),
          subtitle: Text('${mine.earned} / ${mine.target}')),
      if (detail || owner || joined.length > 2)
        ExpansionTile(tilePadding: EdgeInsets.zero, title: Text(_s.sxparticipants),
          children: [for (final p in b.participants.entries)
            ListTile(title: Text(name(p.key)), subtitle: Text(
              _s.sxmembership.split('|')[p.value.index]),
              trailing: b.contributions[p.key] == null ? null :
                Text('%${(b.contributions[p.key]! * 100).round()}'))]),
      if (plan.board case final board?) ...[
        Text(_s.sxbingoHint),
        for (var i = 0; i < board.cells.length; i += board.columns)
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final task in board.cells.skip(i).take(board.columns))
              Expanded(child: _cell(task, bingo?.marked.contains(task) ?? false)),
          ]),
      ],
      Wrap(spacing: 8, children: [
        if (!closed && me == BattleMember.invited) ...[
          FilledButton(onPressed: () => act(BattleAction.accept), child: Text(_s.sxaccept)),
          TextButton(onPressed: () => act(BattleAction.decline), child: Text(_s.sxreject)),
        ],
        if (owner && state == BattleStatus.inviting && joined.length >= 2 &&
            !DateTime.now().isBefore(plan.start))
          FilledButton(onPressed: () => act(BattleAction.start), child: Text(_s.sxstart)),
        if (owner && !closed)
          TextButton(onPressed: () => act(BattleAction.cancel), child: Text(_s.sxcancelBattle)),
        if (!owner && !closed && me == BattleMember.joined)
          TextButton(onPressed: () => act(BattleAction.leave), child: Text(_s.sxleave)),
        if (state == BattleStatus.completed && battle.wonChallenge(b.id) != null)
          FilledButton(onPressed: () => openSocial(context, SocialArea.story,
              (kind: StoryKind.challenge, id: b.id, recordId: null)), child: Text(_s.sxdesign)),
      ]),
    ], accent: state == BattleStatus.active);
  }

  Widget _cell(BingoTask task, bool complete) {
    final label = _s.sxtasks.split('|')[task.index];
    final cs = Theme.of(context).colorScheme;
    return Card(clipBehavior: Clip.antiAlias, color: complete ? cs.primaryContainer : cs.surfaceContainerHigh,
      child: InkWell(onTap: () => _sheet<void>(context, (c) => Column(children: [
        _heading(c, label),
        Text(_s.sxtaskInfo.split('|')[task.index]),
        _empty(complete ? _s.sxverified : _s.sxwaiting),
      ])), child: Padding(padding: const EdgeInsets.all(12), child: Column(children: [
        Icon(complete ? Icons.check_circle : Icons.circle_outlined,
            semanticLabel: complete ? _s.sxverified : _s.sxwaiting),
        Text(label, textAlign: TextAlign.center),
      ]))));
  }
}
