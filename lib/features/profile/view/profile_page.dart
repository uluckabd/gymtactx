import 'package:gymtactx/features/achievements/data/achievement_mock_data.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/features/settings/view/settings_page.dart';

import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/app_page_transition.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/constants/app_images.dart';
import '../../../product/language/app_strings.dart';
import '../model/user_profile.dart';
import '../widget/profile_information_card.dart';
import '../widget/profile_navigation_card.dart';
import '../../program/view/program_page.dart';
import '../../progress/view/progress_page.dart';
import '../../calendar/view/calendar_page.dart';
import '../../achievements/view/achievements_page.dart';
import '../../nutrition/view/nutrition_page.dart';
import '../../gym/view/my_gym_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _strings = const AppStrings();
  final _images = const AppImages();

  final double _horizontalPadding = 16;
  final double _sectionSpacing = 20;
  final double _itemSpacing = 12;

  late final UserProfile _profile;

  @override
  void initState() {
    super.initState();
    _profile = _createSampleProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody());
  }

  AppBar _buildAppBar() {
    return AppBar(
      leading: const Icon(Icons.bolt),
      title: Text(_strings.myProfile),
      actions: [
        ScaleTapAnimation(
          pressedScale: 0.90,
          child: IconButton(
            onPressed: _handleSettings,
            tooltip: _strings.settings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          _horizontalPadding,
          _horizontalPadding,
          _horizontalPadding,
          _horizontalPadding + 50,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FadeSlideAnimation(child: _buildProfileInformation()),
            SizedBox(height: _sectionSpacing),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval,
              child: _buildPanelTitle(),
            ),
            SizedBox(height: _itemSpacing),
            _buildAthletePanel(),
          ],
        ),
      ),
    );
  }

  // Profil bilgi kartı

  Widget _buildProfileInformation() {
    return ProfileInformationCard(
      profile: _profile,
      onEditPressed: _handleEditProfile,
      onAchievementsPressed: _handleAchievements,
    );
  }

  // Sporcu paneli

  Widget _buildPanelTitle() {
    return Text(
      _strings.athletePanel,
      style: Theme.of(context).textTheme.headlineSmall,
    );
  }

  Widget _buildAthletePanel() {
    return Column(
      children: [
        _buildAnimatedNavigationCard(index: 2, child: _buildProgramCard()),
        SizedBox(height: _itemSpacing),
        _buildFirstCardRow(),
        SizedBox(height: _itemSpacing),
        _buildSecondCardRow(),
        SizedBox(height: _itemSpacing),
        _buildAnimatedNavigationCard(index: 7, child: _buildGymCard()),
      ],
    );
  }

  Widget _buildFirstCardRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildAnimatedNavigationCard(
            index: 3,
            child: _buildProgressCard(),
          ),
        ),
        SizedBox(width: _itemSpacing),
        Expanded(
          child: _buildAnimatedNavigationCard(
            index: 4,
            child: _buildCalendarCard(),
          ),
        ),
      ],
    );
  }

  Widget _buildSecondCardRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _buildAnimatedNavigationCard(
            index: 5,
            child: _buildAchievementsCard(),
          ),
        ),
        SizedBox(width: _itemSpacing),
        Expanded(
          child: _buildAnimatedNavigationCard(
            index: 6,
            child: _buildNutritionCard(),
          ),
        ),
      ],
    );
  }

  Widget _buildAnimatedNavigationCard({
    required int index,
    required Widget child,
  }) {
    return FadeSlideAnimation(
      delay: AppAnimationDuration.staggerInterval * (index > 3 ? 3 : index),
      child: ScaleTapAnimation(pressedScale: 0.97, child: child),
    );
  }

  // Programım kartı

  Widget _buildProgramCard() {
    return ProfileNavigationCard(
      title: _strings.myProgram,
      description: _strings.programCardDescription,
      imageName: _images.program,
      icon: Icons.assignment_outlined,
      type: ProfileCardType.horizontal,
      actionText: _strings.viewProgram,
      onTap: _handleProgram,
    );
  }

  // Değişimim kartı

  Widget _buildProgressCard() {
    return ProfileNavigationCard(
      title: _strings.progressTitle,
      description: _strings.progressCardDescription,
      imageName: _images.progress,
      icon: Icons.trending_up,
      type: ProfileCardType.vertical,
      onTap: _handleProgress,
    );
  }

  // Takvimim kartı

  Widget _buildCalendarCard() {
    return ProfileNavigationCard(
      title: _strings.myCalendar,
      description: _strings.calendarCardDescription,
      imageName: _images.calendar,
      icon: Icons.calendar_month_outlined,
      type: ProfileCardType.vertical,
      onTap: _handleCalendar,
    );
  }

  // Başarılarım kartı

  Widget _buildAchievementsCard() {
    return ProfileNavigationCard(
      title: _strings.myAchievements,
      description: _strings.achievementsCardDescription,
      imageName: _images.achievements,
      icon: Icons.emoji_events_outlined,
      type: ProfileCardType.vertical,
      onTap: _handleAchievements,
    );
  }

  // Beslenmem kartı

  Widget _buildNutritionCard() {
    return ProfileNavigationCard(
      title: _strings.myNutrition,
      description: _strings.nutritionCardDescription,
      imageName: _images.nutrition,
      icon: Icons.restaurant_outlined,
      type: ProfileCardType.vertical,
      onTap: _handleNutrition,
    );
  }

  // Salonum kartı

  Widget _buildGymCard() {
    return ProfileNavigationCard(
      title: _strings.myGym,
      description: _strings.gymCardDescription,
      imageName: _images.gym,
      icon: Icons.fitness_center,
      type: ProfileCardType.horizontal,
      actionText: _strings.viewGym,
      onTap: _handleGym,
    );
  }

  // Yönlendirme işlemleri

  void _handleProgram() {
    _navigateTo(const ProgramPage());
  }

  void _handleProgress() {
    _navigateTo(const ProgressPage());
  }

  void _handleCalendar() {
    _navigateTo(const CalendarPage());
  }

  void _handleAchievements() {
    _navigateTo(const AchievementsPage());
  }

  void _handleNutrition() {
    _navigateTo(const NutritionPage());
  }

  void _handleGym() {
    _navigateTo(const MyGymPage());
  }

  void _handleSettings() {
    _navigateTo(SettingsPage(profile: _profile));
  }

  void _handleEditProfile() {
    // Profil düzenleme işlemi daha sonra bağlanacak.
  }

  // Geçici kullanıcı verileri

  UserProfile _createSampleProfile() {
    return UserProfile(
      username: 'gymathlete',
      firstName: 'Ahmet',
      lastName: 'Yılmaz',
      gymName: 'Power Fitness',
      achievements: createSampleAchievements(),
    );
  }

  void _navigateTo(Widget page) {
    Navigator.of(context).push<void>(AppPageTransition<void>(page: page));
  }

  // Geçici başarı verileri

}
