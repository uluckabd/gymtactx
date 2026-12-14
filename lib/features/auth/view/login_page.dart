import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/features/auth/data/demo_account.dart';
import 'package:gymtactx/features/auth/session/demo_mode_scope.dart';
import 'package:gymtactx/features/auth/widget/auth_action_button.dart';
import 'package:gymtactx/features/auth/widget/auth_text_field.dart';
import 'package:gymtactx/product/validation/form_validators.dart';
import 'package:gymtactx/features/auth/view/reset_password_page.dart';
import 'package:gymtactx/features/coach/main/view/coach_main_page.dart';

import '../../../product/animation/app_page_transition.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/language/app_strings.dart';
import '../../../product/widgets/app_password_field.dart';
import '../../main/view/main_page.dart';
import 'member_register_page.dart';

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
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();

    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();

    super.dispose();
  }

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
    return AuthTextField(
      controller: _usernameController,
      focusNode: _usernameFocusNode,
      textInputAction: TextInputAction.next,
      autofillHints: const [AutofillHints.username],
      onSubmitted: _focusPasswordField,
      validator: _validateUsername,
      hintText: _strings.username,
      icon: Icons.person_outline,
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
    return AuthActionButton(
      title: _strings.login,
      onPressed: _isNavigating ? null : _handleLogin,
      height: _buttonHeight,
    );
  }

  // Kayıt butonu

  Widget _buildRegisterButton() {
    return AuthActionButton.text(
      title: _strings.register,
      onPressed: _isNavigating ? null : _handleRegister,
    );
  }

  // Şifremi unuttum butonu

  Widget _buildForgotPasswordButton() {
    return AuthActionButton.text(
      title: _strings.forgotPassword,
      onPressed: _isNavigating ? null : _handleForgotPassword,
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

  String? _validateUsername(String? value) =>
      validateRequired(value, _strings.usernameRequired);

  String? _validatePassword(String? value) =>
      validateRequired(value, _strings.passwordRequired);

  // Giriş işlemi

  void _handleLogin() {
    if (_isNavigating) {
      return;
    }

    FocusScope.of(context).unfocus();

    if (!_isFormSubmitted) {
      setState(() {
        _isFormSubmitted = true;
      });
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final username = _usernameController.text.trim();
    final account = DemoAccount.find(username);
    final demoMode = DemoModeScope.enabledOf(context);
    final messenger = ScaffoldMessenger.of(context)..removeCurrentSnackBar();
    if (!demoMode || account == null ||
        !account.matchesPassword(_passwordController.text)) {
      messenger.showSnackBar(
        SnackBar(content: Text(_strings.invalidLoginCredentials)),
      );
      return;
    }

    setState(() {
      _isNavigating = true;
    });

    _openMainPage(account);
  }

  // Ana sayfaya geçiş

  void _openMainPage(DemoAccount account) {
    final session = AppSession.shared;
    session.startDemo(account.username);
    final page = switch (session.demoRole) {
      DemoAccountRole.coach => CoachMainPage(
        gymId: session.identity!.gymId,
        coachId: DemoAccount.coachId,
      ),
      DemoAccountRole.member => const MainPage(),
      null => throw StateError('Missing authenticated demo role'),
    };

    Navigator.of(context).pushReplacement(
      AppPageTransition<void>(page: page, beginOffset: const Offset(0, 0.04)),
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

  AutovalidateMode get _validationMode => validateAfterSubmit(_isFormSubmitted);
}
