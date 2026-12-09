import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/lessons/data/coach_lesson_repository.dart';
import 'package:gymtactx/features/coach/lessons/model/coach_lesson_type.dart';
import 'package:gymtactx/features/coach/lessons/service/coach_lesson_notification_service.dart';
import 'package:gymtactx/features/coach/lessons/view/coach_lessons_page.dart';
import 'package:gymtactx/features/coach/profile/data/coach_profile_mock_data.dart';
import 'package:gymtactx/features/coach/profile/model/coach_professional_item.dart';
import 'package:gymtactx/features/coach/profile/model/coach_profile.dart';
import 'package:gymtactx/features/coach/profile/view/coach_professional_items_page.dart';
import 'package:gymtactx/features/coach/profile/view/coach_profile_edit_page.dart';
import 'package:gymtactx/features/coach/profile/widget/coach_profile_information_card.dart';
import 'package:gymtactx/features/settings/model/settings_account_info.dart';
import 'package:gymtactx/features/settings/view/settings_page.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CoachProfilePage extends StatefulWidget {
  const CoachProfilePage({
    super.key,
    required this.gymId,
    required this.coachId,
  });

  final String gymId;
  final String coachId;

  @override
  State<CoachProfilePage> createState() => _CoachProfilePageState();
}

class _CoachProfilePageState extends State<CoachProfilePage>
    with AutomaticKeepAliveClientMixin {
  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 20;

  late final ValueNotifier<CoachProfile> _profile;
  late final CoachLessonRepository _lessonRepository;
  late final CoachLessonNotificationService _lessonNotificationService;
  late final Listenable _professionalListenable;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    _profile = ValueNotifier(
      CoachProfileMockData.getProfile(
        coachId: widget.coachId,
        gymId: widget.gymId,
      ),
    );

    _lessonRepository = CoachLessonRepository(
      gymId: widget.gymId,
      coachId: widget.coachId,
    );

    _lessonNotificationService = CoachLessonNotificationService(
      gymId: widget.gymId,
    );

    _professionalListenable = Listenable.merge([_profile, _lessonRepository]);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(
        leading: const Icon(LucideIcons.zap),
        title: Text(_strings.myProfile),
        actions: [
          IconButton(
            onPressed: _openSettings,
            tooltip: _strings.settings,
            icon: const Icon(LucideIcons.settings),
          ),
        ],
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            _padding,
            _padding,
            _padding,
            bottomInset + _padding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FadeSlideAnimation(child: _buildProfileCard()),
              const SizedBox(height: _spacing),
              Text(
                _strings.coachProfessionalInformation,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              _buildProfessionalSection(),
              const SizedBox(height: _spacing),
              Text(
                _strings.coachAccountSettings,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              _buildAccountSettingsCard(),
            ],
          ),
        ),
      ),
    );
  }

  // Profil bilgi kartı

  Widget _buildProfileCard() {
    return ValueListenableBuilder<CoachProfile>(
      valueListenable: _profile,
      builder: (context, profile, child) {
        return CoachProfileInformationCard(
          profile: profile,
          onEditPressed: _openProfileEditor,
        );
      },
    );
  }

  // Dinamik mesleki bilgiler

  Widget _buildProfessionalSection() {
    return ListenableBuilder(
      listenable: _professionalListenable,
      builder: (context, child) {
        final profile = _profile.value;

        final items = <_CoachProfileMenuItem>[
          _CoachProfileMenuItem(
            title: _strings.coachProfileGym,
            subtitle: profile.gymName,
            icon: LucideIcons.building2,
          ),
          _CoachProfileMenuItem(
            title: _strings.coachSpecialization,
            subtitle: profile.specialization,
            icon: LucideIcons.dumbbell,
            onTap: () => _openProfessionalItems(
              CoachProfessionalItemType.specialization,
            ),
          ),
          _CoachProfileMenuItem(
            title: _strings.coachCertifications,
            subtitle:
                '${profile.certifications.length} '
                '${_strings.coachProfessionalRecordCount}',
            icon: LucideIcons.award,
            onTap: () => _openProfessionalItems(
              CoachProfessionalItemType.certification,
            ),
          ),
          _CoachProfileMenuItem(
            title: _strings.coachIndividualLessons,
            subtitle:
                '${_lessonRepository.individualLessons.length}'
                ' ${_strings.coachLessonCount}',
            icon: LucideIcons.userRound,
            onTap: () => _openLessons(CoachLessonType.individual),
          ),
          _CoachProfileMenuItem(
            title: _strings.coachGroupLessons,
            subtitle:
                '${_lessonRepository.groupLessons.length}'
                ' ${_strings.coachLessonCount}',
            icon: LucideIcons.users,
            onTap: () => _openLessons(CoachLessonType.group),
          ),
          _CoachProfileMenuItem(
            title: _strings.coachBiography,
            subtitle: profile.biography,
            icon: LucideIcons.contact,
            onTap: _openProfileEditor,
          ),
        ];

        return Card(
          margin: EdgeInsets.zero,
          child: ListView.separated(
            shrinkWrap: true,
            primary: false,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (context, index) {
              return const Divider(height: 1, indent: 16, endIndent: 16);
            },
            itemBuilder: (context, index) {
              return _buildMenuItem(items[index]);
            },
          ),
        );
      },
    );
  }

  // Hesap ve ayarlar kartı

  Widget _buildAccountSettingsCard() {
    return Card(
      margin: EdgeInsets.zero,
      child: _buildMenuItem(
        _CoachProfileMenuItem(
          title: _strings.settings,
          subtitle: _strings.appPreferences,
          icon: LucideIcons.settings,
          onTap: _openSettings,
        ),
      ),
    );
  }

  // Ortak menü satırı

  Widget _buildMenuItem(_CoachProfileMenuItem item) {
    final theme = Theme.of(context);

    return ListTile(
      leading: Icon(item.icon, color: theme.colorScheme.primary),
      title: Text(item.title),
      subtitle: item.subtitle.isEmpty
          ? null
          : Text(item.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: item.onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: item.onTap,
    );
  }

  // Uzmanlık ve sertifika yönetimi

  void _openProfessionalItems(CoachProfessionalItemType type) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) =>
            CoachProfessionalItemsPage(type: type, profile: _profile),
      ),
    );
  }

  // Ortak ayarlar ekranına geçiş

  void _openSettings() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) {
          return ValueListenableBuilder<CoachProfile>(
            valueListenable: _profile,
            builder: (context, profile, child) {
              return SettingsPage.forAccount(
                accountInfo: SettingsAccountInfo(
                  title: profile.fullName,
                  subtitle: profile.email,
                  profileImageUrl: profile.profileImageUrl,
                ),
                onPersonalDetails: _openProfileEditor,
                showMeasurementUnits: false,
              );
            },
          );
        },
      ),
    );
  }

  // Profil düzenleme ekranına geçiş

  Future<void> _openProfileEditor() async {
    final result = await Navigator.of(context).push<CoachProfile>(
      MaterialPageRoute<CoachProfile>(
        builder: (context) => CoachProfileEditPage(profile: _profile.value),
      ),
    );

    if (!mounted || result == null) return;

    _profile.value = result;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(_strings.coachProfileUpdated)),
    );
  }

  // Ders listesine geçiş

  void _openLessons(CoachLessonType type) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => CoachLessonsPage(
          type: type,
          repository: _lessonRepository,
          notificationService: _lessonNotificationService,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _profile.dispose();
    _lessonRepository.dispose();
    super.dispose();
  }
}

// Dinamik menü modeli

class _CoachProfileMenuItem {
  const _CoachProfileMenuItem({
    required this.title,
    required this.icon,
    this.subtitle = '',
    this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onTap;
}
