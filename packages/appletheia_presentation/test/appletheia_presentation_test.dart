import 'package:flutter_test/flutter_test.dart';

import 'package:appletheia_presentation/appletheia_presentation.dart';

void main() {
  test('exports debounce and responsive libraries', () {
    final debouncer = Debouncer(duration: const Duration(milliseconds: 100));
    final awaitableDebouncer = AwaitableDebouncer<Object, Object>(
      duration: const Duration(milliseconds: 100),
    );

    expect(debouncer.duration, const Duration(milliseconds: 100));
    expect(awaitableDebouncer.duration, const Duration(milliseconds: 100));
    expect(Breakpoint.medium.width, 600);

    debouncer.dispose();
    awaitableDebouncer.dispose();
  });
}
