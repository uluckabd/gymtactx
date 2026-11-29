import 'package:flutter/material.dart';
import '../../product/language/app_strings.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _strings = const AppStrings();

  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  final _usernameFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  final double _horizontalPadding = 24;
  final double _inputSpacing = 16;
  final double _sectionSpacing = 32;
  final double _buttonHeight = 52;

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: _buildBody());
  }

  Widget _buildBody() {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
          child: _buildForm(),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          SizedBox(height: _sectionSpacing),
          _buildUsernameField(),
          SizedBox(height: _inputSpacing),
          _buildPasswordField(),
          SizedBox(height: _sectionSpacing),
          _buildLoginButton(),
          _buildRegisterButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _strings.appName,
              style: Theme.of(context).textTheme.headlineLarge,
            ),
            Icon(Icons.bolt, color: Theme.of(context).colorScheme.primary),
          ],
        ),
        Text(_strings.slogan, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }

  Widget _buildUsernameField() {
    return TextFormField(
      controller: _usernameController,
      focusNode: _usernameFocusNode,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.username],
      onFieldSubmitted: _focusPasswordField,
      validator: _validateUsername,
      decoration: InputDecoration(
        hintText: _strings.username,
        prefixIcon: const Icon(Icons.person_outline),
      ),
    );
  }

  Widget _buildPasswordField() {
    return _PasswordField(
      controller: _passwordController,
      focusNode: _passwordFocusNode,
      validator: _validatePassword,
      onSubmitted: _submitPassword,
    );
  }

  Widget _buildLoginButton() {
    return SizedBox(
      height: _buttonHeight,
      child: ElevatedButton(
        onPressed: _handleLogin,
        child: Text(_strings.login),
      ),
    );
  }

  Widget _buildRegisterButton() {
    return TextButton(
      onPressed: _handleRegister,
      child: Text(_strings.register),
    );
  }

  void _focusPasswordField(String value) {
    _passwordFocusNode.requestFocus();
  }

  void _submitPassword(String value) {
    _handleLogin();
  }

  String? _validateUsername(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return _strings.usernameRequired;
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return _strings.passwordRequired;
    }
    return null;
  }

  void _handleLogin() {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      // Giriş işlemi daha sonra eklenecek.
    }
  }

  void _handleRegister() {
    // Kayıt ekranı daha sonra bağlanacak.
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }
}

class _PasswordField extends StatefulWidget {
  const _PasswordField({
    required this.controller,
    required this.focusNode,
    required this.validator,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final FormFieldValidator<String> validator;
  final ValueChanged<String> onSubmitted;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  final _strings = const AppStrings();

  bool _isPasswordHidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: _isPasswordHidden,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.password],
      validator: widget.validator,
      onFieldSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        hintText: _strings.password,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: _buildVisibilityButton(),
      ),
    );
  }

  Widget _buildVisibilityButton() {
    return IconButton(
      onPressed: _togglePasswordVisibility,
      icon: Icon(
        _isPasswordHidden
            ? Icons.visibility_off_outlined
            : Icons.visibility_outlined,
      ),
    );
  }

  void _togglePasswordVisibility() {
    setState(() {
      _isPasswordHidden = !_isPasswordHidden;
    });
  }
}
