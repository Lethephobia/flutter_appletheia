import 'package:appletheia_monad/appletheia_monad.dart';
import 'package:appletheia_presentation/appletheia_presentation.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Debouncer', () {
    test('run completes with ok', () {
      fakeAsync((async) {
        final debouncer = Debouncer(
          duration: const Duration(milliseconds: 300),
        );

        final result = debouncer.run(() {});

        expect(result, isA<Ok<void, DebouncerError>>());
      });
    });

    test('run schedules action without waiting for completion', () {
      fakeAsync((async) {
        final debouncer = Debouncer(
          duration: const Duration(milliseconds: 300),
        );
        var completed = false;

        final result = debouncer.run(() async {
          await Future<void>.delayed(const Duration(milliseconds: 1));
          completed = true;
        });

        async.flushMicrotasks();

        expect(result, isA<Ok<void, DebouncerError>>());
        expect(completed, isFalse);

        async.elapse(const Duration(milliseconds: 300));
        async.flushMicrotasks();
        expect(completed, isFalse);

        async.elapse(const Duration(milliseconds: 1));
        async.flushMicrotasks();
        expect(completed, isTrue);
      });
    });

    test('run cancels the previous pending run', () {
      fakeAsync((async) {
        final debouncer = Debouncer(
          duration: const Duration(milliseconds: 300),
        );
        var runCount = 0;

        final firstResult = debouncer.run(() {
          runCount += 1;
        });
        final secondResult = debouncer.run(() {
          runCount += 1;
        });

        async.elapse(const Duration(milliseconds: 300));
        async.flushMicrotasks();

        expect(firstResult, isA<Ok<void, DebouncerError>>());
        expect(secondResult, isA<Ok<void, DebouncerError>>());
        expect(runCount, 1);
      });
    });

    test('run after dispose returns a disposed error', () {
      fakeAsync((async) {
        final debouncer = Debouncer(
          duration: const Duration(milliseconds: 300),
        );
        debouncer.dispose();

        final result = debouncer.run(() {});

        expect(result, isA<Err<void, DebouncerError>>());
        expect(
          (result as Err<void, DebouncerError>).error,
          isA<DebouncerDisposedError>(),
        );
      });
    });
  });
}
