import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../../../product/animation/app_page_transition.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/language/app_strings.dart';
import '../../../product/language/social_strings.dart';
import '../../../product/theme/app_card_decoration.dart';
import '../../../product/theme/app_theme_type.dart';
import '../../../product/theme/theme_scope.dart';
import '../../achievements/data/achievement_mock_data.dart';
import '../../achievements/model/achievement.dart';
import '../../auth/session/app_session.dart';
import '../../program/model/exercise.dart';
import '../controller/battle_controller.dart';
import '../controller/gym_story_controller.dart';
import '../controller/invite_controller.dart';
import '../controller/social_controller.dart';
import '../controller/together_controller.dart';
import '../model/gym_battle.dart';
import '../model/gym_invite.dart';
import '../model/gym_story.dart';
import '../model/gym_together.dart';
import '../model/social_models.dart';
import '../service/battle_service.dart';
import '../service/gym_story_service.dart';
import '../service/invite_service.dart';
import '../service/social_service.dart';
import '../service/story_export.dart';
import '../service/together_service.dart';

part 'friends_page.dart';
part 'together_page.dart';
part 'battle_page.dart';
part 'invite_page.dart';
part 'story_page.dart';

const _s = AppStrings();

enum SocialArea { hub, friends, feed, story, together, battle, invite, privacy }

String _title(SocialArea a) => _s.sxareas.split('|')[a.index];

String _date(BuildContext c, DateTime time) {
  final local = time.toLocal();
  return '${MaterialLocalizations.of(c).formatShortDate(local)} · ${TimeOfDay.fromDateTime(local).format(c)}';
}

void _toast(BuildContext c, String text) {
  ScaffoldMessenger.of(c)..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(text)));
}

Future<void> openSocial(BuildContext c, [SocialArea area = SocialArea.hub,
    StoryRequest? source, DateTime? day, bool recordsOnly = false]) =>
    Navigator.of(c).push<void>(AppPageTransition(
      page: SocialHubPage(area: area, source: source, day: day, recordsOnly: recordsOnly),
    ));

SocialArea socialNotificationArea(String id) {
  if (!id.startsWith('social:')) return SocialArea.hub;
  try {
    final parts = jsonDecode(id.substring(7));
    if (parts is! List || parts.length < 4) return SocialArea.hub;
    final kind = NoticeKind.values.where((k) => k.name == parts[3]).firstOrNull;
    return switch (kind) {
      NoticeKind.request || NoticeKind.accepted => SocialArea.friends,
      NoticeKind.workoutAccepted || NoticeKind.workoutCancelled ||
      NoticeKind.workoutInvitation || NoticeKind.workoutMoved ||
      NoticeKind.workoutReminder => SocialArea.together,
      NoticeKind.battleInvite || NoticeKind.battleStart ||
      NoticeKind.battleGoal || NoticeKind.battleResult ||
      NoticeKind.challengeInvitation || NoticeKind.challengeCompleted => SocialArea.battle,
      null => SocialArea.hub,
      _ => SocialArea.feed,
    };
  } on FormatException {
    return SocialArea.hub;
  }
}

class SocialShortcut extends StatelessWidget {
  const SocialShortcut(this.area, {super.key, this.iconOnly = false, this.recordsOnly = false, this.badgeId});
  final String? badgeId;
  final SocialArea area;
  final bool iconOnly, recordsOnly;
  @override
  Widget build(BuildContext context) {
    final icon = Icon(area == SocialArea.story ? Icons.ios_share :
        area == SocialArea.privacy ? Icons.shield_outlined : Icons.groups_rounded);
    void open() => openSocial(context, area, badgeId == null ? null :
        (kind: StoryKind.badge, id: badgeId!, recordId: null), null, recordsOnly);
    return iconOnly ? IconButton(icon: icon, tooltip: _title(area), onPressed: open)
        : Card(child: ListTile(leading: icon, title: Text(recordsOnly ? _s.sxrecordLink : _title(area)),
            trailing: const Icon(Icons.chevron_right), onTap: open));
  }
}

class SocialHubPage extends StatefulWidget {
  const SocialHubPage({super.key, this.area = SocialArea.hub, this.day, this.source,
    this.compact = false, this.coach = false, this.fallback, this.recordsOnly = false});
  final SocialArea area;
  final DateTime? day;
  final StoryRequest? source;
  final bool compact, coach, recordsOnly;
  final Widget? fallback;
  @override
  State<SocialHubPage> createState() => _Hub();
}

