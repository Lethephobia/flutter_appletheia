import 'result.dart';

sealed class Option<T> {
  const Option();

  bool get isSome;
  bool get isNone;

  bool isSomeAnd(bool Function(T value) predicate);

  bool isNoneOr(bool Function(T value) predicate);

  T expect(String message);

  T unwrap();

  T unwrapOr(T defaultValue);

  T unwrapOrElse(T Function() onNone);

  Option<U> map<U>(U Function(T value) toValue);

  Option<T> inspect(void Function(T value) onSome);

  U mapOr<U>(U defaultValue, U Function(T value) toValue);

  U mapOrElse<U>(U Function() onNone, U Function(T value) toValue);

  Result<T, E> okOr<E>(E err);

  Result<T, E> okOrElse<E>(E Function() onNone);

  Option<U> and<U>(Option<U> other);

  Option<U> andThen<U>(Option<U> Function(T value) toOption);

  Option<T> filter(bool Function(T value) predicate);

  Option<T> or(Option<T> other);

  Option<T> orElse(Option<T> Function() onNone);

  Option<T> xor(Option<T> other);

  Option<(T, U)> zip<U>(Option<U> other);
}

final class None<T> extends Option<T> {
  const None();

  @override
  bool get isSome => false;

  @override
  bool get isNone => true;

  @override
  bool isSomeAnd(bool Function(T value) predicate) => false;

  @override
  bool isNoneOr(bool Function(T value) predicate) => true;

  @override
  T expect(String message) {
    throw StateError(message);
  }

  @override
  T unwrap() {
    throw StateError('called `Option.unwrap()` on a `None` value');
  }

  @override
  T unwrapOr(T defaultValue) => defaultValue;

  @override
  T unwrapOrElse(T Function() onNone) => onNone();

  @override
  Option<U> map<U>(U Function(T value) toValue) => None<U>();

  @override
  Option<T> inspect(void Function(T value) onSome) => this;

  @override
  U mapOr<U>(U defaultValue, U Function(T value) toValue) => defaultValue;

  @override
  U mapOrElse<U>(U Function() onNone, U Function(T value) toValue) => onNone();

  @override
  Result<T, E> okOr<E>(E err) => Err<T, E>(err);

  @override
  Result<T, E> okOrElse<E>(E Function() onNone) => Err<T, E>(onNone());

  @override
  Option<U> and<U>(Option<U> other) => None<U>();

  @override
  Option<U> andThen<U>(Option<U> Function(T value) toOption) => None<U>();

  @override
  Option<T> filter(bool Function(T value) predicate) => this;

  @override
  Option<T> or(Option<T> other) => other;

  @override
  Option<T> orElse(Option<T> Function() onNone) => onNone();

  @override
  Option<T> xor(Option<T> other) => other.isSome ? other : this;

  @override
  Option<(T, U)> zip<U>(Option<U> other) => None<(T, U)>();

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other.runtimeType == runtimeType && other is None<T>;
  }

  @override
  int get hashCode => runtimeType.hashCode;
}

final class Some<T> extends Option<T> {
  const Some(this.value);

  final T value;

  @override
  bool get isSome => true;

  @override
  bool get isNone => false;

  @override
  bool isSomeAnd(bool Function(T value) predicate) => predicate(value);

  @override
  bool isNoneOr(bool Function(T value) predicate) => predicate(value);

  @override
  T expect(String message) => value;

  @override
  T unwrap() => value;

  @override
  T unwrapOr(T defaultValue) => value;

  @override
  T unwrapOrElse(T Function() onNone) => value;

  @override
  Option<U> map<U>(U Function(T value) toValue) => Some<U>(toValue(value));

  @override
  Option<T> inspect(void Function(T value) onSome) {
    onSome(value);
    return this;
  }

  @override
  U mapOr<U>(U defaultValue, U Function(T value) toValue) => toValue(value);

  @override
  U mapOrElse<U>(U Function() onNone, U Function(T value) toValue) =>
      toValue(value);

  @override
  Result<T, E> okOr<E>(E err) => Ok<T, E>(value);

  @override
  Result<T, E> okOrElse<E>(E Function() onNone) => Ok<T, E>(value);

  @override
  Option<U> and<U>(Option<U> other) => other;

  @override
  Option<U> andThen<U>(Option<U> Function(T value) toOption) => toOption(value);

  @override
  Option<T> filter(bool Function(T value) predicate) =>
      predicate(value) ? this : None<T>();

  @override
  Option<T> or(Option<T> other) => this;

  @override
  Option<T> orElse(Option<T> Function() onNone) => this;

  @override
  Option<T> xor(Option<T> other) => other.isSome ? None<T>() : this;

  @override
  Option<(T, U)> zip<U>(Option<U> other) => switch (other) {
    Some<U>(value: final otherValue) => Some<(T, U)>((value, otherValue)),
    None<U>() => None<(T, U)>(),
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other.runtimeType == runtimeType &&
        other is Some<T> &&
        value == other.value;
  }

  @override
  int get hashCode => Object.hash(runtimeType, value);
}
