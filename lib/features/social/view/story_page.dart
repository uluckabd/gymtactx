part of 'social_hub_page.dart';

String _storyKind(StoryKind kind) =>
    _s.sxstories.split('|')[kind.index];
String _metric(StoryMetric metric) =>
    _s.sxmetrics.split('|')[metric.index];

extension _Stories on _Hub {
  Widget _stories() {
    if (widget.source case final request?) {
      if (personalOnly) return _StoryEditor(hub: this, source: request);
      return ListenableBuilder(listenable: Listenable.merge([battle, together]),
        builder: (c, _) {
          if (request.kind == StoryKind.teamWorkout) {
            if (together.error != null) return _retry(together.refresh);
            if (together.loading) return _spinner;
          }
          if (request.kind == StoryKind.challenge || request.kind == StoryKind.badge) {
            if (battle.error != null) return _retry(battle.refresh);
            if (battle.loading) return _spinner;
          }
          return _StoryEditor(hub: this, source: request);
        });
    }
    return ListenableBuilder(listenable: Listenable.merge([session.workoutHistory,
        if (!personalOnly) ...[battle, together]]), builder: (c, _) {
      final workouts = session.workoutHistory.sessions.where((w) =>
          w.completedSetCount > 0 && w.finishedAt != null);
      final choices = <StoryRequest, String>{};
      void add(StoryKind kind, String id, String label, [String? record]) {
        choices[(kind: kind, id: id, recordId: record)] = label;
      }
      for (final w in workouts) {
        add(StoryKind.workout, w.id, '${w.title} · ${_date(c, w.finishedAt!)}');
        for (final r in w.personalRecords) {
          final key = GymStoryService.recordId(r);
          if (key != null) add(StoryKind.personalRecord, w.id, r.exerciseName, key);
        }
        final month = GymStoryService.monthId(w.finishedAt!.toLocal());
        add(StoryKind.monthlySummary, month, month);
      }
      final account = session.identity?.accountId;
      for (final a in [
        if (!personalOnly && (account == 'demo' || account == 'uye')) ...createSampleAchievements(),
        if (!personalOnly) ...battle.battleAwards,
      ]) {
        if (a.isEarned && a.type != AchievementType.bodyMeasurement &&
            a.type != AchievementType.personalGoal &&
            !(a.earnedDate?.isAfter(DateTime.now()) ?? false)) {
          add(StoryKind.badge, a.id, a.name);
        }
      }
      if (!personalOnly) {
      for (final e in together.events) {
        if (together.completedTeamWorkout(e.id) != null) {
          add(StoryKind.teamWorkout, e.id, e.plan.title);
        }
      }
      for (final b in battle.completed) {
        if (battle.wonChallenge(b.id) != null) add(StoryKind.challenge, b.id, b.plan.title);
      }
      }
      if (widget.recordsOnly) {
        choices.removeWhere((source, _) => source.kind != StoryKind.personalRecord);
      }
      return _list([
        _heading(c, _s.sxpick),
        if (choices.isEmpty && workouts.isNotEmpty) _empty(_s.sxnoFeedback),
        if (workouts.isEmpty) _empty(_s.sxnoHistory),
        if (!personalOnly && battle.error != null) _retry(battle.refresh),
        if (!personalOnly && together.error != null) _retry(together.refresh),
        for (final entry in choices.entries)
          Card(child: ListTile(
            leading: FadeSlideAnimation(child: Icon(
              entry.key.kind == StoryKind.badge ? Icons.workspace_premium : Icons.bolt,
              color: Theme.of(c).colorScheme.primary)),
            title: Text(entry.value), subtitle: Text(_storyKind(entry.key.kind)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => openSocial(c, SocialArea.story, entry.key))),
      ]);
    });
  }
}

class _StoryEditor extends StatefulWidget {
  const _StoryEditor({required this.hub, required this.source});
  final _Hub hub;
  final StoryRequest source;
  @override
  State<_StoryEditor> createState() => _StoryEditorState();
}

class _StoryEditorState extends State<_StoryEditor> implements StoryPngEncoder, StoryShareSheet {
  final boundary = GlobalKey();
  late final GymStoryController controller;
  Set<StoryMetric> available = {};
  bool initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (initialized) return;
    initialized = true;
    final h = widget.hub;
    controller = GymStoryController(GymStoryService(h.session,
        team: h.personalOnly ? null : h.together,
        battles: h.personalOnly ? null : h.battle),
        encoder: this, shareSheet: this);
    _prepare();
  }

