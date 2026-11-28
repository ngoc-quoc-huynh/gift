abstract interface class LoggerRepository {
  /// Logs a caught exception or an unexpected error, e.g. a bug.
  void logError(
    String message, {
    required Object error,
    StackTrace? stackTrace,
  });

  void logInfo(String message);

  void logWarning(String message);
}
