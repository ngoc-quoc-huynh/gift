import 'package:flutter/foundation.dart';
import 'package:gift_box/src/domain/repositories/logger_repository.dart';
import 'package:logger/logger.dart';

@immutable
final class ConsoleLoggerRepository implements LoggerRepository {
  const ConsoleLoggerRepository(this._logger);

  final Logger _logger;

  @override
  void logException(
    String message, {
    required Exception exception,
    StackTrace? stackTrace,
  }) => _logger.e(message, error: exception, stackTrace: stackTrace);

  @override
  void logError(
    String message, {
    required Object error,
    StackTrace? stackTrace,
  }) => _logger.e(message, error: error, stackTrace: stackTrace);

  @override
  void logInfo(String message) => _logger.i(message);

  @override
  void logWarning(String message) => _logger.w(message);
}
