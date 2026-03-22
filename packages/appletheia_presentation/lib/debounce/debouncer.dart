import 'dart:async';

import 'package:appletheia_monad/appletheia_monad.dart';

import 'debouncer_error.dart';

class Debouncer {
  Debouncer({required this.duration});

  final Duration duration;
  Timer? _timer;
  bool _isDisposed = false;

  Result<void, DebouncerError> run(FutureOr<void> Function() action) {
    if (_isDisposed) {
      return Err<void, DebouncerError>(const DebouncerDisposedError());
    }

    _timer?.cancel();
    _timer = Timer(duration, () {
      unawaited(Future<void>.sync(action));
    });

    return Ok<void, DebouncerError>(null);
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _isDisposed = true;
  }
}
