import 'package:flutter/material.dart';
import 'package:gymtactx/features/auth/login_page.dart';
import 'package:gymtactx/features/explore/controller/explore_favorites_controller.dart';
import 'package:gymtactx/features/notifications/controller/notification_controller.dart';
import 'package:gymtactx/product/animation/app_page_transition.dart';

import '../../product/language/app_strings.dart';
import '../../product/theme/app_theme_type.dart';
import '../../product/theme/theme_scope.dart';
import '../profile/model/user_profile.dart';
import 'appearance_page.dart';
import 'model/settings_item.dart';
import 'widget/settings_section.dart';
import '../notifications/view/notification_settings_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.profile});

  final UserProfile profile;

  final _strings = const AppStrings();

  final double _horizontalPadding = 16;
  final double _sectionSpacing = 24;

  final String _appVersion = '1.0.0';

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody(context));
  }

  AppBar _buildAppBar() {
    return AppBar(title: Text(_strings.settings));
  }

  Widget _buildBody(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(_horizontalPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildProfileCard(),
            SizedBox(height: _sectionSpacing),
            _buildAccountSection(),
            SizedBox(height: _sectionSpacing),
            _buildPreferencesSection(context),
            SizedBox(height: _sectionSpacing),
            _buildSupportSection(),
            SizedBox(height: _sectionSpacing),
            _buildAccountActions(context),
            SizedBox(height: _sectionSpacing),
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  // Kullanıcı bilgi kartı

  Widget _buildProfileCard() {
    return _SettingsProfileCard(
      profile: profile,
      onTap: _handlePersonalDetails,
    );
  }

  // Hesap ayarları

  Widget _buildAccountSection() {
    return SettingsSection(
      title: _strings.myAccount,
      items: [
        SettingsItem(
          title: _strings.personalDetails,
          description: _strings.personalDetailsDescription,
          icon: Icons.person_outline,
          onTap: _handlePersonalDetails,
        ),
        SettingsItem(
          title: _strings.changePassword,
          description: _strings.changePasswordDescription,
          icon: Icons.lock_outline,
          onTap: _handleChangePassword,
        ),
        SettingsItem(
          title: _strings.privacyAndSecurity,
          description: _strings.privacyAndSecurityDescription,
          icon: Icons.shield_outlined,
          onTap: _handlePrivacyAndSecurity,
        ),
      ],
    );
  }

  // Uygulama tercihleri

  Widget _buildPreferencesSection(BuildContext context) {
    return SettingsSection(
      title: _strings.appPreferences,
      items: [
        SettingsItem(
          title: _strings.notifications,
          description: _strings.notificationDescription,
          icon: Icons.notifications_outlined,
          onTap: () => _handleNotifications(context),
        ),
        SettingsItem(
          title: _strings.appLanguage,
          icon: Icons.language,
          value: _strings.turkish,
          onTap: _handleLanguage,
        ),
        SettingsItem(
          title: _strings.measurementUnits,
          icon: Icons.straighten,
          value: _strings.metricUnits,
          onTap: _handleMeasurementUnits,
        ),
        SettingsItem(
          title: _strings.appearance,
          icon: Icons.palette_outlined,
          value: _currentThemeName(context),
          onTap: () => _handleAppearance(context),
        ),
      ],
    );
  }

  // Destek ve bilgi

  Widget _buildSupportSection() {
    return SettingsSection(
      title: _strings.supportAndInformation,
      items: [
        SettingsItem(
          title: _strings.helpCenter,
          icon: Icons.help_outline,
          onTap: _handleHelpCenter,
        ),
        SettingsItem(
          title: _strings.sendFeedback,
          icon: Icons.feedback_outlined,
          onTap: _handleFeedback,
        ),
        SettingsItem(
          title: _strings.privacyPolicy,
          icon: Icons.description_outlined,
          onTap: _handlePrivacyPolicy,
        ),
        SettingsItem(
          title: _strings.termsOfUse,
          icon: Icons.gavel_outlined,
          onTap: _handleTermsOfUse,
        ),
        SettingsItem(
          title: _strings.aboutApp,
          icon: Icons.info_outline,
          onTap: _handleAboutApp,
        ),
      ],
    );
  }

  // Hesap işlemleri

  Widget _buildAccountActions(BuildContext context) {
    return SettingsSection(
      items: [
        SettingsItem(
          title: _strings.logout,
          icon: Icons.logout,
          isDestructive: true,
          onTap: () => _handleLogout(context),
        ),
        SettingsItem(
          title: _strings.deleteAccount,
          icon: Icons.delete_outline,
          isDestructive: true,
          onTap: () => _handleDeleteAccount(context),
        ),
      ],
    );
  }

  // Uygulama bilgileri

  Widget _buildFooter(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bolt, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 4),
            Text(
              _strings.appName,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${_strings.version} $_appVersion',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(_strings.slogan, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  // Yönlendirme işlemleri

  void _handlePersonalDetails() {
    // Kişisel bilgiler sayfası.
  }

  void _handleChangePassword() {
    // Şifre değiştirme sayfası.
  }

  void _handlePrivacyAndSecurity() {
    // Gizlilik ve güvenlik sayfası.
  }

  void _handleNotifications(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const NotificationSettingsPage(),
      ),
    );
  }

  void _handleLanguage() {
    // Dil seçimi.
  }

  void _handleMeasurementUnits() {
    // Ölçü birimi seçimi.
  }

  void _handleAppearance(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => const AppearancePage()),
    );
  }

  String _currentThemeName(BuildContext context) {
    final theme = ThemeScope.of(context).currentTheme;

    switch (theme) {
      case AppThemeType.neonLime:
        return _strings.neonLime;
      case AppThemeType.electricBlue:
        return _strings.electricBlue;
      case AppThemeType.cyberPurple:
        return _strings.cyberPurple;
      case AppThemeType.carbonWhite:
        return _strings.carbonWhite;
    }
  }

  void _handleHelpCenter() {
    // Yardım merkezi.
  }

  void _handleFeedback() {
    // Geri bildirim sayfası.
  }

  void _handlePrivacyPolicy() {
    // Gizlilik politikası.
  }

  void _handleTermsOfUse() {
    // Kullanım koşulları.
  }

  void _handleAboutApp() {
    // Uygulama hakkında.
  }

  // Çıkış yapma

  Future<void> _handleLogout(BuildContext context) async {
    final bool? confirmed = await _showConfirmationDialog(
      context: context,
      title: _strings.logout,
      description: _strings.logoutConfirmation,
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    FocusScope.of(context).unfocus();

    NotificationController.instance.clearNotifications();

    ExploreFavoritesController.instance.clearFavorites();

    Navigator.of(context).pushAndRemoveUntil(
      AppPageTransition<void>(
        page: const LoginPage(),
        beginOffset: Offset.zero,
      ),
      (route) => false,
    );
  }

  // Hesap silme

  Future<void> _handleDeleteAccount(BuildContext context) async {
    final bool? confirmed = await _showConfirmationDialog(
      context: context,
      title: _strings.deleteAccount,
      description: _strings.deleteAccountConfirmation,
    );

    if (confirmed != true || !context.mounted) {
      return;
    }

    // Gerçek hesap silme işlemi daha sonra eklenecek.
  }

  // Ortak onay penceresi

  Future<bool?> _showConfirmationDialog({
    required BuildContext context,
    required String title,
    required String description,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(description),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: Text(_strings.cancel),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(dialogContext).colorScheme.error,
              ),
              child: Text(_strings.confirm),
            ),
          ],
        );
      },
    );
  }
}

