import 'package:flutter/material.dart';
import '../../product/language/app_strings.dart';
import '../../product/widgets/app_password_field.dart';

class MemberRegisterPage extends StatefulWidget {
  const MemberRegisterPage({super.key});

  @override
  State<MemberRegisterPage> createState() => _MemberRegisterPageState();
}

class _MemberRegisterPageState extends State<MemberRegisterPage> {
  final _strings = const AppStrings();

  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _gymCodeController = TextEditingController();

  final _usernameFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _firstNameFocusNode = FocusNode();
  final _lastNameFocusNode = FocusNode();

  final double _horizontalPadding = 24;
  final double _verticalPadding = 12;
  final double _inputSpacing = 12;
  final double _sectionSpacing = 30;
  final double _buttonHeight = 52;
  bool _isFormSubmitted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildSaveButton(),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(title: Text(_strings.registerTitle));
  }

  Widget _buildBody() {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: _horizontalPadding,
          vertical: _verticalPadding,
        ),
        child: _buildForm(),
      ),
    );
  }

  Widget _buildForm() {
    return AutofillGroup(
      child: Form(
        key: _formKey,
        autovalidateMode: _validationMode,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPersonalInformation(),
            SizedBox(height: _sectionSpacing),
            _buildSectionDivider(),
            SizedBox(height: _sectionSpacing),
            _buildGymInformation(),
          ],
        ),
      ),
    );
  }

  AutovalidateMode get _validationMode {
    if (_isFormSubmitted) {
      return AutovalidateMode.onUserInteraction;
    } else {
      return AutovalidateMode.disabled;
    }
  }

  Widget _buildPersonalInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitle(_strings.personalInformation),
        SizedBox(height: _inputSpacing),
        _buildUsernameField(),
        SizedBox(height: _inputSpacing),
        _buildPasswordField(),
        SizedBox(height: _inputSpacing),
        _buildFirstNameField(),
        SizedBox(height: _inputSpacing),
        _buildLastNameField(),
      ],
    );
  }

  Widget _buildSectionDivider() {
    return Divider(
      color: Theme.of(context).colorScheme.primary,
      height: _sectionSpacing,
      thickness: 1,
    );
  }

  Widget _buildGymInformation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildGymSectionTitle(),
        SizedBox(height: _inputSpacing),
        const _GymSelectionFields(),
        SizedBox(height: _inputSpacing),
        _buildGymCodeField(),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: Theme.of(context).textTheme.headlineSmall);
  }

  Widget _buildGymSectionTitle() {
    return Row(
      children: [
        Expanded(child: _buildSectionTitle(_strings.gymInformation)),
        Text(_strings.optional, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildUsernameField() {
    return _RegisterTextField(
      controller: _usernameController,
      focusNode: _usernameFocusNode,
      hintText: _strings.username,
      icon: Icons.person_outline,
      autofillHints: const [AutofillHints.newUsername],
      validator: _validateUsername,
      onSubmitted: _focusPasswordField,
    );
  }

  Widget _buildPasswordField() {
    return AppPasswordField(
      controller: _passwordController,
      focusNode: _passwordFocusNode,
      hintText: _strings.password,
      prefixIcon: Icons.lock_outline,
      autofillHints: const [AutofillHints.newPassword],
      validator: _validatePassword,
      textInputAction: TextInputAction.next,
      onSubmitted: _focusFirstNameField,
    );
  }

  Widget _buildFirstNameField() {
    return _RegisterTextField(
      controller: _firstNameController,
      focusNode: _firstNameFocusNode,
      hintText: _strings.firstName,
      icon: Icons.badge_outlined,
      autofillHints: const [AutofillHints.givenName],
      validator: _validateFirstName,
      onSubmitted: _focusLastNameField,
    );
  }

  Widget _buildLastNameField() {
    return _RegisterTextField(
      controller: _lastNameController,
      focusNode: _lastNameFocusNode,
      hintText: _strings.lastName,
      icon: Icons.badge_outlined,
      autofillHints: const [AutofillHints.familyName],
      validator: _validateLastName,
      textInputAction: TextInputAction.done,
    );
  }

  Widget _buildGymCodeField() {
    return AppPasswordField(
      controller: _gymCodeController,
      hintText: _strings.gymCode,
      prefixIcon: Icons.key_outlined,
      textInputAction: TextInputAction.done,
    );
  }

  Widget _buildSaveButton() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _horizontalPadding,
          vertical: _verticalPadding,
        ),
        child: SizedBox(
          height: _buttonHeight,
          child: ElevatedButton(
            onPressed: _handleSave,
            child: Text(_strings.save),
          ),
        ),
      ),
    );
  }

  void _focusPasswordField(String value) {
    _passwordFocusNode.requestFocus();
  }

  void _focusFirstNameField(String value) {
    _firstNameFocusNode.requestFocus();
  }

  void _focusLastNameField(String value) {
    _lastNameFocusNode.requestFocus();
  }

  String? _validateRequired(String? value, String errorMessage) {
    if ((value ?? '').trim().isEmpty) {
      return errorMessage;
    }

    return null;
  }

  String? _validateUsername(String? value) {
    return _validateRequired(value, _strings.usernameRequired);
  }

  String? _validatePassword(String? value) {
    return _validateRequired(value, _strings.passwordRequired);
  }

  String? _validateFirstName(String? value) {
    return _validateRequired(value, _strings.firstNameRequired);
  }

  String? _validateLastName(String? value) {
    return _validateRequired(value, _strings.lastNameRequired);
  }

  void _handleSave() {
    FocusScope.of(context).unfocus();

    setState(() {
      _isFormSubmitted = true;
    });

    if (_formKey.currentState?.validate() ?? false) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_strings.formValidated)));
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _gymCodeController.dispose();

    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    _firstNameFocusNode.dispose();
    _lastNameFocusNode.dispose();

    super.dispose();
  }
}

