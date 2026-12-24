/// The app's log.
///
/// Messages and errors must not contain AIDs, PINs, APDU payloads, or other
/// user data.
abstract interface class LoggerRepository {
  /// Logs a caught exception or an unexpected error, e.g. a bug.
  void logError(
    String message, {
    required Object error,
    StackTrace? stackTrace,
  });

  /// Records a routine event, such as a change in app state.
  void logInfo(String message);

  /// Records an unexpected condition the app can recover from.
  void logWarning(String message);
}