// Ayarlar sayfasındaki profil kartı

class _SettingsProfileCard extends StatelessWidget {
  const _SettingsProfileCard({required this.profile, required this.onTap});

  final UserProfile profile;
  final VoidCallback onTap;

  final _strings = const AppStrings();

  final double _radius = 16;
  final double _padding = 12;
  final double _avatarSize = 54;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.onSurface.withValues(alpha: 0.055),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.25)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(_padding),
          child: Row(
            children: [
              _buildAvatar(context),
              const SizedBox(width: 12),
              Expanded(child: _buildUserInformation(context)),
              Icon(
                Icons.edit_outlined,
                semanticLabel: _strings.editProfile,
                color: colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvatar(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: _avatarSize,
      height: _avatarSize,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.primary.withValues(alpha: 0.08),
        border: Border.all(color: colorScheme.primary),
      ),
      child: ClipOval(child: _buildAvatarImage(context)),
    );
  }

  Widget _buildAvatarImage(BuildContext context) {
    final String? url = profile.profileImageUrl?.trim();

    if (url == null || url.isEmpty) {
      return _buildAvatarPlaceholder(context);
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildAvatarPlaceholder(context);
      },
    );
  }

  Widget _buildAvatarPlaceholder(BuildContext context) {
    return Icon(
      Icons.person_outline,
      size: 28,
      color: Theme.of(context).colorScheme.primary,
    );
  }

  Widget _buildUserInformation(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _formattedUsername,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          profile.fullName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textTheme.bodyMedium,
        ),
      ],
    );
  }

  String get _formattedUsername {
    final String username = profile.username.trim();

    if (username.startsWith('@')) {
      return username;
    }

    return '@$username';
  }
}
