sealed class DebouncerError {
  const DebouncerError();
}

final class DebouncerDisposedError extends DebouncerError {
  const DebouncerDisposedError();
}
