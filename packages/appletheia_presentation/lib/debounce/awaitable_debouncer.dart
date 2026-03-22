import 'dart:async';

import 'package:appletheia_monad/appletheia_monad.dart';

import 'awaitable_debouncer_error.dart';
import 'awaitable_debouncer_pending_operation.dart';

class AwaitableDebouncer<T, E> {
  AwaitableDebouncer({required this.duration});

  final Duration duration;
  Timer? _timer;
  AwaitableDebouncerPendingOperation<T, E>? _pendingOperation;
  bool _isDisposed = false;

  Future<Result<T, AwaitableDebouncerError<E>>> run(
    FutureOr<Result<T, E>> Function() action,
  ) {
    if (_isDisposed) {
      return Future.value(
        Err<T, AwaitableDebouncerError<E>>(
          const AwaitableDebouncerDisposedError(),
        ),
      );
    }

    _timer?.cancel();
    _pendingOperation?.completeCanceled();

    final operation = AwaitableDebouncerPendingOperation<T, E>();
    _pendingOperation = operation;

    _timer = Timer(duration, () async {
      final result = await _runAction(action);

      if (identical(_pendingOperation, operation)) {
        operation.complete(result);
        _pendingOperation = null;
      }
    });

    return operation.future;
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _isDisposed = true;
    _pendingOperation?.completeDisposed();
    _pendingOperation = null;
  }

  Future<Result<T, AwaitableDebouncerError<E>>> _runAction(
    FutureOr<Result<T, E>> Function() action,
  ) async {
    try {
      final result = await Future<Result<T, E>>.sync(action);

      return switch (result) {
        Ok<T, E>(value: final value) => Ok<T, AwaitableDebouncerError<E>>(
          value,
        ),
        Err<T, E>(error: final error) => Err<T, AwaitableDebouncerError<E>>(
          AwaitableDebouncerActionError(error),
        ),
      };
    } catch (error, stackTrace) {
      return Err<T, AwaitableDebouncerError<E>>(
        AwaitableDebouncerUnhandledError(error, stackTrace),
      );
    }
  }
}
