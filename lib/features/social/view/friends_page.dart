part of 'social_hub_page.dart';

extension _Friends on _Hub {
  Widget _avatar(BuildContext c, String id, {double? progress, double size = 48}) {
    final active = training(id);
    final cs = Theme.of(c).colorScheme;
    final label = name(id);
    return Semantics(label: [
      label, if (active) _s.sxtraining,
      if (progress != null) '${(progress * 100).round()}%',
    ].join(', '), excludeSemantics: true, child: SizedBox.square(dimension: size,
      child: Stack(fit: StackFit.expand, children: [
        if (active || progress != null)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: progress ?? 1),
            duration: MediaQuery.disableAnimationsOf(c) ? Duration.zero : const Duration(milliseconds: 400),
            builder: (_, v, _) => CircularProgressIndicator(
              strokeWidth: 3, value: v, backgroundColor: cs.outlineVariant)),
        Padding(padding: const EdgeInsets.all(4), child: CircleAvatar(
          backgroundColor: cs.primaryContainer, foregroundColor: cs.onPrimaryContainer,
          child: Text(label.characters.take(1).toString().toUpperCase()))),
      ])));
  }

  Widget _rail(BuildContext c) {
    final list = friends.toList();
    return SizedBox(height: 110, child: ListView.builder(
      scrollDirection: Axis.horizontal, itemCount: list.length,
      itemBuilder: (c, i) => InkWell(onTap: () => _profile(list[i]),
        borderRadius: BorderRadius.circular(16), child: SizedBox(width: 90,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            _avatar(c, list[i], size: 58), const SizedBox(height: 6),
            Text(name(list[i]).split(' ').first, maxLines: 1, overflow: TextOverflow.ellipsis),
          ])))));
  }

  Future<void> _socialAction(Future<void> Function() action) async {
    await run(() async {
      await action();
      if (social.error case final error?) throw error;
      if (area == SocialArea.friends) await social.loadSuggestions();
    });
  }

  Widget _person(String id, {String? hint}) {
    final data = social.data!;
    final friend = friends.contains(id);
    final incoming = social.incoming.any((r) => r.sender == id);
    final outgoing = social.outgoing.any((r) => r.recipient == id);
    final favorite = data.favorites.contains(id);
    final blocked = data.blocked.contains(id);
    return _box(context, [
      ListTile(contentPadding: EdgeInsets.zero, leading: _avatar(context, id),
        title: Text(name(id)),
        subtitle: hint != null ? Text(hint) : training(id) ? Text(_s.sxtraining) : null,
        onTap: blocked ? null : () => _profile(id),
        trailing: friend ? IconButton(
          tooltip: favorite ? _s.sxunfav : _s.sxfav,
          onPressed: () => _socialAction(() => social.favorite(id, !favorite)),
          icon: Icon(favorite ? Icons.star : Icons.star_border)) : null),
      if (!friend) Wrap(spacing: 8, children: [
        if (blocked) TextButton(onPressed: () => _socialAction(() => social.unblock(id)),
          child: Text(_s.sxunblock))
        else if (incoming) ...[
          FilledButton(onPressed: () => _socialAction(() => social.accept(id)),
            child: Text(_s.sxaccept)),
          TextButton(onPressed: () => _socialAction(() => social.reject(id)),
            child: Text(_s.sxreject)),
        ] else if (outgoing) TextButton(onPressed: () => _socialAction(() => social.cancel(id)),
          child: Text(_s.sxwithdraw))
        else FilledButton.tonal(onPressed: () => _socialAction(() => social.request(id)),
          child: Text(_s.sxrequest)),
      ]),
    ]);
  }

  void _profile(String id) {
    final profile = [...social.data!.people, ...social.results,
      ...social.suggestions.map((s) => s.profile)].where((p) => p.userId == id).firstOrNull;
    _sheet<void>(context, (c) => Column(mainAxisSize: MainAxisSize.min, children: [
      _avatar(c, id, size: 80), _heading(c, name(id)),
      if (profile != null) Text('@${profile.username}'),
      if (training(id)) Text(_s.sxtraining),
      if (friends.contains(id)) ListTile(leading: const Icon(Icons.person_remove_outlined),
        title: Text(_s.sxremove), onTap: () async {
          if (await _confirm(c, _s.sxremove) && c.mounted) {
            Navigator.pop(c);
            await _socialAction(() => social.remove(id));
          }
        }),
      ListTile(leading: const Icon(Icons.block), title: Text(_s.sxblock),
        onTap: () async {
          if (await _confirm(c, _s.sxblock) && c.mounted) {
            Navigator.pop(c);
            await _socialAction(() => social.block(id));
          }
        }),
    ]));
  }

  Widget _friends() {
    final data = social.data!;
    final sorted = friends.toList()..sort((a, b) =>
        (data.favorites.contains(b) ? 1 : 0).compareTo(data.favorites.contains(a) ? 1 : 0));
    return _list([
      TextField(onChanged: social.search, textInputAction: TextInputAction.search,
        decoration: InputDecoration(prefixIcon: const Icon(Icons.search),
          labelText: _s.sxsearch)),
      if (social.searchState == SocialState.loading) _spinner,
      if (social.searchState == SocialState.empty) _empty(_s.sxnoMatch),
      if (social.searchState == SocialState.error) _retry(social.refresh),
      for (final p in social.results) _person(p.userId, hint: '@${p.username}'),
      _heading(context, _s.sxrequests),
      if (social.incoming.isEmpty) _empty(_s.sxnoRequests),
      for (final r in social.incoming) _person(r.sender),
      if (social.outgoing.isNotEmpty) _heading(context, _s.sxsent),
      for (final r in social.outgoing) _person(r.recipient),
      _heading(context, _title(SocialArea.friends)),
      if (sorted.isEmpty) _empty(_s.sxdiscover),
      for (final id in sorted) _person(id, hint: data.favorites.contains(id) ?
          _s.sxfavorite : null),
      _heading(context, _s.sxsuggestions),
      if (social.suggestions.isEmpty) _empty(_s.sxnoSuggestions),
      for (final s in social.suggestions) _person(s.profile.userId,
          hint: '${_s.sxmutual} · ${s.mutualFriends}'),
      if (data.blocked.isNotEmpty) _heading(context, _s.sxblocked),
      for (final id in data.blocked) _person(id),
    ]);
  }

  Widget _feed() => _list([
    if (friends.isNotEmpty) _rail(context),
    if (social.data!.activities.isEmpty) _empty(_s.sxnoFeed),
    ...social.data!.activities.map(_activity),
    if (social.data!.nextCursor case final cursor?)
      TextButton(onPressed: () => social.refresh(cursor: cursor),
        child: Text(_s.sxolder)),
    TextButton.icon(onPressed: social.refresh, icon: const Icon(Icons.refresh),
        label: Text(_s.sxrefresh)),
  ]);

  Widget _activity(SocialActivity a) {
    final summary = social.data!.reactions[a.id];
    final key = (a, summary?.mine, name(a.userId), training(a.userId),
        Object.hashAll(Motivation.values.map((m) => summary?.counts[m])));
    final previous = _activityCards[a.id];
    if (previous?.$1 == key) return previous!.$2;
    if (_activityCards.length >= 50) _activityCards.clear();
    final label = _s.sxactivity.split('|')[a.source.event.index];
    final card = _box(context, [
      ListTile(contentPadding: EdgeInsets.zero, leading: _avatar(context, a.userId),
        title: Text(name(a.userId)), onTap: () => _profile(a.userId),
        subtitle: Text('$label\n${_date(context, a.source.date)}')),
      if (a.recipient == null) Wrap(children: [
        for (final m in Motivation.values)
          TextButton(onPressed: () => _socialAction(() =>
            social.react(a, summary?.mine == m ? null : m)),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              backgroundColor: summary?.mine == m ?
                  Theme.of(context).colorScheme.primaryContainer : null),
            child: Semantics(label: _s.sxmoods.split('|')[m.index],
              selected: summary?.mine == m,
              child: Text('${_s.sxemoji.split('|')[m.index]} ${summary?.counts[m] ?? 0}'))),
      ]),
    ]);
    _activityCards[a.id] = (key, card);
    return card;
  }

  Widget _privacy() {
    final p = social.data!.preferences;
    final flags = [p.receiveRequests, p.shareStart, p.shareFinish, p.shareAchievements,
      p.notifyFriends, p.notifyFavorites, p.notifyWorkouts, p.notifyChallenges,
      p.notifyRequests, p.notifyAccepted, p.notifyReactions];
    final labels = _s.sxflags.split('|');
    void save(SocialVisibility visibility) =>
        _socialAction(() => social.savePreferences(SocialPreferences(
          visibility: visibility, receiveRequests: flags[0], shareStart: flags[1],
          shareFinish: flags[2], shareAchievements: flags[3], notifyFriends: flags[4],
          notifyFavorites: flags[5], notifyWorkouts: flags[6], notifyChallenges: flags[7],
          notifyRequests: flags[8], notifyAccepted: flags[9], notifyReactions: flags[10],
          notifyStarts: p.notifyStarts, notifyFinishes: p.notifyFinishes,
          notifyRecords: p.notifyRecords, trainingStyle: p.trainingStyle,
          trainingWindow: p.trainingWindow,
        )));
    return _list([
      _heading(context, _s.sxvisibility),
      Wrap(spacing: 6, children: [
        for (final v in SocialVisibility.values) ChoiceChip(
          label: Text(_s.sxaudience.split('|')[v.index]),
          selected: v == p.visibility, onSelected: (_) => save(v)),
      ]),
      for (var i = 0; i < flags.length; i++) ...[
        if (i == 4) _heading(context, _s.sxnotifications),
        SwitchListTile(title: Text(labels[i]), value: flags[i],
          onChanged: (value) { flags[i] = value; save(p.visibility); }),
      ],
      _empty(_s.sxlocation),
    ]);
  }
}
