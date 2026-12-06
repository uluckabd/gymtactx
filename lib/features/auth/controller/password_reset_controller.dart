import 'dart:async';

import 'package:flutter/foundation.dart';

enum ResetCodeResult { invalidLength, incorrect, verified }

class PasswordResetController {
  PasswordResetController({DateTime Function()? now})
    : _now = now ?? DateTime.now,
      _send = null,
      _verify = null,
      _resetPassword = null;

  PasswordResetController.withOperations({
    required Future<void> Function(String email) send,
    required Future<bool> Function(String email, String code) verify,
    required Future<void> Function(String email, String password) resetPassword,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       _send = send,
       _verify = verify,
       _resetPassword = resetPassword;

  static const codeLength = 6;
  static const resendSeconds = 60;
  static const _demoCode = '123456';

  final DateTime Function() _now;
  final Future<void> Function(String)? _send;
  final Future<bool> Function(String, String)? _verify;
  final Future<void> Function(String, String)? _resetPassword;
  int _revision = 0;

  bool get usesDemoPasswordReset => _resetPassword == null;

  Future<String?> requestCode(String email) async {
    final send = _send;
    if (send == null) return sendCode();
    final revision = _revision;
    await send(email);
    if (revision == _revision) _startCountdown();
    return null;
  }

  Future<ResetCodeResult> verifyCode(String email, String code) async {
    final verifyRemote = _verify;
    if (verifyRemote == null) return verify(code);
    if (code.length != codeLength) return ResetCodeResult.invalidLength;
    return await verifyRemote(email, code)
        ? ResetCodeResult.verified
        : ResetCodeResult.incorrect;
  }

  Future<void> changePassword(String email, String password) async {
    final resetPassword = _resetPassword;
    if (resetPassword != null) await resetPassword(email, password);
  }

  final _secondsRemaining = ValueNotifier<int>(0);
  Timer? _timer;
  DateTime? _deadline;

  ValueListenable<int> get secondsRemaining => _secondsRemaining;

  String sendCode() {
    _startCountdown();
    return _demoCode;
  }

  void _startCountdown() {
    _stopCountdown();
    _deadline = _now().add(const Duration(seconds: resendSeconds));
    _secondsRemaining.value = resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), _updateCountdown);
  }

  String? resendCode() => _secondsRemaining.value == 0 ? sendCode() : null;

  ResetCodeResult verify(String code) {
    if (code.length != codeLength) return ResetCodeResult.invalidLength;
    return code == _demoCode
        ? ResetCodeResult.verified
        : ResetCodeResult.incorrect;
  }

  void reset() {
    _revision++;
    _stopCountdown();
    _secondsRemaining.value = 0;
  }

  void _updateCountdown(Timer timer) {
    final deadline = _deadline;
    if (deadline == null || !identical(timer, _timer)) {
      timer.cancel();
      return;
    }

    final milliseconds = deadline.difference(_now()).inMilliseconds;
    _secondsRemaining.value = (milliseconds / 1000).ceil().clamp(
      0,
      resendSeconds,
    );
    if (_secondsRemaining.value == 0) _stopCountdown();
  }

  void _stopCountdown() {
    _timer?.cancel();
    _timer = null;
    _deadline = null;
  }

  void dispose() {
    _revision++;
    _stopCountdown();
    _secondsRemaining.dispose();
  }
}
