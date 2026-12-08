import 'dart:math';

import 'package:gymtactx/features/members/model/member_link_code.dart';

class MemberLinkCodeGenerator {
  MemberLinkCodeGenerator._();

  static final Random _random = Random.secure();

  static const String _characters = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static const String _prefix = 'GTX';

  static const int _codeLength = 8;

  static const Duration validityDuration = Duration(days: 7);

  static String generate() {
    final code = List.generate(
      _codeLength,
      (_) => _characters[_random.nextInt(_characters.length)],
    ).join();

    return '$_prefix-$code';
  }

  static MemberLinkCode create({
    required String memberId,
    required String gymId,
    required String code,
  }) {
    final now = DateTime.now();

    return MemberLinkCode(
      memberId: memberId,
      gymId: gymId,
      code: code,
      createdAt: now,
      expiresAt: now.add(validityDuration),
    );
  }
}
