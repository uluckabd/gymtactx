import 'package:flutter/services.dart';

import '../../auth/session/app_session.dart';
import '../data/demo_social_repository.dart';
import '../data/invite_repository.dart';
import '../model/gym_invite.dart';
import '../model/social_models.dart';
import 'social_policy.dart';

class InviteService {
  factory InviteService.demo(AppSession session) => InviteService._(
    session, DemoInviteRepository(DemoSocialRepository(session)), null,
  );

  factory InviteService.verified(AppSession session, InviteRepository repo,
      {InviteDestinations? destinations}) {
    if (session.kind != SessionKind.verified || repo is DemoInviteRepository ||
        repo.origin != SessionKind.verified || repo.userId != session.identity?.accountId) {
      throw InviteFailure.denied;
    }
    return InviteService._(session, repo, destinations);
  }

  InviteService._(this.session, this._repo, this._links)
      : _generation = session.generation {
    _check();
  }

  final AppSession session;
  final InviteRepository _repo;
  final InviteDestinations? _links;
  final int _generation;

  bool get current => session.isCurrent(_generation);
  Stream<void> get changes => _repo.changes.where((_) => current);

  void _check() {
    if (!current) throw InviteFailure.expiredSession;
    if (session.kind != _repo.origin || _repo.userId.trim().isEmpty) {
      throw InviteFailure.denied;
    }
    SocialPolicy.requireGym(session.identity?.gymId, _repo.gymId);
  }

  void _owned(GymInvite invite) {
    SocialPolicy.requireGym(_repo.gymId, invite.gymId);
    if (invite.origin != _repo.origin || invite.creatorId != _repo.userId ||
        invite.code.trim().isEmpty || invite.limit < 1 ||
        invite.uses > invite.limit ||
        (invite.origin == SessionKind.verified &&
            invite.code.toUpperCase().startsWith('DEMO-'))) {
      throw InviteFailure.denied;
    }
  }

  Future<T> _guard<T>(Future<T> Function() operation) async {
    _check();
    try {
      final result = await operation();
      _check();
      return result;
    } catch (error) {
      _check();
      if (error is SocialFailure || error is InviteFailure) rethrow;
      throw InviteFailure.unavailable;
    }
  }

  Future<GymInvite> create(InviteRequest request) => _guard(() async {
    request.validate();
    if (!await _repo.mayIssue(request)) throw InviteFailure.denied;
    _check();
    final issued = await _repo.create(request);
    _owned(issued);
    if (issued.kind != request.kind || issued.campaignId != request.campaignId ||
        issued.guest?.approvalId != request.approvalId ||
        issued.status != InviteStatus.active) {
      throw InviteFailure.denied;
    }
    return issued;
  });

  Future<List<GymInvite>> mine() => _guard(() async {
    final invites = await _repo.mine();
    for (final invite in invites) {
      _owned(invite);
    }
    return List<GymInvite>.unmodifiable(invites);
  });

  Future<void> cancel(String id) => _guard(() => _repo.cancel(id));

  Future<InviteReceipt> redeem(String code) => _guard(() async {
    final value = code.trim();
    if (value.isEmpty || value.length > 128 ||
        (value.toUpperCase().startsWith('DEMO-') !=
            (_repo.origin == SessionKind.demo))) {
      throw InviteFailure.invalid;
    }
    final receipt = await _repo.redeem(value);
    if (receipt.origin != _repo.origin) throw InviteFailure.denied;
    return receipt;
  });

  Future<void> requestFriendship(InviteReceipt receipt) => _guard(() {
    if (receipt.origin != _repo.origin || receipt.kind != InviteKind.friend) {
      throw InviteFailure.denied;
    }
    return _repo.requestFriendship(receipt.inviteId);
  });

  /// Re-read the authoritative snapshot instead of sharing a cached code.
  Future<InviteShare> prepareShare(String id) => _guard(() async {
    final invite = (await mine()).where((i) => i.id == id).firstOrNull;
    _check();
    if (invite == null || invite.status != InviteStatus.active) {
      throw InviteFailure.invalid;
    }
    final link = _links?.registrationLink(invite.code);
    if (link != null && (link.scheme != 'https' || link.host.isEmpty ||
        link.userInfo.isNotEmpty)) {
      throw InviteFailure.invalid;
    }
    return (code: invite.code, link: link, demo: invite.origin == SessionKind.demo);
  });

  /// Only call on explicit copy. No use, account or reward event is recorded.
  Future<void> copyCode(String id) => _guard(() async {
    final share = await prepareShare(id);
    _check();
    await Clipboard.setData(ClipboardData(text: share.code));
  });
}
