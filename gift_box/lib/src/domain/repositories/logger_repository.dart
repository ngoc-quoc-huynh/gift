abstract interface class LoggerRepository {
  const LoggerRepository();

  void logException(
    String message, {
    required Exception exception,
    StackTrace? stackTrace,
  });

  /// Logs an unexpected error, e.g. a bug.
  void logError(
    String message, {
    required Object error,
    StackTrace? stackTrace,
  });

  void logInfo(String message);

  void logWarning(String message);
}
