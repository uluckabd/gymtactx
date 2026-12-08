import 'package:flutter/material.dart';
import 'package:gymtactx/features/members/model/membership_status.dart';
import 'package:gymtactx/product/language/app_strings.dart';

extension MembershipStatusExtension on MembershipStatus {
  static const _strings = AppStrings();

  String get title {
    switch (this) {
      case MembershipStatus.active:
        return _strings.memberActive;

      case MembershipStatus.expired:
        return _strings.memberExpired;

      case MembershipStatus.frozen:
        return _strings.memberFrozen;

      case MembershipStatus.pending:
        return _strings.memberPending;
    }
  }

  Color getColor(ThemeData theme) {
    switch (this) {
      case MembershipStatus.active:
        return theme.colorScheme.primary;

      case MembershipStatus.expired:
        return theme.colorScheme.error;

      case MembershipStatus.frozen:
        return theme.colorScheme.secondary;

      case MembershipStatus.pending:
        return theme.colorScheme.onSurfaceVariant;
    }
  }
}
