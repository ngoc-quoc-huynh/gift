import 'dart:async' as async;

/// Support for unawaited calls in cascades like `cubit..load().unawaited()`.
extension FutureExtension on Future<void> {
  /// Marks this future as intentionally unawaited without handling errors.
  void unawaited() => async.unawaited(this);
}
