part of 'social_hub_page.dart';

const _channel = MethodChannel('gymtactx/social');
bool get _canShare => !kIsWeb &&
    [TargetPlatform.android, TargetPlatform.iOS].contains(defaultTargetPlatform);

class RegistrationInviteField extends StatelessWidget {
  const RegistrationInviteField({super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: TextField(enabled: false, decoration: InputDecoration(
      prefixIcon: const Icon(Icons.redeem),
      labelText: _s.sxcode,
      helperMaxLines: 4,
      helperText: _s.sxpending,
    )));
}

extension _Invites on _Hub {
  Widget _invite() => ListenableBuilder(listenable: invites, builder: (c, _) {
    if (invites.error != null) return _retry(invites.refresh);
    final service = invites.service;
    return _list([
      _box(c, [
        _heading(c, _s.sxdemo),
        Text(_s.sxpending),
        if (!_canShare) Text(_s.sxunsupported),
      ], accent: true),
      FilledButton.icon(icon: const Icon(Icons.add),
        onPressed: () => run(() async {
          await service.create(InviteRequest(coach ? InviteKind.athlete : InviteKind.friend));
        }, message: _s.sxsaved),
        label: Text(coach ? _s.sxathlete : _s.sxinvite)),
      if (!coach) OutlinedButton(onPressed: _redeem, child: Text(_s.sxuse)),
      if (invites.loading) _spinner,
      if (!invites.loading && invites.invites.isEmpty) _empty(_s.sxnoCodes),
      for (final entry in invites.invites.reversed) _box(c, [
        Text(_s.sxstatuses.split('|')[entry.status.index]),
        SelectableText(entry.code, style: Theme.of(c).textTheme.titleLarge),
        Text('${_s.sxuntil} · ${_date(c, entry.expiresAt)}'),
        Text('${_s.sxuses} · ${entry.uses}/${entry.limit}'),
        if (coach) Text('${_s.sxregistered} · ${entry.count(ReferralStage.registered)}'
            '   ${_s.sxlinked} · ${entry.linkedAthletes}'
            '   ${_s.sxactive} · ${entry.activeAthletes}'),
        if (entry.status == InviteStatus.active) Wrap(spacing: 8, children: [
          TextButton.icon(icon: const Icon(Icons.copy), label: Text(_s.sxcopy),
            onPressed: () => run(() => service.copyCode(entry.id), message: _s.sxcopied)),
          if (_canShare) TextButton.icon(icon: const Icon(Icons.ios_share),
            label: Text(_s.sxshare), onPressed: () => run(() async {
              final data = await service.prepareShare(entry.id);
              if (!current) return;
              await _channel.invokeMethod<void>('text',
                  '${_s.appName} · ${_s.sxdemo} · ${data.code}\n${_s.sxpending}');
            })),
          TextButton(onPressed: () async {
            if (await _confirm(c, _s.sxrevoke)) {
              await run(() => service.cancel(entry.id), message: _s.sxsaved);
            }
          }, child: Text(_s.sxrevoke)),
        ]),
      ]),
    ]);
  });

  Future<void> _redeem() async {
    var code = '';
    final value = await _sheet<String>(context, (c) => Column(children: [
      TextField(autofocus: true, textCapitalization: TextCapitalization.characters,
        maxLength: 32, decoration: InputDecoration(labelText: _s.sxcode),
        onChanged: (v) => code = v),
      FilledButton(onPressed: () => Navigator.pop(c, code), child: Text(_s.sxuse)),
    ]));
    if (value == null || !current) return;
    await run(() async {
      final receipt = await invites.service.redeem(value);
      if (!mounted || !current) return;
      if (receipt.kind == InviteKind.friend && await _confirm(context, _s.sxrequest)) {
        await invites.service.requestFriendship(receipt);
      }
    }, message: _s.sxredeemed);
  }
}
