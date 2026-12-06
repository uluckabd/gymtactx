import 'dart:async';

class SearchDebounce {
  static const delay = Duration(milliseconds: 300);
  Timer? _timer;

  void schedule(void Function() callback) {
    cancel();
    _timer = Timer(delay, () {
      _timer = null;
      callback();
    });
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}
