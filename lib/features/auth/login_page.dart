import 'package:flutter/material.dart';
import 'package:gymtactx/features/notifications/controller/notification_controller.dart';

import '../../product/animation/app_page_transition.dart';
import '../../product/animation/fade_slide_animation.dart';
import '../../product/animation/scale_tap_animation.dart';
import '../../product/language/app_strings.dart';
import '../../product/widgets/app_password_field.dart';
import '../main/main_page.dart';
import 'member_register_page.dart';
import 'reset_password_page.dart';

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
  bool _isNavigating = false;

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

  // Giriş formu

  Widget _buildForm() {
    return Form(
      key: _formKey,
      autovalidateMode: _validationMode,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FadeSlideAnimation(child: _buildHeader()),

          SizedBox(height: _sectionSpacing),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 100),
            child: _buildUsernameField(),
          ),

          SizedBox(height: _inputSpacing),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 200),
            child: _buildPasswordField(),
          ),

          SizedBox(height: _sectionSpacing),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 300),
            child: _buildLoginButton(),
          ),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 350),
            child: _buildForgotPasswordButton(),
          ),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 400),
            child: _buildRegisterButton(),
          ),
        ],
      ),
    );
  }

  // Başlık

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

  // Kullanıcı adı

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

  // Şifre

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

  // Giriş butonu

  Widget _buildLoginButton() {
    return ScaleTapAnimation(
      enabled: !_isNavigating,
      child: SizedBox(
        height: _buttonHeight,
        child: ElevatedButton(
          onPressed: _isNavigating ? null : _handleLogin,
          child: Text(_strings.login),
        ),
      ),
    );
  }

  // Kayıt butonu

  Widget _buildRegisterButton() {
    return Center(
      child: ScaleTapAnimation(
        enabled: !_isNavigating,
        child: TextButton(
          onPressed: _isNavigating ? null : _handleRegister,
          child: Text(_strings.register),
        ),
      ),
    );
  }

  // Şifremi unuttum butonu

  Widget _buildForgotPasswordButton() {
    return Center(
      child: ScaleTapAnimation(
        enabled: !_isNavigating,
        child: TextButton(
          onPressed: _isNavigating ? null : _handleForgotPassword,
          child: Text(_strings.forgotPassword),
        ),
      ),
    );
  }

  // Klavye işlemleri

  void _focusPasswordField(String value) {
    _passwordFocusNode.requestFocus();
  }

  void _submitPassword(String value) {
    _handleLogin();
  }

  // Form doğrulama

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

  // Giriş işlemi

  void _handleLogin() {
    if (_isNavigating) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isFormSubmitted = true;
    });

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _isNavigating = true;
    });

    void _openMainPage() {
      NotificationController.instance.initializeDemoNotifications();

      Navigator.of(context).pushReplacement(
        AppPageTransition<void>(
          page: const MainPage(),
          beginOffset: const Offset(0, 0.04),
        ),
      );
    }
  }

  // Ana sayfaya geçiş

  void _openMainPage() {
    Navigator.of(context).pushReplacement(
      AppPageTransition<void>(
        page: const MainPage(),
        beginOffset: const Offset(0, 0.04),
      ),
    );
  }

  // Kayıt ekranına geçiş

  Future<void> _handleRegister() async {
    if (_isNavigating) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isNavigating = true;
    });

    try {
      await Navigator.of(
        context,
      ).push(AppPageTransition<void>(page: const MemberRegisterPage()));
    } finally {
      if (mounted) {
        setState(() {
          _isNavigating = false;
        });
      }
    }
  }

  // Şifre sıfırlama ekranına geçiş

  Future<void> _handleForgotPassword() async {
    if (_isNavigating) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isNavigating = true;
    });

    try {
      await Navigator.of(
        context,
      ).push(AppPageTransition<void>(page: const ResetPasswordPage()));
    } finally {
      if (mounted) {
        setState(() {
          _isNavigating = false;
        });
      }
    }
  }

  // Doğrulama modu

  AutovalidateMode get _validationMode {
    return _isFormSubmitted
        ? AutovalidateMode.onUserInteraction
        : AutovalidateMode.disabled;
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
