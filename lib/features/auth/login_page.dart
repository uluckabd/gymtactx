import 'package:flutter/material.dart';
import '../../product/language/app_strings.dart';
import '../../product/widgets/app_password_field.dart';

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
  bool _isFormSubmitted = false;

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
      autovalidateMode: _validationMode,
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
          _buildForgotPasswordButton(),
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
    return AppPasswordField(
      controller: _passwordController,
      focusNode: _passwordFocusNode,
      hintText: _strings.password,
      prefixIcon: Icons.lock_outline,
      validator: _validatePassword,
      onSubmitted: _submitPassword,
      autofillHints: const [AutofillHints.password],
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
    return Center(
      child: TextButton(
        onPressed: _handleRegister,
        child: Text(_strings.register),
      ),
    );
  }

  Widget _buildForgotPasswordButton() {
    return Align(
      alignment: Alignment.center,
      child: TextButton(
        onPressed: _handleForgotPassword,
        child: Text(_strings.forgotPassword),
      ),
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
    FocusScope.of(context).unfocus();

    setState(() {
      _isFormSubmitted = true;
    });

    if (_formKey.currentState?.validate() ?? false) {
      // Giriş işlemi daha sonra eklenecek.
    }
  }

  void _handleRegister() {
    // Kayıt ekranı daha sonra bağlanacak.
  }
  void _handleForgotPassword() {
    // Navigasyon daha sonra eklenecek.
  }
  AutovalidateMode get _validationMode {
    if (_isFormSubmitted) {
      return AutovalidateMode.onUserInteraction;
    } else {
      return AutovalidateMode.disabled;
    }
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