class _Hub extends State<SocialHubPage> {
  final session = AppSession.shared;
  late final int generation;
  bool personalOnly = false;
  final _owned = <ChangeNotifier>[];
  final busy = ValueNotifier(false);
  late final SocialController social;
  late final TogetherController together;
  late final BattleController battle;
  late final InviteController invites;
  bool denied = false;
  final _activityCards = <String, (Object, Widget)>{};
  final directory = <String, String>{};
  StreamSubscription<void>? _directoryChanges;
  int _directoryRevision = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _activityCards.clear();
  }
  SocialArea get area => widget.area;
  bool get current => mounted && session.isCurrent(generation);
  bool get coach => social.data?.me.role == SocialRole.coach;
  String get uid => social.data!.me.userId;

  T _keep<T extends ChangeNotifier>(T value) {
    _owned.add(value);
    return value;
  }

  @override
  void initState() {
    super.initState();
    generation = session.generation;
    session.addListener(_expired);
    // Personal exports do not require a gym graph, even in a verified session.
    if (area == SocialArea.story && session.identity != null &&
        (session.kind != SessionKind.demo || session.identity!.gymId.trim().isEmpty ||
            widget.recordsOnly || widget.source?.kind == StoryKind.workout ||
            widget.source?.kind == StoryKind.personalRecord ||
            widget.source?.kind == StoryKind.monthlySummary)) {
      personalOnly = true;
      return;
    }
    try {
      if (session.kind != SessionKind.demo || !current) throw SocialFailure.denied;
      social = _keep(SocialController(SocialService.demo(session)));
      if (area == SocialArea.invite) {
        invites = _keep(InviteController(InviteService.demo(session)));
        unawaited(invites.refresh());
      }
      if ([SocialArea.hub, SocialArea.together, SocialArea.story].contains(area)) {
        together = _keep(TogetherController(TogetherService.demo(session)));
        final d = widget.day ?? DateTime.now();
        final start = DateTime(d.year, d.month, d.day);
        unawaited(together.load(widget.day == null
            ? start.subtract(const Duration(days: 30)) : start,
            widget.day == null ? start.add(const Duration(days: 60))
                : DateTime(d.year, d.month, d.day + 1)));
      }
      if ([SocialArea.hub, SocialArea.battle, SocialArea.story].contains(area)) {
        battle = _keep(BattleController(BattleService.demo(session)));
        unawaited(battle.refresh());
      }
      if (area == SocialArea.battle || (area == SocialArea.together && !widget.compact)) {
        _directoryChanges = social.service.changes.listen((_) {
          directory.clear();
          unawaited(_directory());
        }, onError: (Object _) => directory.clear());
        unawaited(_directory());
      }
      unawaited(social.refresh());
      if (area == SocialArea.friends) unawaited(social.loadSuggestions());
    } on SocialFailure {
      denied = true;
    } on InviteFailure {
      denied = true;
    }
  }

  Future<void> _directory() async {
    final revision = ++_directoryRevision;
    try {
      final people = await social.service.search('');
      if (!current || revision != _directoryRevision) return;
      directory
        ..clear()
        ..addEntries(people.map((p) => MapEntry(p.userId, p.displayName)));
    } on SocialFailure {
      directory.clear();
    }
  }

  void _expired() {
    _directoryChanges?.cancel();
    _activityCards.clear();
    directory.clear();
    if (mounted) setState(() => denied = true);
  }

  @override
  void dispose() {
    session.removeListener(_expired);
    _directoryChanges?.cancel();
    for (final item in _owned.reversed) {
      item.dispose();
    }
    busy.dispose();
    super.dispose();
  }

  String name(String id) {
    if (id == social.data?.me.userId) return social.data!.me.displayName;
    return social.data?.people.where((p) => p.userId == id).firstOrNull?.displayName ??
        social.results.where((p) => p.userId == id).firstOrNull?.displayName ??
        social.suggestions.where((p) => p.profile.userId == id).firstOrNull?.profile.displayName ??
        directory[id] ?? id;
  }

  bool training(String id) => social.data?.activities.any((a) =>
      a.userId == id && a.source.event == SocialEvent.workoutStarted) ?? false;
  Iterable<String> get friends => social.friends.map((r) =>
      r.sender == uid ? r.recipient : r.sender);

  Future<bool> run(Future<void> Function() action, {String? message}) async {
    if (!current || busy.value) return false;
    busy.value = true;
    try {
      await action();
      if (!mounted || !current) return false;
      if (message != null) _toast(context, message);
      return true;
    } catch (error) {
      if (mounted && current) _toast(context, _failure(error));
      return false;
    } finally {
      if (current) busy.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final body = denied ? widget.fallback ?? (widget.compact
        ? const SizedBox.shrink() : _empty(_s.sxdenied)) :
      personalOnly ? _stories() : ListenableBuilder(listenable: social, builder: (c, _) {
        if (!current) return const SizedBox.shrink();
        if (social.error != null && social.data == null) {
          return _retry(social.refresh);
        }
        if (social.data == null) return _spinner;
        if (widget.compact && widget.coach != coach && widget.day == null) {
          return const SizedBox.shrink();
        }
        return switch (area) {
          SocialArea.hub => _home(),
          SocialArea.friends => _friends(),
          SocialArea.feed => _feed(),
          SocialArea.privacy => _privacy(),
          SocialArea.together => _together(),
          SocialArea.invite => _invite(),
          SocialArea.battle => _battle(),
          SocialArea.story => _stories(),
        };
      });
    if (widget.compact) return body;
    return Scaffold(
      appBar: AppBar(title: Text(_title(area), overflow: TextOverflow.ellipsis),
        actions: [
          if (area == SocialArea.hub)
            const SocialShortcut(SocialArea.privacy, iconOnly: true),
        ]),
      body: SafeArea(child: Column(children: [
        ValueListenableBuilder(valueListenable: busy, builder: (_, value, _) =>
            value ? const LinearProgressIndicator() : const SizedBox(height: 4)),
        if (!denied && session.kind == SessionKind.demo) Text(personalOnly ? _s.sxdemo : _s.sxdemoHint, style: Theme.of(context).textTheme.labelMedium),
        Expanded(child: body),
      ])),
    );
  }

  Widget _home() => ListenableBuilder(
    listenable: Listenable.merge([battle, together]),
    builder: (c, _) {
      final cs = Theme.of(c).colorScheme;
      final active = friends.where(training).toList();
      final next = together.events.where((e) => e.activeFor(uid) &&
          e.plan.end.isAfter(DateTime.now())).firstOrNull;
      final challenge = battle.active.firstOrNull;
      final requests = social.incoming.length;
      final pending = together.invitations.length +
          battle.battles.where((b) => b.participants[uid] == BattleMember.invited &&
              b.status == BattleStatus.inviting).length;
      final summary = [
        if (active.isNotEmpty) '${name(active.first)} · ${_s.sxtraining}',
        if (next != null) '${next.plan.title} · ${_date(c, next.plan.start)}',
        if (challenge != null) challenge.plan.title,
        if (pending > 0) '${_s.sxincoming} · $pending',
        if (requests > 0) '${_s.sxrequests} · $requests',
      ];
      if (widget.compact) {
        return Container(decoration: AppCardDecoration.outlined(cs, radius: 20),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: CircleAvatar(backgroundColor: cs.primaryContainer,
              child: Icon(Icons.groups_rounded, color: cs.onPrimaryContainer)),
            title: Text(coach ? _s.sxcommunity : _title(area)),
            subtitle: Text(summary.isEmpty ? (coach ?
                _s.sxmanage :
                _s.sxdiscover) : summary.join(' • '),
                maxLines: 3, overflow: TextOverflow.ellipsis),
            trailing: const Icon(Icons.arrow_forward_rounded),
            onTap: () => openSocial(c),
          ));
      }
      final cards = <(SocialArea, IconData, String)>[
        (SocialArea.friends, Icons.people_alt_outlined, '${friends.length} · ${_s.sxfriend}'),
        (SocialArea.feed, Icons.bolt, '${social.data!.activities.length} · ${_s.sxevents}'),
        (SocialArea.story, Icons.auto_awesome, _s.sxdesign),
        (SocialArea.together, Icons.event_available, next?.plan.title ??
            '${together.invitations.length} · ${_s.sxinvites}'),
        (SocialArea.battle, Icons.sports_mma_outlined, challenge?.plan.title ?? _s.sxchallenge),
        (SocialArea.invite, Icons.outgoing_mail, coach ? _s.sxathlete : _s.sxinvite),
      ];
      return _list([
        _box(c, [
          ListTile(contentPadding: EdgeInsets.zero,
            leading: _avatar(c, uid), title: Text(name(uid)),
            subtitle: Text('${_s.sxdemo} · @${social.data!.me.username}')),
          if (pending > 0) Text('${_s.sxincoming} · $pending'),
          TextButton.icon(onPressed: () => openSocial(c, SocialArea.friends),
            icon: const Icon(Icons.person_add_alt), label: Text('${_s.sxrequests} · $requests')),
        ], accent: true),
        if (friends.isNotEmpty) _rail(c),
        LayoutBuilder(builder: (c, bounds) => Wrap(spacing: 10, runSpacing: 10,
          children: [for (final (section, icon, detail) in cards)
            SizedBox(width: bounds.maxWidth < 300 ? bounds.maxWidth : (bounds.maxWidth - 10) / 2,
              child: Card(margin: EdgeInsets.zero, clipBehavior: Clip.antiAlias,
                child: InkWell(onTap: () => openSocial(c, section),
                  child: Padding(padding: const EdgeInsets.all(16), child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(icon, color: cs.primary, size: 30),
                      const SizedBox(height: 18),
                      Text(_title(section), style: Theme.of(c).textTheme.titleMedium),
                      Text(detail, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ]))))),
          ])),
        _heading(c, _title(SocialArea.feed)),
        ...social.data!.activities.take(3).map(_activity),
        if (social.data!.activities.isEmpty) _empty(_s.sxnoFeed),
      ]);
    },
  );
}

