import 'dart:async';

import 'package:clock/clock.dart';

/// Emits the time left until the target now and then every second.
class const WatchRemainingTimeUseCase([final Clock _clock = const Clock()]) {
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
