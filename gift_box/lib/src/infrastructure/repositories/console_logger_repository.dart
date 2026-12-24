import 'package:gift_box/src/domain/repositories/logger_repository.dart';
import 'package:logger/logger.dart';

/// Writes the log to the console.
final class const ConsoleLoggerRepository(final Logger _logger)
    implements LoggerRepository {
  /// Creates a console logger that omits its own frames from stack traces.
  new pretty()
    : this(
        Logger(
          printer: PrettyPrinter(
            methodCount: 4,
            excludePaths: [_path],
          ),
        ),
      );

  static const _path =
      'package:gift_box/src/infrastructure/repositories/console_logger_repository.dart';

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