  void _prepare() {
    final type = context.getInheritedWidgetOfExactType<ThemeScope>()?.notifier?.currentTheme ??
        AppThemeType.neonLime;
    controller.prepare(widget.source, StoryOptions(theme: type, template: switch (widget.source.kind) {
      StoryKind.personalRecord => StoryTemplate.personalRecord,
      StoryKind.teamWorkout => StoryTemplate.teamWorkout,
      StoryKind.badge || StoryKind.challenge => StoryTemplate.achievement,
      _ => StoryTemplate.neonPerformance,
    }));
    available = controller.preview?.content.metrics.keys.toSet() ?? {};
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Future<Uint8List> encode(StoryContent content) async {
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || !identical(content, controller.preview?.content)) {
      throw StoryFailure.stalePreview;
    }
    final render = boundary.currentContext?.findRenderObject();
    if (render is! RenderRepaintBoundary) throw StoryFailure.pngUnsupported;
    final image = await render.toImage(pixelRatio: 3);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StoryFailure.invalidPng;
      return bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);
    } finally {
      image.dispose();
    }
  }

  @override
  Future<StoryShareResult> openPng(Uint8List png, {Uri? appLink}) async {
    if (!_canShare) return StoryShareResult.unavailable;
    await _channel.invokeMethod<void>('png', png);
    return StoryShareResult.opened;
  }

  Future<void> _export(GymStory story) async {
    try {
      if (!_canShare) {
        final png = await encode(story.content);
        if (!mounted || !identical(story, controller.preview)) return;
        await _sheet<void>(context, (c) => Column(children: [
          _empty(_s.sxunsupported), Image.memory(png),
        ]));
      } else {
        final result = await controller.shareReviewed(story);
        if (mounted && result == StoryShareResult.unavailable) _toast(context, _s.sxunsupported);
      }
    } catch (_) {
      if (mounted) _toast(context, _s.sxpngError);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(listenable: controller,
    builder: (c, _) {
      final story = controller.preview;
      if (story == null) return _retry(_prepare);
      final content = story.content;
      final o = content.options;
      void update({StoryTemplate? template, StoryFormat? format,
          AppThemeType? theme, bool? photo, Set<StoryMetric>? metrics}) {
        controller.customize(StoryOptions(template: template ?? o.template,
          format: format ?? o.format, theme: theme ?? o.theme,
          privacy: (profilePhoto: photo ?? o.privacy.profilePhoto, gymName: false),
          metrics: metrics ?? o.metrics));
      }
      final hasPhoto = widget.hub.session.social?.repo.ownPhoto?.startsWith('assets/') == true;
      return SingleChildScrollView(padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Center(child: SizedBox(width: 300, child: FittedBox(child:
            RepaintBoundary(key: boundary, child: _Artwork(content))))),
          const SizedBox(height: 16),
          if (!_canShare) _empty(_s.sxunsupported),
          if (controller.busy) _spinner else FilledButton.icon(
            onPressed: () => _export(story), icon: const Icon(Icons.ios_share),
            label: Text(_canShare ? _s.sxpng : _s.sxpreview)),
          _heading(c, _s.sxformat),
          Wrap(spacing: 6, children: [for (final f in StoryFormat.values)
            ChoiceChip(label: Text(_s.sxformats.split('|')[f.index]),
              selected: o.format == f, onSelected: (_) => update(format: f))]),
          _heading(c, _s.sxtemplate),
          Wrap(spacing: 6, children: [for (final t in StoryTemplate.values)
            ChoiceChip(label: Text(_s.sxtemplates.split('|')[t.index]),
              selected: o.template == t, onSelected: (_) => update(template: t))]),
          _heading(c, _s.sxcolor),
          Wrap(spacing: 6, children: [for (final t in AppThemeType.values)
            ChoiceChip(label: Text(_s.sxthemes.split('|')[t.index]),
              selected: o.theme == t, onSelected: (_) => update(theme: t))]),
          _heading(c, _s.sxdetails),
          Wrap(spacing: 6, children: [for (final m in available)
            FilterChip(label: Text(_metric(m)), selected: o.metrics.contains(m),
              onSelected: (value) {
                final next = o.metrics.intersection(available);
                if (value) { next.add(m); } else { next.remove(m); }
                if (next.isNotEmpty) update(metrics: next);
              })]),
          SwitchListTile(title: Text(_s.sxpicture),
            subtitle: hasPhoto ? null : Text(_s.sxnoPhoto),
            value: o.privacy.profilePhoto, onChanged: hasPhoto ? (v) => update(photo: v) : null),
        ]));
    });
}

