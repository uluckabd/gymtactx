import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/members/controller/member_registration_controller.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class MemberMembershipStep extends StatelessWidget {
  const MemberMembershipStep({super.key, required this.controller});

  static const _strings = AppStrings();

  static const List<int> _membershipOptions = [1, 3, 6, 12];

  final MemberRegistrationController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.memberSelectMembershipDuration,
          style: theme.textTheme.titleLarge,
        ),

        const SizedBox(height: 8),

        Text(
          _strings.memberMembershipDurationHint,
          style: theme.textTheme.bodySmall,
        ),

        const SizedBox(height: 16),

        _buildMembershipOptions(),

        const SizedBox(height: 24),

        _buildDateCard(context),
      ],
    );
  }

  // Üyelik süresi seçenekleri

  Widget _buildMembershipOptions() {
    return ValueListenableBuilder<int>(
      valueListenable: controller.membershipMonths,
      builder: (context, selectedMonths, child) {
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _membershipOptions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 132,
          ),
          itemBuilder: (context, index) {
            final months = _membershipOptions[index];

            return _MembershipOptionCard(
              months: months,
              isSelected: selectedMonths == months,
              onTap: () {
                controller.changeMembershipMonths(months);
              },
            );
          },
        );
      },
    );
  }

  // Başlangıç ve bitiş tarihleri

  Widget _buildDateCard(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStartDate(context),

            const SizedBox(height: 16),

            const Divider(),

            const SizedBox(height: 16),

            _buildEndDate(),
          ],
        ),
      ),
    );
  }

  Widget _buildStartDate(BuildContext context) {
    return ValueListenableBuilder<DateTime>(
      valueListenable: controller.membershipStartDate,
      builder: (context, startDate, child) {
        final localizations = MaterialLocalizations.of(context);

        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _selectStartDate(context),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: _strings.memberMembershipStart,
              prefixIcon: const Icon(Icons.calendar_today_outlined),
              suffixIcon: const Icon(Icons.edit_calendar_outlined),
            ),
            child: Text(localizations.formatShortDate(startDate)),
          ),
        );
      },
    );
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final now = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: controller.membershipStartDate.value,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      helpText: _strings.memberSelectStartDate,
    );

    if (!context.mounted || selectedDate == null) {
      return;
    }

    controller.changeMembershipStartDate(selectedDate);
  }

  // Otomatik hesaplanan bitiş tarihi

  Widget _buildEndDate() {
    return ListenableBuilder(
      listenable: Listenable.merge([
        controller.membershipMonths,
        controller.membershipStartDate,
      ]),
      builder: (context, child) {
        final theme = Theme.of(context);

        final endDate = controller.membershipEndDate;

        final formattedDate = MaterialLocalizations.of(
          context,
        ).formatShortDate(endDate);

        return Row(
          children: [
            Icon(
              Icons.event_available_outlined,
              size: 32,
              color: theme.colorScheme.primary,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _strings.memberCalculatedEndDate,
                    style: theme.textTheme.bodySmall,
                  ),

                  const SizedBox(height: 6),

                  Text(
                    formattedDate,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

// Üyelik seçeneği kartı

class _MembershipOptionCard extends StatelessWidget {
  const _MembershipOptionCard({
    required this.months,
    required this.isSelected,
    required this.onTap,
  });

  static const _strings = AppStrings();

  final int months;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final borderColor = isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.outlineVariant;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: isSelected
          ? Color.alphaBlend(
              theme.colorScheme.primary.withValues(alpha: 0.08),
              theme.colorScheme.surface,
            )
          : theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: isSelected ? 2 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$months',
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              _strings.memberMonthlyMembership,
              style: theme.textTheme.bodySmall,
            ),

            const SizedBox(height: 8),

            Icon(
              isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 20,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
            ),
          ],
        ),
      ),
    );
  }
}
