import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/members/controller/member_registration_controller.dart';
import 'package:gymtactx/features/members/model/member_gender.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/widgets/app_profile_avatar.dart';

class MemberPersonalInformationStep extends StatelessWidget {
  const MemberPersonalInformationStep({
    super.key,
    required this.controller,
    this.onProfilePhotoTap,
  });

  static const _strings = AppStrings();
  static const double _spacing = 24;

  static const _fieldPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 20,
  );

  final MemberRegistrationController controller;
  final VoidCallback? onProfilePhotoTap;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller.personalInformationKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),

          _buildProfilePhoto(context),

          const SizedBox(height: 32),

          Text(
            _strings.memberPersonalInformation,
            style: Theme.of(context).textTheme.titleLarge,
          ),

          const SizedBox(height: _spacing),

          _buildFirstNameField(),

          const SizedBox(height: _spacing),

          _buildLastNameField(),

          const SizedBox(height: _spacing),

          _buildEmailField(),

          const SizedBox(height: 32),

          _buildGenderField(context),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // Profil fotoğrafı

  Widget _buildProfilePhoto(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        children: [
          AppProfileAvatar(
            size: 110,
            onTap: onProfilePhotoTap,
            child: Icon(
              Icons.camera_alt_outlined,
              size: 40,
              color: theme.colorScheme.primary,
            ),
          ),

          const SizedBox(height: 12),

          Text(
            _strings.memberOptionalProfilePhoto,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  // Ad

  Widget _buildFirstNameField() {
    return TextFormField(
      controller: controller.firstNameController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      focusNode: controller.firstNameFocusNode,
      onEditingComplete: () {
        controller.lastNameFocusNode.requestFocus();
      },
      decoration: InputDecoration(
        labelText: _strings.memberFirstName,
        prefixIcon: const Icon(Icons.person_outline),
        contentPadding: _fieldPadding,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return _strings.memberFirstNameRequired;
        }

        return null;
      },
    );
  }

  // Soyad

  Widget _buildLastNameField() {
    return TextFormField(
      controller: controller.lastNameController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      focusNode: controller.lastNameFocusNode,
      onEditingComplete: () {
        controller.emailFocusNode.requestFocus();
      },
      decoration: InputDecoration(
        labelText: _strings.memberLastName,
        prefixIcon: const Icon(Icons.person_outline),
        contentPadding: _fieldPadding,
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return _strings.memberLastNameRequired;
        }

        return null;
      },
    );
  }

  // E-posta

  Widget _buildEmailField() {
    return TextFormField(
      controller: controller.emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      focusNode: controller.emailFocusNode,
      onEditingComplete: () {
        controller.emailFocusNode.unfocus();
      },
      decoration: InputDecoration(
        labelText: _strings.memberEmail,
        prefixIcon: const Icon(Icons.email_outlined),
        contentPadding: _fieldPadding,
      ),
      validator: (value) {
        final email = value?.trim() ?? '';

        if (email.isEmpty) {
          return _strings.memberEmailRequired;
        }

        final pattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

        if (!pattern.hasMatch(email)) {
          return _strings.memberInvalidEmail;
        }

        return null;
      },
    );
  }
  // Cinsiyet

  Widget _buildGenderField(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_strings.memberGenderTitle, style: theme.textTheme.titleMedium),

        const SizedBox(height: 12),

        ValueListenableBuilder<MemberGender>(
          valueListenable: controller.gender,
          builder: (context, selectedGender, child) {
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final gender in MemberGender.values)
                  ChoiceChip(
                    label: Text(_getGenderLabel(gender)),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    selected: selectedGender == gender,
                    onSelected: (selected) {
                      if (selected) {
                        controller.changeGender(gender);
                      }
                    },
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  String _getGenderLabel(MemberGender gender) {
    switch (gender) {
      case MemberGender.male:
        return _strings.memberGenderMale;

      case MemberGender.female:
        return _strings.memberGenderFemale;

      case MemberGender.unspecified:
        return _strings.memberGenderUnspecified;
    }
  }
}
