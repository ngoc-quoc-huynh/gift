import 'dart:async';

import 'package:clock/clock.dart';

/// A countdown based on the current clock time.
class const WatchRemainingTimeUseCase([final Clock _clock = const Clock()]) {
  /// Emits the time until [target] immediately and then every second.
  ///
  /// Values become negative after [target]. Cancel the subscription to stop
  /// the timer.
  Stream<Duration> call(DateTime target) => Stream.multi((controller) {
    void emitRemaining() => controller.add(target.difference(_clock.now()));

    emitRemaining();
    final timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => emitRemaining(),
    );
    controller.onCancel = timer.cancel;
  });
}
