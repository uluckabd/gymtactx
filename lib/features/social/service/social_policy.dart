import '../model/social_models.dart';

/// Single boundary for future federation. External shares and acquisition
/// links are outside the gym social graph.
abstract final class SocialPolicy {
  static void requireGym(String? gym, String? other) {
    if (gym == null || gym.trim().isEmpty || gym != other) {
      throw SocialFailure.denied;
    }
  }

  static void requirePeer(String actor, String peer) {
    if (actor == peer || peer.trim().isEmpty) throw SocialFailure.denied;
  }

  static void validate(SocialSource source, String? recipient) {
    if (source.event.invitation != (recipient != null) ||
        !RegExp(r'^[a-zA-Z0-9_.:-]{1,160}$').hasMatch(source.sourceId)) {
      throw SocialFailure.denied;
    }
  }
}