class _Artwork extends StatelessWidget {
  const _Artwork(this.data);
  final StoryContent data;

  String _value(BuildContext c, Object v) {
    if (v is DateTime) return _date(c, v);
    if (v is Duration) return v.toString().split('.').first;
    if (v is AchievementTier) return _s.sxtiers.split('|')[v.index];
    if (v is List<StoryRecord>) {
      return v.map((r) => '${r.exercise} · ${r.liftedKg} ${_s.sxkg}').join('\n');
    }
    return v.toString();
  }

  @override
  Widget build(BuildContext context) {
    final p = data.palette;
    final template = data.options.template;
    final minimal = template == StoryTemplate.minimal;
    final icon = [Icons.horizontal_rule, Icons.bolt, Icons.fitness_center,
      Icons.workspace_premium, Icons.groups][template.index];
    return MediaQuery.withNoTextScaling(child: SizedBox(
      width: 360, height: data.options.format == StoryFormat.square ? 360 : 640,
      child: DecoratedBox(decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [p.background, Color.alphaBlend(p.primary.withValues(
            alpha: minimal ? .03 : .16), p.background)])),
        child: Stack(children: [
          if (!minimal) Positioned(right: -40, top: 10,
            child: Icon(icon, size: 245, color: p.primary.withValues(alpha: .10))),
          Padding(padding: const EdgeInsets.all(24), child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                Icon(data.logo, color: p.primary),
                Text(data.brand, style: TextStyle(fontSize: 20,
                  color: p.primaryText, fontWeight: FontWeight.w900)),
                const Spacer(),
                if (data.photo case final photo?) CircleAvatar(backgroundImage: AssetImage(photo)),
              ]),
              const SizedBox(height: 18),
              Text(_storyKind(data.kind), style: TextStyle(color: p.primaryText,
                  fontWeight: FontWeight.w900, fontSize: 25, height: 1.1)),
              const SizedBox(height: 14),
              Expanded(child: FittedBox(alignment: Alignment.centerLeft, fit: BoxFit.scaleDown,
                child: SizedBox(width: 312, child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start, children: [
                    for (final m in data.metrics.entries) Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Expanded(child: Text(_metric(m.key),
                          style: TextStyle(color: p.secondaryText, fontSize: 16))),
                        Expanded(flex: 2, child: Text(_value(context, m.value),
                          textAlign: TextAlign.end, style: TextStyle(color: p.primaryText,
                            fontSize: minimal ? 18 : 23, fontWeight: FontWeight.bold))),
                      ])),
                  ])))),
              const SizedBox(height: 12),
              Container(height: minimal ? 2 : 6, color: p.primary),
            ])),
        ]))));
  }
}
