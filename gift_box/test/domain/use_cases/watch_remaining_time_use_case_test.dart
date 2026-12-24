import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/domain.dart';

void main() {
  // testWidgets fakes the timers and fails if one is still pending at the end.
  testWidgets('emits immediately, then every second until cancelled.', (
    tester,
  ) async {
    final start = DateTime(2025);
    var now = start;
    final remaining = <Duration>[];

    final subscription = WatchRemainingTimeUseCase(
      Clock(() => now),
    ).call(start.add(const Duration(seconds: 10))).listen(remaining.add);
    await tester.pump();
    expect(remaining, const [Duration(seconds: 10)]);

    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    unawaited(subscription.cancel());
    await tester.pump(const Duration(seconds: 1));

    expect(remaining, const [Duration(seconds: 10), Duration(seconds: 9)]);
  });
}