const _spinner = Center(child: Padding(padding: EdgeInsets.all(20),
    child: CircularProgressIndicator()));

String _failure(Object? e) {
  if (e == SocialFailure.denied || e == InviteFailure.denied) return _s.sxdenied;
  if (e == SocialFailure.duplicate) return _s.sxduplicate;
  if (e == InviteFailure.invalid) return _s.sxinvalid;
  if (e == InviteFailure.rateLimited) return _s.sxlimit;
  if (e == TogetherFailure.full) return _s.sxfull;
  if (e == TogetherFailure.notVerified) return _s.sxunverified;
  return _s.sxerror;
}

Widget _retry(VoidCallback retry) => Center(child: TextButton.icon(
    onPressed: retry, icon: const Icon(Icons.refresh), label: Text(_s.sxretry)));
Widget _empty(String text) => Padding(padding: const EdgeInsets.all(16),
    child: Text(text, textAlign: TextAlign.center));
Widget _heading(BuildContext c, String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Text(text, style: Theme.of(c).textTheme.titleLarge));
Widget _list(List<Widget> items) => ListView.separated(
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    padding: const EdgeInsets.fromLTRB(16, 10, 16, 40),
    itemCount: items.length, separatorBuilder: (_, _) => const SizedBox(height: 12),
    itemBuilder: (_, index) => items[index]);
Widget _box(BuildContext c, List<Widget> children, {bool accent = false}) {
  final cs = Theme.of(c).colorScheme;
  return Container(padding: const EdgeInsets.all(16),
    decoration: AppCardDecoration.outlined(cs, radius: 22).copyWith(
      color: accent ? cs.primary.withValues(alpha: .09) : cs.surface),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children));
}

Future<T?> _sheet<T>(BuildContext c, WidgetBuilder builder) {
  final session = AppSession.shared;
  final generation = session.generation;
  return showModalBottomSheet<T>(context: c, isScrollControlled: true,
    useSafeArea: true, showDragHandle: true,
    builder: (c) => ListenableBuilder(listenable: session, builder: (c, _) =>
      session.isCurrent(generation) ? SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(c).bottom + 24),
        child: builder(c)) : _empty(_s.sxdenied)));
}

Future<bool> _confirm(BuildContext c, String question) async =>
    await _sheet<bool>(c, (ctx) => Column(mainAxisSize: MainAxisSize.min,
      children: [_heading(ctx, question), FilledButton(onPressed: () =>
          Navigator.pop(ctx, true), child: Text(_s.sxconfirm))])) ?? false;
