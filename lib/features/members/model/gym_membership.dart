import 'package:gymtactx/features/members/model/membership_status.dart';

class GymMembership {
  const GymMembership({
    required this.id,
    required this.memberId,
    required this.gymId,
    required this.startDate,
    required this.endDate,
    required this.durationMonths,
    this.isFrozen = false,
  }) : assert(durationMonths > 0);

  final String id;
  final String memberId;
  final String gymId;

  final DateTime startDate;
  final DateTime endDate;

  final int durationMonths;
  final bool isFrozen;

  static const int expiringSoonThreshold = 7;

  MembershipStatus get status {
    if (isFrozen) {
      return MembershipStatus.frozen;
    }

    final now = DateTime.now();

    if (now.isBefore(startDate)) {
      return MembershipStatus.pending;
    }

    if (!now.isBefore(endDate)) {
      return MembershipStatus.expired;
    }

    return MembershipStatus.active;
  }

  int get remainingDays {
    final now = DateTime.now();

    final today = DateTime.utc(now.year, now.month, now.day);

    final end = DateTime.utc(endDate.year, endDate.month, endDate.day);

    final remaining = end.difference(today).inDays;

    return remaining > 0 ? remaining : 0;
  }

  bool get isActive => status == MembershipStatus.active;

  bool get isExpired => status == MembershipStatus.expired;

  bool get isExpiringSoon => isActive && remainingDays <= expiringSoonThreshold;

  static DateTime calculateEndDate(DateTime startDate, int months) {
    if (months <= 0) {
      throw ArgumentError.value(months, 'months');
    }

    final targetMonth = DateTime(startDate.year, startDate.month + months, 1);

    final lastDay = DateTime(targetMonth.year, targetMonth.month + 1, 0).day;

    final day = startDate.day > lastDay ? lastDay : startDate.day;

    return DateTime(targetMonth.year, targetMonth.month, day);
  }
}
