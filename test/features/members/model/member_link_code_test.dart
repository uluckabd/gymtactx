import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/members/model/member_link_code.dart';

void main() {
  final now = DateTime.now();

  MemberLinkCode makeCode({
    DateTime? expiresAt,
    DateTime? usedAt,
    DateTime? revokedAt,
  }) => MemberLinkCode(
    memberId: 'member',
    gymId: 'gym',
    code: 'GTX-ABCDEFGH',
    createdAt: now.subtract(const Duration(days: 2)),
    expiresAt: expiresAt ?? now.add(const Duration(days: 1)),
    usedAt: usedAt,
    revokedAt: revokedAt,
  );

  test('Süresi devam eden kullanılmamış kod geçerlidir', () {
    final code = makeCode();
    expect(code.isUsed, isFalse);
    expect(code.isRevoked, isFalse);
    expect(code.isExpired, isFalse);
    expect(code.isValid, isTrue);
  });

  test('Bitiş anına ulaşan kod geçersizdir', () {
    final code = makeCode(expiresAt: now);
    expect(code.isExpired, isTrue);
    expect(code.isValid, isFalse);
  });

  test('Kullanılan veya iptal edilen kod süresi içinde de geçersizdir', () {
    final used = makeCode(usedAt: now);
    final revoked = makeCode(revokedAt: now);
    expect(used.isUsed, isTrue);
    expect(used.isValid, isFalse);
    expect(revoked.isRevoked, isTrue);
    expect(revoked.isValid, isFalse);
  });
}
