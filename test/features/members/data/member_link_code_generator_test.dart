import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/members/data/member_link_code_generator.dart';

void main() {
  test('Üretilen kodlar GTX öneki ve sekiz izinli karakter içerir', () {
    final pattern = RegExp(r'^GTX-[A-HJ-NP-Z2-9]{8}$');
    for (var i = 0; i < 32; i++) {
      expect(MemberLinkCodeGenerator.generate(), matches(pattern));
    }
  });

  test('Oluşturulan kod üyeye ve salona bağlıdır ve yedi gün geçerlidir', () {
    final value = MemberLinkCodeGenerator.generate();
    final before = DateTime.now();
    final code = MemberLinkCodeGenerator.create(
      memberId: 'member',
      gymId: 'gym',
      code: value,
    );

    expect(code.memberId, 'member');
    expect(code.gymId, 'gym');
    expect(code.code, value);
    expect(code.createdAt.isBefore(before), isFalse);
    expect(code.createdAt.isAfter(DateTime.now()), isFalse);
    expect(code.expiresAt.difference(code.createdAt), const Duration(days: 7));
    expect(code.isValid, isTrue);
  });
}
