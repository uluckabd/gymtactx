import 'package:flutter/material.dart';
import 'package:gymtactx/features/members/model/member_filter.dart';
import 'package:gymtactx/product/widgets/app_scrollable_filter.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class MemberFilterBar extends StatelessWidget {
  const MemberFilterBar({
    super.key,
    required this.selectedFilter,
    required this.onChanged,
  });

  static const _strings = AppStrings();

  final MemberFilter selectedFilter;
  final ValueChanged<MemberFilter> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppScrollableFilter<MemberFilter>(
      options: MemberFilter.values,
      selectedValue: selectedFilter,
      labelBuilder: _getLabel,
      onChanged: onChanged,
    );
  }

  String _getLabel(MemberFilter filter) {
    switch (filter) {
      case MemberFilter.all:
        return _strings.memberFilterAll;

      case MemberFilter.active:
        return _strings.memberActive;

      case MemberFilter.expiringSoon:
        return _strings.memberExpiringSoon;

      case MemberFilter.expired:
        return _strings.memberExpired;

      case MemberFilter.frozen:
        return _strings.memberFrozen;

      case MemberFilter.pending:
        return _strings.memberPending;
    }
  }
}
