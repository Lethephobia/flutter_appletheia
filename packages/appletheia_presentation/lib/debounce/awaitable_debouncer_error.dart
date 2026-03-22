sealed class AwaitableDebouncerError<E> {
  const AwaitableDebouncerError();
}

final class AwaitableDebouncerCanceledError<E>
    extends AwaitableDebouncerError<E> {
  const AwaitableDebouncerCanceledError();
}

final class AwaitableDebouncerDisposedError<E>
    extends AwaitableDebouncerError<E> {
  const AwaitableDebouncerDisposedError();
}

final class AwaitableDebouncerActionError<E>
    extends AwaitableDebouncerError<E> {
  const AwaitableDebouncerActionError(this.error);

  final E error;
}

final class AwaitableDebouncerUnhandledError<E>
    extends AwaitableDebouncerError<E> {
  const AwaitableDebouncerUnhandledError(this.error, this.stackTrace);

  final Object error;
  final StackTrace stackTrace;
}
