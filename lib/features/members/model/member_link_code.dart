class MemberLinkCode {
  const MemberLinkCode({
    required this.memberId,
    required this.gymId,
    required this.code,
    required this.createdAt,
    required this.expiresAt,
    this.usedAt,
    this.revokedAt,
  });

  final String memberId;
  final String gymId;

  final String code;

  final DateTime createdAt;
  final DateTime expiresAt;

  final DateTime? usedAt;
  final DateTime? revokedAt;

  bool get isUsed => usedAt != null;

  bool get isRevoked => revokedAt != null;

  bool get isExpired => !DateTime.now().isBefore(expiresAt);

  bool get isValid => !isUsed && !isRevoked && !isExpired;
}
