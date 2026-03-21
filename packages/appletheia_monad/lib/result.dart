import 'option.dart';

sealed class Result<T, E> {
  const Result();

  bool get isOk;
  bool get isErr;

  bool isOkAnd(bool Function(T value) predicate);

  bool isErrAnd(bool Function(E error) predicate);

  Option<T> ok();

  Option<E> err();

  Result<U, E> map<U>(U Function(T value) toValue);

  U mapOr<U>(U defaultValue, U Function(T value) toValue);

  U mapOrElse<U>(U Function(E error) onErr, U Function(T value) toValue);

  Result<T, F> mapErr<F>(F Function(E error) toErr);

  Result<T, E> inspect(void Function(T value) onOk);

  Result<T, E> inspectErr(void Function(E error) onErr);

  T expect(String message);

  T unwrap();

  E expectErr(String message);

  E unwrapErr();

  Result<U, E> and<U>(Result<U, E> result);

  Result<U, E> andThen<U>(Result<U, E> Function(T value) toResult);

  Result<T, F> or<F>(Result<T, F> result);

  Result<T, F> orElse<F>(Result<T, F> Function(E error) toResult);

  T unwrapOr(T defaultValue);

  T unwrapOrElse(T Function(E error) onErr);
}

final class Ok<T, E> extends Result<T, E> {
  const Ok(this.value);

  final T value;

  @override
  bool get isOk => true;

  @override
  bool get isErr => false;

  @override
  bool isOkAnd(bool Function(T value) predicate) => predicate(value);

  @override
  bool isErrAnd(bool Function(E error) predicate) => false;

  @override
  Option<T> ok() => Some(value);

  @override
  Option<E> err() => None<E>();

  @override
  Result<U, E> map<U>(U Function(T value) toValue) => Ok<U, E>(toValue(value));

  @override
  U mapOr<U>(U defaultValue, U Function(T value) toValue) => toValue(value);

  @override
  U mapOrElse<U>(U Function(E error) onErr, U Function(T value) toValue) =>
      toValue(value);

  @override
  Result<T, F> mapErr<F>(F Function(E error) toErr) => Ok<T, F>(value);

  @override
  Result<T, E> inspect(void Function(T value) onOk) {
    onOk(value);
    return this;
  }

  @override
  Result<T, E> inspectErr(void Function(E error) onErr) => this;

  @override
  T expect(String message) => value;

  @override
  T unwrap() => value;

  @override
  E expectErr(String message) {
    throw StateError('$message: $value');
  }

  @override
  E unwrapErr() {
    throw StateError('called `Result.unwrapErr()` on an `Ok` value: $value');
  }

  @override
  Result<U, E> and<U>(Result<U, E> result) => result;

  @override
  Result<U, E> andThen<U>(Result<U, E> Function(T value) toResult) =>
      toResult(value);

  @override
  Result<T, F> or<F>(Result<T, F> result) => Ok<T, F>(value);

  @override
  Result<T, F> orElse<F>(Result<T, F> Function(E error) toResult) =>
      Ok<T, F>(value);

  @override
  T unwrapOr(T defaultValue) => value;

  @override
  T unwrapOrElse(T Function(E error) onErr) => value;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other.runtimeType == runtimeType &&
        other is Ok<T, E> &&
        value == other.value;
  }

  @override
  int get hashCode => Object.hash(runtimeType, value);
}

final class Err<T, E> extends Result<T, E> {
  const Err(this.error);

  final E error;

  @override
  bool get isOk => false;

  @override
  bool get isErr => true;

  @override
  bool isOkAnd(bool Function(T value) predicate) => false;

  @override
  bool isErrAnd(bool Function(E error) predicate) => predicate(error);

  @override
  Option<T> ok() => None<T>();

  @override
  Option<E> err() => Some(error);

  @override
  Result<U, E> map<U>(U Function(T value) toValue) => Err<U, E>(error);

  @override
  U mapOr<U>(U defaultValue, U Function(T value) toValue) => defaultValue;

  @override
  U mapOrElse<U>(U Function(E error) onErr, U Function(T value) toValue) =>
      onErr(error);

  @override
  Result<T, F> mapErr<F>(F Function(E error) toErr) => Err<T, F>(toErr(error));

  @override
  Result<T, E> inspect(void Function(T value) onOk) => this;

  @override
  Result<T, E> inspectErr(void Function(E error) onErr) {
    onErr(error);
    return this;
  }

  @override
  T expect(String message) {
    throw StateError('$message: $error');
  }

  @override
  T unwrap() {
    throw StateError('called `Result.unwrap()` on an `Err` value: $error');
  }

  @override
  E expectErr(String message) => error;

  @override
  E unwrapErr() => error;

  @override
  Result<U, E> and<U>(Result<U, E> result) => Err<U, E>(error);

  @override
  Result<U, E> andThen<U>(Result<U, E> Function(T value) toResult) =>
      Err<U, E>(error);

  @override
  Result<T, F> or<F>(Result<T, F> result) => result;

  @override
  Result<T, F> orElse<F>(Result<T, F> Function(E error) toResult) =>
      toResult(error);

  @override
  T unwrapOr(T defaultValue) => defaultValue;

  @override
  T unwrapOrElse(T Function(E error) onErr) => onErr(error);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other.runtimeType == runtimeType &&
        other is Err<T, E> &&
        error == other.error;
  }

  @override
  int get hashCode => Object.hash(runtimeType, error);
}
