import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/use_cases/watch_remaining_time_use_case.dart';

void main() {
  // testWidgets fakes the timers and fails if one is still pending at the end.
  testWidgets('emits the remaining time every second until cancelled.', (
    tester,
  ) async {
    final start = DateTime(2025);
    var now = start;
    final remaining = <Duration>[];

    final subscription = WatchRemainingTimeUseCase(
      Clock(() => now),
    ).call(start.add(const Duration(seconds: 10))).listen(remaining.add);
    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    unawaited(subscription.cancel());
    await tester.pump(const Duration(seconds: 1));

    expect(remaining, const [Duration(seconds: 10), Duration(seconds: 9)]);
  });
}
