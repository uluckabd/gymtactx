import '../session/app_session.dart';
import 'package:gymtactx/features/auth/controller/password_reset_controller.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/features/auth/widget/auth_action_button.dart';
import 'package:gymtactx/features/auth/widget/auth_text_field.dart';
import 'package:gymtactx/product/validation/form_validators.dart';
import 'package:gymtactx/product/theme/app_semantic_colors.dart';
import 'package:flutter/services.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';

import '../../../product/language/app_strings.dart';
import '../../../product/widgets/app_password_field.dart';

enum _ResetStep { email, verification, password }

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _strings = const AppStrings();

  final _pageController = PageController();

  final _emailFormKey = GlobalKey<FormState>();
  final _passwordFormKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _emailFocusNode = FocusNode();
  final _codeFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  final _resetController = PasswordResetController();
  final _codeError = ValueNotifier<String?>(null);

  final double _horizontalPadding = 24;
  final double _inputSpacing = 16;
  final double _sectionSpacing = 24;
  final double _buttonHeight = 52;

  final Duration _animationDuration = AppAnimationDuration.pageTransition;
  static const _codeLength = PasswordResetController.codeLength;

  _ResetStep _currentStep = _ResetStep.email;

  bool _isEmailSubmitted = false;
  bool _isPasswordSubmitted = false;
  bool _isChangingStep = false;
  bool _isRequesting = false;
  final _sessionGeneration = AppSession.shared.generation;

  bool get _isCurrent =>
      mounted && AppSession.shared.isCurrent(_sessionGeneration);

  Future<void> _runAuthAction(Future<void> Function() action) async {
    if (_isRequesting || !_isCurrent) return;
    _isRequesting = true;
    try {
      await action();
    } catch (_) {
      if (_isCurrent) _showMessage(_strings.authRequestFailed);
    } finally {
      _isRequesting = false;
    }
  }

  String get _email => _emailController.text.trim();

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody());
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text(_strings.resetPasswordTitle),
      leading: IconButton(
        onPressed: _handleBack,
        icon: const Icon(Icons.arrow_back_ios_new),
      ),
    );
  }

  Widget _buildBody() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
        child: Column(
          children: [
            _StepIndicator(
              currentStep: _currentStep.index,
              stepCount: _ResetStep.values.length,
              duration: _animationDuration,
            ),
            Expanded(child: _buildPageView()),
          ],
        ),
      ),
    );
  }

  Widget _buildPageView() {
    return PageView(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildEmailStep(),
        _buildVerificationStep(),
        _buildPasswordStep(),
      ],
    );
  }

  // 1. Aşama: E-posta adresi

  Widget _buildEmailStep() {
    return _ResetStepContent(
      icon: Icons.email_outlined,
      title: _strings.resetEmailTitle,
      description: _strings.resetEmailDescription,
      child: Form(
        key: _emailFormKey,
        autovalidateMode: validateAfterSubmit(_isEmailSubmitted),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildEmailField(),
            SizedBox(height: _sectionSpacing),
            _buildActionButton(_strings.sendCode, _handleSendCode),
            _buildTextButton(_strings.backToLogin, _handleBackToLogin),
          ],
        ),
      ),
    );
  }

  Widget _buildEmailField() {
    return AuthTextField(
      controller: _emailController,
      focusNode: _emailFocusNode,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.email],
      validator: _validateEmail,
      onSubmitted: _submitEmail,
      hintText: _strings.email,
      icon: Icons.email_outlined,
    );
  }

  // 2. Aşama: Doğrulama kodu

  Widget _buildVerificationStep() {
    return _ResetStepContent(
      icon: Icons.verified_user_outlined,
      title: _strings.verificationTitle,
      description: _strings.verificationDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _VerificationCodeField(
            controller: _codeController,
            focusNode: _codeFocusNode,
            codeLength: _codeLength,
            errorMessage: _codeError,
            onChanged: _clearCodeError,
            onSubmitted: _submitCode,
          ),
          SizedBox(height: _inputSpacing),
          _buildResendButton(),
          SizedBox(height: _sectionSpacing),
          _buildActionButton(_strings.verifyCode, _handleVerifyCode),
          _buildTextButton(_strings.changeEmail, _handleChangeEmail),
        ],
      ),
    );
  }

  Widget _buildResendButton() {
    return ValueListenableBuilder<int>(
      valueListenable: _resetController.secondsRemaining,
      builder: _buildResendContent,
    );
  }

  Widget _buildResendContent(BuildContext context, int seconds, Widget? child) {
    if (seconds > 0) {
      return Text(
        _strings.resendCountdownLabel(_formatRemainingTime(seconds)),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      );
    } else {
      return _buildTextButton(_strings.resendCode, _handleResendCode);
    }
  }

  // 3. Aşama: Yeni şifre

  Widget _buildPasswordStep() {
    return _ResetStepContent(
      icon: Icons.lock_reset,
      title: _strings.newPasswordTitle,
      description: _strings.newPasswordDescription,
      child: AutofillGroup(
        onDisposeAction: AutofillContextAction.cancel,
        child: Form(
          key: _passwordFormKey,
          autovalidateMode: validateAfterSubmit(_isPasswordSubmitted),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildNewPasswordField(),
              SizedBox(height: _inputSpacing),
              _buildConfirmPasswordField(),
              SizedBox(height: _sectionSpacing),
              _buildActionButton(_strings.resetPassword, _handleResetPassword),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNewPasswordField() {
    return AppPasswordField(
      controller: _passwordController,
      focusNode: _passwordFocusNode,
      hintText: _strings.newPassword,
      prefixIcon: Icons.lock_outline,
      validator: _validatePassword,
      autofillHints: const [AutofillHints.newPassword],
      textInputAction: TextInputAction.next,
      onSubmitted: _focusConfirmPassword,
    );
  }

  Widget _buildConfirmPasswordField() {
    return AppPasswordField(
      controller: _confirmPasswordController,
      focusNode: _confirmPasswordFocusNode,
      hintText: _strings.confirmPassword,
      prefixIcon: Icons.lock_outline,
      validator: _validateConfirmPassword,
      textInputAction: TextInputAction.done,
      onSubmitted: _submitPassword,
    );
  }

  // Sayfaya özel ortak butonlar

  Widget _buildActionButton(String title, VoidCallback onPressed) {
    return AuthActionButton(
      title: title,
      onPressed: onPressed,
      height: _buttonHeight,
      width: double.infinity,
    );
  }

  Widget _buildTextButton(String title, VoidCallback onPressed) {
    return AuthActionButton.text(title: title, onPressed: onPressed);
  }

  // Form doğrulama işlemleri

  String? _validateEmail(String? value) => validateEmail(
    value,
    requiredMessage: _strings.emailRequired,
    invalidMessage: _strings.invalidEmail,
  );

  String? _validatePassword(String? value) =>
      validateRequired(value, _strings.passwordRequired);

  String? _validateConfirmPassword(String? value) {
    final requiredError = validateRequired(value, _strings.passwordRequired);
    if (requiredError != null) return requiredError;
    if (value != _passwordController.text) {
      return _strings.passwordsDoNotMatch;
    } else {
      return null;
    }
  }

  // Klavye ve focus işlemleri

  void _submitEmail(String value) {
    _handleSendCode();
  }

  void _submitCode(String value) {
    _handleVerifyCode();
  }

  void _submitPassword(String value) {
    _handleResetPassword();
  }

  void _focusConfirmPassword(String value) {
    _confirmPasswordFocusNode.requestFocus();
  }

  // Aşama geçişleri

  Future<void> _goToStep(_ResetStep step) async {
    if (!mounted ||
        !_pageController.hasClients ||
        _isChangingStep ||
        step == _currentStep) {
      return;
    }

    _isChangingStep = true;

    FocusScope.of(context).unfocus();

    setState(() {
      _currentStep = step;
    });

    try {
      if (MediaQuery.disableAnimationsOf(context)) {
        _pageController.jumpToPage(step.index);
        return;
      }

      await _pageController.animateToPage(
        step.index,
        duration: _animationDuration,
        curve: AppAnimationCurve.smooth,
      );
    } finally {
      _isChangingStep = false;
    }
  }

  Future<void> _handleSendCode() async {
    if (_isChangingStep || _currentStep != _ResetStep.email) {
      return;
    }

    FocusScope.of(context).unfocus();

    if (!_isEmailSubmitted) {
      setState(() {
        _isEmailSubmitted = true;
      });
    }

    if (_emailFormKey.currentState?.validate() ?? false) {
      _codeController.clear();
      _codeError.value = null;

      await _runAuthAction(() async {
        final demoCode = await _resetController.requestCode(_email);
        if (!_isCurrent) return;
        await _goToStep(_ResetStep.verification);
        if (_isCurrent && demoCode != null) {
          _showMessage(_strings.demoCodeMessage(demoCode));
        }
      });
    }
  }

  Future<void> _handleVerifyCode() async {
    if (_isChangingStep || _currentStep != _ResetStep.verification) {
      return;
    }

    FocusScope.of(context).unfocus();

    final String code = _codeController.text;

    await _runAuthAction(() async {
      final result = await _resetController.verifyCode(_email, code);
      if (!_isCurrent) return;
      switch (result) {
        case ResetCodeResult.invalidLength:
          _codeError.value = _strings.invalidVerificationCode;
        case ResetCodeResult.incorrect:
          _codeError.value = _strings.incorrectVerificationCode;
        case ResetCodeResult.verified:
          _codeError.value = null;
          await _goToStep(_ResetStep.password);
      }
    });
  }

  Future<void> _handleResetPassword() async {
    if (_isChangingStep || _currentStep != _ResetStep.password) return;

    FocusScope.of(context).unfocus();

    if (!_isPasswordSubmitted) {
      setState(() {
        _isPasswordSubmitted = true;
      });
    }

    if (_passwordFormKey.currentState?.validate() ?? false) {
      await _runAuthAction(() async {
        await _resetController.changePassword(_email, _passwordController.text);
        if (!_isCurrent) return;
        _showMessage(
          _resetController.usesDemoPasswordReset
              ? _strings.demoResetSuccess
              : _strings.passwordResetSuccess,
        );
      });
    }
  }

  void _clearCodeError(String value) {
    _codeError.value = null;
  }

  // Geri dönüş işlemleri

  void _handleBack() {
    if (_isChangingStep || _isRequesting) return;

    switch (_currentStep) {
      case _ResetStep.email:
        _handleBackToLogin();
        break;

      case _ResetStep.verification:
        _handleChangeEmail();
        break;

      case _ResetStep.password:
        _goToStep(_ResetStep.verification);
        break;
    }
  }

  void _handleChangeEmail() {
    if (_isChangingStep || _currentStep != _ResetStep.verification) return;

    _resetController.reset();

    _codeController.clear();
    _codeError.value = null;

    _passwordController.clear();
    _confirmPasswordController.clear();

    _isPasswordSubmitted = false;

    _goToStep(_ResetStep.email);
  }

  void _handleBackToLogin() {
    if (_isChangingStep || _currentStep != _ResetStep.email) return;

    FocusScope.of(context).unfocus();

    Navigator.of(context).pop();
  }

  // Geri sayım işlemleri

  String _formatRemainingTime(int seconds) {
    final String minutes = (seconds ~/ 60).toString().padLeft(2, '0');

    final String remainingSeconds = (seconds % 60).toString().padLeft(2, '0');

    return '$minutes:$remainingSeconds';
  }

  Future<void> _handleResendCode() async {
    if (_isChangingStep ||
        _currentStep != _ResetStep.verification ||
        _resetController.secondsRemaining.value > 0) {
      return;
    }
    await _runAuthAction(() async {
      final demoCode = await _resetController.requestCode(_email);
      if (!_isCurrent) return;
      _codeController.clear();
      _codeError.value = null;
      if (demoCode != null) _showMessage(_strings.demoCodeMessage(demoCode));
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _resetController.dispose();

    _pageController.dispose();

    _emailController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();

    _emailFocusNode.dispose();
    _codeFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();

    _codeError.dispose();

    super.dispose();
  }
}

// Sayfaya özel aşama göstergesi

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({
    required this.currentStep,
    required this.stepCount,
    required this.duration,
  });

  final int currentStep;
  final int stepCount;
  final Duration duration;

  final double _indicatorHeight = 4;
  final double _indicatorSpacing = 4;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(
        stepCount,
        (index) => _buildIndicator(context, index),
      ),
    );
  }

  Widget _buildIndicator(BuildContext context, int index) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: _indicatorSpacing),
        child: AnimatedContainer(
          duration: duration,
          height: _indicatorHeight,
          decoration: BoxDecoration(
            color: _getIndicatorColor(context, index),
            borderRadius: BorderRadius.circular(_indicatorHeight),
          ),
        ),
      ),
    );
  }

  Color _getIndicatorColor(BuildContext context, int index) {
    final colorScheme = Theme.of(context).colorScheme;

    if (index <= currentStep) {
      return colorScheme.primary;
    } else {
      return colorScheme.outlineVariant;
    }
  }
}

