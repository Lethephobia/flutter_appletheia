import 'package:appletheia_monad/appletheia_monad.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Option', () {
    test('Some exposes its value and state helpers', () {
      final option = Some<int>(42);

      expect(option.isSome, isTrue);
      expect(option.isNone, isFalse);
      expect(option.isSomeAnd((value) => value > 40), isTrue);
      expect(option.isSomeAnd((value) => value > 50), isFalse);
      expect(option.isNoneOr((value) => value == 42), isTrue);
      expect(option.expect('unreachable'), 42);
      expect(option.unwrap(), 42);
    });

    test('None reports absence', () {
      final option = None<int>();

      expect(option.isSome, isFalse);
      expect(option.isNone, isTrue);
      expect(option.isSomeAnd((value) => true), isFalse);
      expect(option.isNoneOr((value) => false), isTrue);
      expect(() => option.expect('missing value'), throwsA(isA<StateError>()));
      expect(() => option.unwrap(), throwsA(isA<StateError>()));
    });

    test('Some(null) remains distinct from None', () {
      final some = Some<String?>(null);
      final none = None<String?>();

      expect(some.isSome, isTrue);
      expect(some.unwrap(), isNull);
      expect(some, isNot(equals(none)));
    });

    test('unwrapOr and unwrapOrElse provide fallbacks', () {
      expect(Some<int>(10).unwrapOr(20), 10);
      expect(None<int>().unwrapOr(20), 20);

      expect(Some<int>(5).unwrapOrElse(() => 99), 5);
      expect(None<int>().unwrapOrElse(() => 99), 99);
    });

    test('map, mapOr, and mapOrElse transform values', () {
      expect(Some<int>(2).map((value) => value * 2), Some<int>(4));
      expect(None<int>().map((value) => value * 2), None<int>());

      expect(Some<int>(3).mapOr(0, (value) => value + 1), 4);
      expect(None<int>().mapOr(7, (value) => value + 1), 7);

      expect(Some<int>(1).mapOrElse(() => -1, (value) => value + 2), 3);
      expect(None<int>().mapOrElse(() => -1, (value) => value + 2), -1);
    });

    test('inspect executes only for Some', () {
      var inspectedValue = 0;
      var inspectionCount = 0;

      Some<int>(9).inspect((value) {
        inspectedValue = value;
        inspectionCount += 1;
      });
      None<int>().inspect((_) => inspectionCount += 10);

      expect(inspectedValue, 9);
      expect(inspectionCount, 1);
    });

    test('okOr and okOrElse lift to Result with arbitrary error types', () {
      final ok = Some<String>('data').okOr('error');
      final err = None<String>().okOr('missing');
      final lazyErr = None<String>().okOrElse(() => 404);

      expect(ok, Ok<String, String>('data'));
      expect(err, Err<String, String>('missing'));
      expect(lazyErr, Err<String, int>(404));
    });

    test('and, andThen chain correctly', () {
      expect(Some<int>(1).and(Some<String>('value')), Some<String>('value'));
      expect(Some<int>(1).and(None<String>()), None<String>());
      expect(None<int>().and(Some<String>('value')), None<String>());

      expect(
        Some<int>(2).andThen((value) => Some<int>(value * 3)),
        Some<int>(6),
      );
      expect(
        Some<int>(
          2,
        ).andThen((value) => value.isEven ? Some<int>(value) : None<int>()),
        Some<int>(2),
      );
      expect(None<int>().andThen((value) => Some<int>(value * 2)), None<int>());
    });

    test('filter keeps matching values', () {
      expect(Some<int>(4).filter((value) => value.isEven), Some<int>(4));
      expect(Some<int>(5).filter((value) => value.isEven), None<int>());
      expect(None<int>().filter((value) => true), None<int>());
    });

    test('or and orElse return fallbacks', () {
      expect(Some<int>(1).or(Some<int>(2)), Some<int>(1));
      expect(None<int>().or(Some<int>(2)), Some<int>(2));

      expect(Some<int>(3).orElse(() => Some<int>(4)), Some<int>(3));
      expect(None<int>().orElse(() => Some<int>(4)), Some<int>(4));
    });

    test('xor returns value when only one is Some', () {
      expect(Some<int>(1).xor(None<int>()), Some<int>(1));
      expect(None<int>().xor(Some<int>(2)), Some<int>(2));
      expect(Some<int>(1).xor(Some<int>(2)), None<int>());
      expect(None<int>().xor(None<int>()), None<int>());
    });

    test('zip combines values when both are Some', () {
      final zipped = Some<int>(1).zip(Some<String>('a'));
      final noneLeft = None<int>().zip(Some<String>('a'));
      final noneRight = Some<int>(1).zip(None<String>());

      expect(zipped, Some<(int, String)>((1, 'a')));
      expect(noneLeft, None<(int, String)>());
      expect(noneRight, None<(int, String)>());
    });
  });
}
