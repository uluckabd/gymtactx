import 'dart:async';

import 'package:flutter/foundation.dart';

enum ResetCodeResult { invalidLength, incorrect, verified }

class PasswordResetController {
  PasswordResetController({DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const codeLength = 6;
  static const resendSeconds = 60;
  static const _demoCode = '123456';

  final DateTime Function() _now;
  final _secondsRemaining = ValueNotifier<int>(0);
  Timer? _timer;
  DateTime? _deadline;

  ValueListenable<int> get secondsRemaining => _secondsRemaining;

  String sendCode() {
    _stopCountdown();
    _deadline = _now().add(const Duration(seconds: resendSeconds));
    _secondsRemaining.value = resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), _updateCountdown);
    return _demoCode;
  }

  String? resendCode() => _secondsRemaining.value == 0 ? sendCode() : null;

  ResetCodeResult verify(String code) {
    if (code.length != codeLength) return ResetCodeResult.invalidLength;
    return code == _demoCode
        ? ResetCodeResult.verified
        : ResetCodeResult.incorrect;
  }

  void reset() {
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
    _stopCountdown();
    _secondsRemaining.dispose();
  }
}