// Üç aşamada kullanılan ortak sayfa tasarımı

class _ResetStepContent extends StatelessWidget {
  const _ResetStepContent({
    required this.icon,
    required this.title,
    required this.description,
    required this.child,
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget child;

  final double _iconContainerSize = 90;
  final double _iconSize = 42;
  final double _sectionSpacing = 24;
  final double _textSpacing = 12;
  final double _iconBackgroundOpacity = 0.12;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FadeSlideAnimation(child: _buildHeader(context)),

            SizedBox(height: _sectionSpacing),

            FadeSlideAnimation(
              delay: const Duration(milliseconds: 120),
              child: child,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        _buildIcon(context),
        SizedBox(height: _sectionSpacing),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        SizedBox(height: _textSpacing),
        Text(
          description,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildIcon(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return SizedBox.square(
      dimension: _iconContainerSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: primaryColor.withValues(alpha: _iconBackgroundOpacity),
              ),
            ),
          ),
          Icon(icon, color: primaryColor, size: _iconSize),
        ],
      ),
    );
  }
}

// Altı haneli doğrulama kodu alanı

class _VerificationCodeField extends StatelessWidget {
  const _VerificationCodeField({
    required this.controller,
    required this.focusNode,
    required this.codeLength,
    required this.errorMessage,
    required this.onChanged,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final int codeLength;

  final ValueNotifier<String?> errorMessage;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  final _strings = const AppStrings();

  final double _cellHeight = 56;
  final double _cellSpacing = 4;
  final double _cellRadius = 12;
  final double _errorSpacing = 8;

  @override
  Widget build(BuildContext context) {
    return Column(children: [_buildCodeInput(), _buildErrorMessage()]);
  }

  Widget _buildCodeInput() {
    return SizedBox(
      height: _cellHeight,
      child: Stack(
        children: [
          Positioned.fill(child: ExcludeSemantics(child: _buildCodeCells())),
          Positioned.fill(child: _buildTextField()),
        ],
      ),
    );
  }

  Widget _buildTextField() {
    return Opacity(
      opacity: 0,
      alwaysIncludeSemantics: true,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        autofillHints: const [AutofillHints.oneTimeCode],
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        showCursor: false,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(codeLength),
        ],
        decoration: InputDecoration(
          hintText: _strings.verificationTitle,
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildCodeCells() {
    return AnimatedBuilder(
      animation: Listenable.merge([controller, focusNode, errorMessage]),
      builder: _buildCells,
    );
  }

  Widget _buildCells(BuildContext context, Widget? child) {
    return Row(
      children: List.generate(
        codeLength,
        (index) => _buildCodeCell(context, index),
      ),
    );
  }

  Widget _buildCodeCell(BuildContext context, int index) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: _cellSpacing),
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.fast,
          curve: AppAnimationCurve.standard,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(_cellRadius),
            border: Border.all(color: _getBorderColor(context, index)),
          ),
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.counter,
            child: Text(
              _getDigit(index),
              key: ValueKey(_getDigit(index)),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
        ),
      ),
    );
  }

  String _getDigit(int index) {
    final String code = controller.text;

    if (index < code.length) {
      return code[index];
    } else {
      return '';
    }
  }

  Color _getBorderColor(BuildContext context, int index) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    if (focusNode.hasFocus && index == controller.text.length) {
      return colorScheme.primary;
    } else if (errorMessage.value != null) {
      return colorScheme.error;
    } else if (index < controller.text.length) {
      return colorScheme.primary;
    } else {
      return theme.controlOutline;
    }
  }

  Widget _buildErrorMessage() {
    return ValueListenableBuilder<String?>(
      valueListenable: errorMessage,
      builder: _buildErrorContent,
    );
  }

  Widget _buildErrorContent(
    BuildContext context,
    String? message,
    Widget? child,
  ) {
    if (message == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: _errorSpacing),
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.error,
        ),
      ),
    );
  }
}