// Kayıt ekranına özel metin alanı.

class _RegisterTextField extends StatelessWidget {
  const _RegisterTextField({
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.icon,
    required this.validator,
    this.autofillHints,
    this.onSubmitted,
    this.textInputAction = TextInputAction.next,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final IconData icon;
  final FormFieldValidator<String> validator;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      validator: validator,
      autofillHints: autofillHints,
      onFieldSubmitted: onSubmitted,
      textInputAction: textInputAction,
      decoration: InputDecoration(hintText: hintText, prefixIcon: Icon(icon)),
    );
  }
}

class _GymSelectionFields extends StatefulWidget {
  const _GymSelectionFields();

  @override
  State<_GymSelectionFields> createState() => _GymSelectionFieldsState();
}

class _GymSelectionFieldsState extends State<_GymSelectionFields> {
  final _strings = const AppStrings();

  final double _inputSpacing = 12;

  String? _selectedCity;
  String? _selectedDistrict;
  String? _selectedGym;

  final Map<String, List<String>> _cityDistricts = {
    'Konya': ['Selçuklu', 'Meram', 'Karatay'],
    'Ankara': ['Çankaya', 'Keçiören'],
    'İstanbul': ['Kadıköy', 'Beşiktaş'],
  };

  final List<String> _sampleGyms = ['Örnek Salon A', 'Örnek Salon B'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildCityDropdown(),
        SizedBox(height: _inputSpacing),
        _buildDistrictDropdown(),
        SizedBox(height: _inputSpacing),
        _buildGymDropdown(),
      ],
    );
  }

  Widget _buildCityDropdown() {
    return _RegisterDropdown(
      hintText: _strings.city,
      icon: Icons.location_city_outlined,
      items: _cityDistricts.keys.toList(),
      selectedValue: _selectedCity,
      onChanged: _updateCity,
    );
  }

  Widget _buildDistrictDropdown() {
    return _RegisterDropdown(
      key: ValueKey(_selectedCity),
      hintText: _strings.district,
      icon: Icons.location_on_outlined,
      items: _getDistricts(),
      selectedValue: _selectedDistrict,
      onChanged: _selectedCity == null ? null : _updateDistrict,
    );
  }

  Widget _buildGymDropdown() {
    return _RegisterDropdown(
      key: ValueKey('gym_$_selectedCity$_selectedDistrict'),
      hintText: _strings.gym,
      icon: Icons.fitness_center,
      items: _sampleGyms,
      selectedValue: _selectedGym,
      onChanged: _selectedDistrict == null ? null : _updateGym,
    );
  }

  List<String> _getDistricts() {
    return _cityDistricts[_selectedCity] ?? [];
  }

  void _updateCity(String? value) {
    setState(() {
      _selectedCity = value;
      _selectedDistrict = null;
      _selectedGym = null;
    });
  }

  void _updateDistrict(String? value) {
    setState(() {
      _selectedDistrict = value;
      _selectedGym = null;
    });
  }

  void _updateGym(String? value) {
    setState(() {
      _selectedGym = value;
    });
  }
}

// Tekrar kullanılabilir sayfaya özel dropdown.

class _RegisterDropdown extends StatelessWidget {
  const _RegisterDropdown({
    super.key,
    required this.hintText,
    required this.icon,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
  });

  final String hintText;
  final IconData icon;
  final List<String> items;
  final String? selectedValue;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: selectedValue,
      isExpanded: true,
      items: items.map(_buildDropdownItem).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(hintText: hintText, prefixIcon: Icon(icon)),
    );
  }

  DropdownMenuItem<String> _buildDropdownItem(String item) {
    return DropdownMenuItem<String>(
      value: item,
      child: Text(item, overflow: TextOverflow.ellipsis),
    );
  }
}
