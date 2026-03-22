import 'package:appletheia_monad/appletheia_monad.dart';
import 'package:appletheia_presentation/appletheia_presentation.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AwaitableDebouncer', () {
    test('run cancels the previous pending request', () {
      fakeAsync((async) {
        final debouncer = AwaitableDebouncer<String, String>(
          duration: const Duration(milliseconds: 300),
        );

        final first = debouncer.run(() => Ok<String, String>('stale'));
        final second = debouncer.run(() => Ok<String, String>('latest'));

        Result<String, AwaitableDebouncerError<String>>? secondResult;
        Result<String, AwaitableDebouncerError<String>>? firstResult;

        first.then((value) {
          firstResult = value;
        });
        second.then((value) {
          secondResult = value;
        });

        async.flushMicrotasks();
        expect(
          firstResult,
          isA<Err<String, AwaitableDebouncerError<String>>>(),
        );
        expect(
          (firstResult as Err<String, AwaitableDebouncerError<String>>).error,
          isA<AwaitableDebouncerCanceledError<String>>(),
        );

        async.elapse(const Duration(milliseconds: 300));
        async.flushMicrotasks();

        expect(
          secondResult,
          Ok<String, AwaitableDebouncerError<String>>('latest'),
        );
      });
    });

    test('run wraps action err values', () {
      fakeAsync((async) {
        final debouncer = AwaitableDebouncer<void, String>(
          duration: const Duration(milliseconds: 300),
        );

        Result<void, AwaitableDebouncerError<String>>? result;

        debouncer.run(() => Err<void, String>('boom')).then((value) {
          result = value;
        });

        async.elapse(const Duration(milliseconds: 300));
        async.flushMicrotasks();

        expect(result, isA<Err<void, AwaitableDebouncerError<String>>>());
        final error =
            (result as Err<void, AwaitableDebouncerError<String>>).error;
        expect(error, isA<AwaitableDebouncerActionError<String>>());
        expect((error as AwaitableDebouncerActionError<String>).error, 'boom');
      });
    });

    test('run wraps thrown errors', () {
      fakeAsync((async) {
        final debouncer = AwaitableDebouncer<void, String>(
          duration: const Duration(milliseconds: 300),
        );

        Result<void, AwaitableDebouncerError<String>>? result;

        debouncer
            .run(() {
              throw StateError('boom');
            })
            .then((value) {
              result = value;
            });

        async.elapse(const Duration(milliseconds: 300));
        async.flushMicrotasks();

        expect(result, isA<Err<void, AwaitableDebouncerError<String>>>());
        expect(
          (result as Err<void, AwaitableDebouncerError<String>>).error,
          isA<AwaitableDebouncerUnhandledError<String>>(),
        );
      });
    });

    test('dispose resolves the pending request with a disposed error', () {
      fakeAsync((async) {
        final debouncer = AwaitableDebouncer<String, String>(
          duration: const Duration(milliseconds: 300),
        );

        Result<String, AwaitableDebouncerError<String>>? result;

        debouncer.run(() => Ok<String, String>('never')).then((value) {
          result = value;
        });

        debouncer.dispose();
        async.flushMicrotasks();

        expect(result, isA<Err<String, AwaitableDebouncerError<String>>>());
        expect(
          (result as Err<String, AwaitableDebouncerError<String>>).error,
          isA<AwaitableDebouncerDisposedError<String>>(),
        );
      });
    });

    test('run after dispose returns a disposed error', () {
      fakeAsync((async) {
        final debouncer = AwaitableDebouncer<String, String>(
          duration: const Duration(milliseconds: 300),
        );
        debouncer.dispose();

        Result<String, AwaitableDebouncerError<String>>? result;

        debouncer.run(() => Ok<String, String>('never')).then((value) {
          result = value;
        });

        async.flushMicrotasks();

        expect(result, isA<Err<String, AwaitableDebouncerError<String>>>());
        expect(
          (result as Err<String, AwaitableDebouncerError<String>>).error,
          isA<AwaitableDebouncerDisposedError<String>>(),
        );
      });
    });
  });
}
