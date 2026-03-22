import 'dart:async';

import 'package:appletheia_monad/appletheia_monad.dart';

import 'awaitable_debouncer_error.dart';

final class AwaitableDebouncerPendingOperation<T, E> {
  final Completer<Result<T, AwaitableDebouncerError<E>>> _completer =
      Completer<Result<T, AwaitableDebouncerError<E>>>();

  Future<Result<T, AwaitableDebouncerError<E>>> get future => _completer.future;

  void complete(Result<T, AwaitableDebouncerError<E>> result) {
    if (!_completer.isCompleted) {
      _completer.complete(result);
    }
  }

  void completeCanceled() {
    complete(
      Err<T, AwaitableDebouncerError<E>>(
        const AwaitableDebouncerCanceledError(),
      ),
    );
  }

  void completeDisposed() {
    complete(
      Err<T, AwaitableDebouncerError<E>>(
        const AwaitableDebouncerDisposedError(),
      ),
    );
  }
}
