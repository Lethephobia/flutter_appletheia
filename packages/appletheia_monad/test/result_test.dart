import 'package:appletheia_monad/appletheia_monad.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result', () {
    test('Ok state exposes value and Rust-like helpers', () {
      final result = Ok<int, String>(10);

      expect(result.isOk, isTrue);
      expect(result.isErr, isFalse);
      expect(result.isOkAnd((value) => value.isEven), isTrue);
      expect(result.isErrAnd((error) => error.isNotEmpty), isFalse);
      expect(result.ok(), Some<int>(10));
      expect(result.err(), None<String>());
      expect(result.expect('unreachable'), 10);
      expect(result.unwrap(), 10);
      expect(() => result.expectErr('should fail'), throwsA(isA<StateError>()));
      expect(() => result.unwrapErr(), throwsA(isA<StateError>()));
    });

    test('Err state exposes error and Rust-like helpers', () {
      final result = Err<int, String>('invalid');

      expect(result.isOk, isFalse);
      expect(result.isErr, isTrue);
      expect(result.isOkAnd((value) => value > 0), isFalse);
      expect(result.isErrAnd((error) => error.startsWith('inv')), isTrue);
      expect(result.ok(), None<int>());
      expect(result.err(), Some<String>('invalid'));
      expect(() => result.expect('needs ok'), throwsA(isA<StateError>()));
      expect(() => result.unwrap(), throwsA(isA<StateError>()));
      expect(result.expectErr('message'), 'invalid');
      expect(result.unwrapErr(), 'invalid');
    });

    test('ok() preserves nullable success values', () {
      final result = Ok<String?, String>(null);

      expect(result.isOk, isTrue);
      expect(result.ok(), Some<String?>(null));
      expect(result.err(), None<String>());
    });

    test('map, mapOr, and mapOrElse transform Ok values', () {
      final ok = Ok<int, String>(4);
      final err = Err<int, String>('boom');

      expect(ok.map((value) => value * 2), Ok<int, String>(8));
      expect(err.map((value) => value * 2), Err<int, String>('boom'));

      expect(ok.mapOr(0, (value) => value + 1), 5);
      expect(err.mapOr(0, (value) => value + 1), 0);

      expect(ok.mapOrElse((error) => -1, (value) => value - 2), 2);
      expect(err.mapOrElse((error) => error.length, (value) => value - 2), 4);
    });

    test('mapErr transforms arbitrary error values', () {
      final err = Err<int, String>('bad');
      final mapped = err.mapErr((error) => error.length);

      expect(mapped, Err<int, int>(3));
    });

    test('inspect and inspectErr run for matching states only', () {
      var okInspections = 0;
      var errInspections = 0;

      Ok<String, String>('value')
          .inspect((value) {
            expect(value, 'value');
            okInspections += 1;
          })
          .inspectErr((error) {
            errInspections += 10;
          });

      Err<String, String>('oops')
          .inspect((value) {
            okInspections += 10;
          })
          .inspectErr((error) {
            expect(error, 'oops');
            errInspections += 1;
          });

      expect(okInspections, 1);
      expect(errInspections, 1);
    });

    test('and and andThen propagate errors and values correctly', () {
      final ok = Ok<int, String>(2);
      final err = Err<int, String>('error');

      expect(ok.and(Ok<String, String>('next')), Ok<String, String>('next'));
      expect(ok.and(Err<String, String>('stop')), Err<String, String>('stop'));
      expect(
        err.and(Ok<String, String>('never')),
        Err<String, String>('error'),
      );

      expect(
        ok.andThen((value) => Ok<String, String>('value: $value')),
        Ok<String, String>('value: 2'),
      );
      expect(
        ok.andThen((value) => Err<String, String>('stop')),
        Err<String, String>('stop'),
      );
      expect(
        err.andThen((value) => Ok<String, String>('never')),
        Err<String, String>('error'),
      );
    });

    test('or and orElse select fallback on Err', () {
      final ok = Ok<int, String>(5);
      final err = Err<int, String>('bad');
      final replacement = Ok<int, int>(7);

      expect(ok.or(replacement), Ok<int, int>(5));
      expect(err.or(replacement), replacement);

      expect(ok.orElse((error) => Ok<int, int>(error.length)), Ok<int, int>(5));
      expect(
        err.orElse((error) => Ok<int, int>(error.length)),
        Ok<int, int>(3),
      );
    });

    test('unwrapOr and unwrapOrElse provide defaults', () {
      final ok = Ok<int, String>(9);
      final err = Err<int, String>('fail');

      expect(ok.unwrapOr(0), 9);
      expect(err.unwrapOr(0), 0);

      expect(ok.unwrapOrElse((error) => -1), 9);
      expect(err.unwrapOrElse((error) => error.length), 4);
    });
  });
}
