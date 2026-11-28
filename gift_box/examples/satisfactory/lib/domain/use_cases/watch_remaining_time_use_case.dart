import 'dart:async';

import 'package:clock/clock.dart';

/// Emits the time left until the target now and then every second.
class WatchRemainingTimeUseCase {
  const WatchRemainingTimeUseCase(this._clock);

  final Clock _clock;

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
