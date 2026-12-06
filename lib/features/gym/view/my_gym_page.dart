import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';

class MyGymPage extends StatelessWidget {
  const MyGymPage({super.key});

  final _strings = const AppStrings();

  final double _horizontalPadding = 16;
  final double _verticalPadding = 16;
  final double _sectionSpacing = 24;
  final double _itemSpacing = 12;

  // Geçici salon bilgileri

  final String _gymName = 'POWER FITNESS';
  final String _gymLocation = 'Selçuklu / Konya';
  final String _gymAddress = 'Yazır Mah. No: 24';
  final String _gymPhone = '05XX XXX XX XX';
  final String _gymInstagram = '@powerfitness';

  final int _memberCount = 324;
  final int _trainerCount = 8;

  // Geçici üyelik bilgileri

  final int _membershipMonths = 3;

  static final DateTime _membershipStart = DateTime(2026, 10, 19);
  static final DateTime _membershipEnd = DateTime(2027, 1, 17);

  static const List<_MembershipPackage> _packages = [
    _MembershipPackage(months: 1, days: 30, price: 1500),
    _MembershipPackage(months: 3, days: 90, price: 3900),
    _MembershipPackage(months: 6, days: 180, price: 7200),
    _MembershipPackage(months: 12, days: 365, price: 12000),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody(context));
  }

  AppBar _buildAppBar() {
    return AppBar(title: Text(_strings.myGym));
  }

  Widget _buildBody(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: _horizontalPadding,
          vertical: _verticalPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FadeSlideAnimation(child: _buildGymInformation()),
            SizedBox(height: _sectionSpacing),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 1,
              child: _buildMembership(context),
            ),
            SizedBox(height: _sectionSpacing),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 2,
              child: _buildGymStatistics(context),
            ),
            SizedBox(height: _sectionSpacing),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 3,
              child: _buildMembershipPackages(context),
            ),
          ],
        ),
      ),
    );
  }

  // Salon bilgileri

  Widget _buildGymInformation() {
    return _GymSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildGymHeader(),
          SizedBox(height: _sectionSpacing),
          _buildContactCards(),
          const Divider(height: 32),
          _buildWorkingHours(),
        ],
      ),
    );
  }

  Widget _buildGymHeader() {
    return _GymHeader(name: _gymName, location: _gymLocation);
  }

  Widget _buildContactCards() {
    return Row(
      children: [
        Expanded(
          child: _GymContactCard(
            icon: Icons.location_on_outlined,
            title: _strings.address,
            value: _gymAddress,
            onTap: _handleAddress,
          ),
        ),
        SizedBox(width: _itemSpacing),
        Expanded(
          child: _GymContactCard(
            icon: Icons.phone_outlined,
            title: _strings.contact,
            value: _gymPhone,
            onTap: _handlePhone,
          ),
        ),
        SizedBox(width: _itemSpacing),
        Expanded(
          child: _GymContactCard(
            icon: Icons.camera_alt_outlined,
            title: _strings.instagram,
            value: _gymInstagram,
            onTap: _handleInstagram,
          ),
        ),
      ],
    );
  }

  Widget _buildWorkingHours() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionTitle(title: _strings.workingHours, icon: Icons.access_time),
        SizedBox(height: _itemSpacing),
        Row(
          children: [
            Expanded(
              child: _WorkingHoursCard(
                day: _strings.weekdays,
                openingTime: '07:00',
                closingTime: '23:00',
              ),
            ),
            SizedBox(width: _itemSpacing),
            Expanded(
              child: _WorkingHoursCard(
                day: _strings.saturday,
                openingTime: '09:00',
                closingTime: '22:00',
              ),
            ),
            SizedBox(width: _itemSpacing),
            Expanded(
              child: _WorkingHoursCard(
                day: _strings.sunday,
                openingTime: '10:00',
                closingTime: '20:00',
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Üyelik bilgileri

  Widget _buildMembership(BuildContext context) {
    final int remainingDays = _remainingDays;
    final double progress = _calculateMembershipProgress(remainingDays);

    return Column(
      children: [
        _buildMembershipHeader(remainingDays),
        SizedBox(height: _itemSpacing),
        _GymSectionCard(
          child: Column(
            children: [
              _MembershipProgress(
                remainingDays: remainingDays,
                progress: progress,
              ),
              SizedBox(height: _itemSpacing),
              Text(
                '$_membershipMonths ${_strings.monthly} '
                '${_strings.myMembership}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const Divider(height: 32),
              _buildMembershipDates(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMembershipHeader(int remainingDays) {
    return Row(
      children: [
        Expanded(child: _SectionTitle(title: _strings.myMembership)),
        _MembershipStatus(isActive: remainingDays > 0),
      ],
    );
  }

  Widget _buildMembershipDates() {
    return Row(
      children: [
        Expanded(
          child: _MembershipDate(
            icon: Icons.calendar_today_outlined,
            title: _strings.startDate,
            date: _membershipStart,
          ),
        ),
        Expanded(
          child: _MembershipDate(
            icon: Icons.event_available_outlined,
            title: _strings.endDate,
            date: _membershipEnd,
          ),
        ),
      ],
    );
  }

  // Salon istatistikleri

  Widget _buildGymStatistics(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _SectionTitle(title: _strings.gymStatistics),
        SizedBox(height: _itemSpacing),
        Row(
          children: [
            Expanded(
              child: _GymStatisticCard(
                icon: Icons.groups_outlined,
                title: _strings.totalMembers,
                value: _memberCount,
              ),
            ),
            SizedBox(width: _itemSpacing),
            Expanded(
              child: _GymStatisticCard(
                icon: Icons.sports_outlined,
                title: _strings.trainers,
                value: _trainerCount,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Üyelik paketleri

  Widget _buildMembershipPackages(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(title: _strings.membershipPackages),
        SizedBox(height: _itemSpacing),
        ListView.builder(
          shrinkWrap: true,
          primary: false,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _packages.length,
          itemBuilder: (context, index) {
            final package = _packages[index];
            return FadeSlideAnimation(
              key: ValueKey(package.months),
              delay: AppAnimationDuration.staggerInterval * (index > 3 ? 3 : index),
              child: Padding(
                padding: EdgeInsets.only(bottom: _itemSpacing),
                child: _MembershipPackageCard(package: package),
              ),
            );
          },
        ),
      ],
    );
  }

  // Üyelik hesaplamaları

  int get _remainingDays {
    final DateTime today = DateUtils.dateOnly(DateTime.now());

    final int days = _membershipEnd.difference(today).inDays;

    if (days < 0) {
      return 0;
    }

    return days;
  }

  double _calculateMembershipProgress(int remainingDays) {
    final int totalDays = _membershipEnd.difference(_membershipStart).inDays;

    if (totalDays <= 0) {
      return 0;
    }

    return (remainingDays / totalDays).clamp(0.0, 1.0).toDouble();
  }

  // Tıklama işlemleri

  void _handleAddress() {
    // Harita yönlendirmesi daha sonra eklenecek.
  }

  void _handlePhone() {
    // Telefon arama işlemi daha sonra eklenecek.
  }

  void _handleInstagram() {
    // Instagram yönlendirmesi daha sonra eklenecek.
  }
}

// Sayfaya özel genel kart yapısı

class _GymSectionCard extends StatelessWidget {
  const _GymSectionCard({required this.child});

  final Widget child;
  final double _radius = 16;
  final double _padding = 16;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colorScheme.onSurface.withValues(alpha: 0.055),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.25)),
      ),
      child: Padding(padding: EdgeInsets.all(_padding), child: child),
    );
  }
}

// Bölüm başlıkları

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.icon});

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
      ],
    );
  }
}

// Salon adı ve logosu

class _GymHeader extends StatelessWidget {
  const _GymHeader({required this.name, required this.location});

  final String name;
  final String location;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildLogo(context),
        const SizedBox(width: 16),
        Expanded(child: _buildInformation(context)),
      ],
    );
  }

  Widget _buildLogo(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
      ),
      child: _GymAnimatedIcon(
        icon: Icons.fitness_center,
        size: 36,
        color: primaryColor,
      ),
    );
  }

  Widget _buildInformation(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(location, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

// Tıklanabilir iletişim kutuları

class _GymContactCard extends StatelessWidget {
  const _GymContactCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  final double _height = 112;
  final double _radius = 12;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ScaleTapAnimation(
      pressedScale: 0.95,
      child: Material(
        color: colorScheme.onSurface.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(_radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(_radius),
          child: SizedBox(
            height: _height,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: _buildContent(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 28, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelLarge,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// Çalışma saatleri kartları

class _WorkingHoursCard extends StatelessWidget {
  const _WorkingHoursCard({
    required this.day,
    required this.openingTime,
    required this.closingTime,
  });

  final String day;
  final String openingTime;
  final String closingTime;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            day,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTime(context, openingTime),
                const Text(' - '),
                _buildTime(context, closingTime),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTime(BuildContext context, String time) {
    return Text(
      time,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

// Üyelik durum göstergesi

class _MembershipStatus extends StatelessWidget {
  const _MembershipStatus({required this.isActive});

  final bool isActive;
  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final Color color = _getStatusColor(context);

    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.normal,
      curve: AppAnimationCurve.smooth,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, color: color, size: 8),
          const SizedBox(width: 6),
          Text(
            isActive ? _strings.activeMembership : _strings.expiredMembership,
            style: TextStyle(color: color),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (isActive) {
      return colorScheme.primary;
    } else {
      return colorScheme.error;
    }
  }
}

// Kalan üyelik süresi halkası

class _MembershipProgress extends StatelessWidget {
  const _MembershipProgress({
    required this.remainingDays,
    required this.progress,
  });

  final int remainingDays;
  final double progress;

  final _strings = const AppStrings();

  final double _size = 160;
  final double _strokeWidth = 10;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final animationsDisabled = MediaQuery.disableAnimationsOf(context);

    final daysStyle = Theme.of(context).textTheme.headlineLarge?.copyWith(
      fontSize: 44,
    );

    // Tek animasyon ile halka ve gün sayısını eş zamanlı güncelle.
    return TweenAnimationBuilder<double>(
      key: ValueKey((remainingDays, progress, animationsDisabled)),
      tween: Tween<double>(begin: animationsDisabled ? 1.0 : 0.0, end: 1.0),
      duration: animationsDisabled
          ? Duration.zero
          : AppAnimationDuration.progress,
      curve: AppAnimationCurve.entrance,
      builder: (context, fraction, child) {
        return SizedBox.square(
          dimension: _size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  value: progress * fraction,
                  strokeWidth: _strokeWidth,
                  strokeCap: StrokeCap.round,
                  color: colorScheme.primary,
                  backgroundColor: colorScheme.outline.withValues(alpha: 0.25),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    (remainingDays * fraction).round().toString(),
                    style: daysStyle,
                  ),
                  child!,
                ],
              ),
            ],
          ),
        );
      },
      child: Text(
        _strings.remainingDays,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

// Üyelik başlangıç ve bitiş tarihleri

class _MembershipDate extends StatelessWidget {
  const _MembershipDate({
    required this.icon,
    required this.title,
    required this.date,
  });

  final IconData icon;
  final String title;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 6),
        Text(
          title,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(_formattedDate, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }

  String get _formattedDate {
    final String day = date.day.toString().padLeft(2, '0');

    final String month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }
}

// Salon istatistik kartları

class _GymStatisticCard extends StatelessWidget {
  const _GymStatisticCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final int value;

  @override
  Widget build(BuildContext context) {
    return _GymSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildIcon(context),
          const SizedBox(height: 12),
          TweenAnimationBuilder<int>(
            tween: IntTween(
              begin: MediaQuery.disableAnimationsOf(context) ? value : 0,
              end: value,
            ),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.progress,
            curve: AppAnimationCurve.entrance,
            builder: (context, animatedValue, child) {
              return Text(
                animatedValue.toString(),
                style: Theme.of(context).textTheme.headlineLarge,
              );
            },
          ),
          const SizedBox(height: 4),
          Text(title, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  Widget _buildIcon(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: _GymAnimatedIcon(icon: icon, color: primaryColor, size: 26),
    );
  }
}

// Geçici üyelik paketi modeli

class _MembershipPackage {
  const _MembershipPackage({
    required this.months,
    required this.days,
    required this.price,
  });

  final int months;
  final int days;
  final int price;
}

// Üyelik paketi kartı

class _MembershipPackageCard extends StatelessWidget {
  const _MembershipPackageCard({required this.package});

  final _MembershipPackage package;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return _GymSectionCard(child: _buildPackageInformation(context));
  }

  Widget _buildPackageInformation(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.confirmation_number_outlined,
          color: Theme.of(context).colorScheme.primary,
          size: 30,
        ),
        const SizedBox(width: 12),
        Expanded(child: _buildPackageDetails(context)),
        Text(
          '$_formattedPrice ${_strings.currencySymbol}',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildPackageDetails(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${package.months} ${_strings.monthly}',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          '${package.days} ${_strings.dailyMembership}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  static final RegExp _pricePattern = RegExp(r'\B(?=(\d{3})+(?!\d))');

  String get _formattedPrice {
    final String price = package.price.toString();

    return price.replaceAllMapped(
      _pricePattern,
      (match) => '.',
    );
  }
}

// Salon ekranına özel ikon animasyonu.
class _GymAnimatedIcon extends StatelessWidget {
  const _GymAnimatedIcon({
    required this.icon,
    required this.color,
    required this.size,
  });

  final IconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final animationsDisabled = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: animationsDisabled ? 1.0 : 0.7, end: 1.0),
      duration: animationsDisabled ? Duration.zero : AppAnimationDuration.slow,
      curve: AppAnimationCurve.softBounce,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: Icon(icon, color: color, size: size),
    );
  }
}
