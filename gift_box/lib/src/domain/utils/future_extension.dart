import 'dart:async' as async;

extension FutureExtension on Future<void> {
  /// Like [async.unawaited], but usable in a cascade.
  void unawaited() => async.unawaited(this);
}
