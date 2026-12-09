import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/profile/model/coach_profile.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CoachProfileEditPage extends StatefulWidget {
  const CoachProfileEditPage({super.key, required this.profile});

  final CoachProfile profile;

  @override
  State<CoachProfileEditPage> createState() => _CoachProfileEditPageState();
}

class _CoachProfileEditPageState extends State<CoachProfileEditPage> {
  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 16;
  static const double _sectionSpacing = 24;

  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _biographyController = TextEditingController();

  @override
  void initState() {
    super.initState();

    final profile = widget.profile;

    _firstNameController.text = profile.firstName;
    _lastNameController.text = profile.lastName;
    _emailController.text = profile.email;
    _phoneController.text = profile.phoneNumber;
    _biographyController.text = profile.biography;
  }

  @override
  Widget build(BuildContext context) {
    final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

    return Scaffold(
      appBar: AppBar(title: Text(_strings.coachEditProfile)),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(_padding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildAvatar(context),

                const SizedBox(height: _sectionSpacing),

                _buildSectionTitle(_strings.coachProfilePersonalInformation),

                const SizedBox(height: _spacing),

                ..._buildPersonalFields(),

                const SizedBox(height: _sectionSpacing),

                _buildSectionTitle(_strings.coachProfessionalInformation),

                const SizedBox(height: _spacing),

                ..._buildProfessionalFields(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: keyboardVisible ? null : _buildSaveButton(),
    );
  }

  // Profil fotoğrafı

  Widget _buildAvatar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final imageUrl = widget.profile.profileImageUrl;

    return Center(
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colors.primary, width: 2),
        ),
        child: CircleAvatar(
          radius: 46,
          backgroundColor: colors.primary.withValues(alpha: 0.10),
          foregroundImage: imageUrl != null && imageUrl.isNotEmpty
              ? NetworkImage(imageUrl)
              : null,
          child: Icon(LucideIcons.userRound, size: 44, color: colors.primary),
        ),
      ),
    );
  }

  // Bölüm başlığı

  Widget _buildSectionTitle(String title) {
    return Text(title, style: Theme.of(context).textTheme.titleMedium);
  }

  // Kişisel bilgi alanları

  List<Widget> _buildPersonalFields() {
    return [
      _buildTextField(
        controller: _firstNameController,
        label: _strings.coachProfileFirstName,
        icon: LucideIcons.userRound,
        validator: _validateRequired,
        capitalization: TextCapitalization.words,
      ),

      const SizedBox(height: _spacing),

      _buildTextField(
        controller: _lastNameController,
        label: _strings.coachProfileLastName,
        icon: LucideIcons.userRound,
        validator: _validateRequired,
        capitalization: TextCapitalization.words,
      ),

      const SizedBox(height: _spacing),

      _buildTextField(
        controller: _emailController,
        label: _strings.coachProfileEmail,
        icon: LucideIcons.mail,
        keyboardType: TextInputType.emailAddress,
        validator: _validateEmail,
      ),

      const SizedBox(height: _spacing),

      _buildTextField(
        controller: _phoneController,
        label: _strings.coachProfilePhone,
        icon: LucideIcons.phone,
        keyboardType: TextInputType.phone,
      ),
    ];
  }

  // Mesleki bilgi alanları

  List<Widget> _buildProfessionalFields() {
    return [
      _buildGymField(),

      const SizedBox(height: _spacing),

      _buildTextField(
        controller: _biographyController,
        label: _strings.coachBiography,
        icon: Icons.description_outlined,
        maxLines: 4,
        capitalization: TextCapitalization.sentences,
      ),
    ];
  }

  // Salt okunur salon bilgisi

  Widget _buildGymField() {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: _strings.coachProfileGym,
        prefixIcon: const Icon(LucideIcons.building2),
        suffixIcon: const Icon(Icons.lock_outline, size: 18),
      ),
      child: Text(widget.profile.gymName),
    );
  }

  // Ortak form alanı

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.none,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      maxLines: maxLines,
      textInputAction: maxLines == 1
          ? TextInputAction.next
          : TextInputAction.newline,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }

  // Zorunlu alan doğrulaması

  String? _validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return _strings.coachProfileRequiredField;
    }

    return null;
  }

  // E-posta doğrulaması

  String? _validateEmail(String? value) {
    final requiredError = _validateRequired(value);

    if (requiredError != null) {
      return requiredError;
    }

    final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

    if (!emailPattern.hasMatch(value!.trim())) {
      return _strings.coachProfileInvalidEmail;
    }

    return null;
  }

  // Kaydet butonu

  Widget _buildSaveButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: SizedBox(
          height: 48,
          child: FilledButton.icon(
            onPressed: _saveProfile,
            icon: const Icon(LucideIcons.save),
            label: Text(_strings.coachProfileSaveChanges),
          ),
        ),
      ),
    );
  }

  // Profil güncelleme

  void _saveProfile() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final updatedProfile = widget.profile.copyWith(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      biography: _biographyController.text.trim(),
    );

    Navigator.of(context).pop(updatedProfile);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _biographyController.dispose();

    super.dispose();
  }
}
