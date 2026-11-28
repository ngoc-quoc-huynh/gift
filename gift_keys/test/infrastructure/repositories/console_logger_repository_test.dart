import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/infrastructure/repositories/console_logger_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

// ignore_for_file: missing-test-assertion, verify is sufficient.

void main() {
  final logger = MockLogger();
  final repository = ConsoleLoggerRepository(logger);

  group('logError', () {
    test('logs at error level.', () {
      final error = StateError('bug');
      repository.logError(
        'message',
        error: error,
        stackTrace: StackTrace.empty,
      );

      verify(
        () => logger.e('message', error: error, stackTrace: StackTrace.empty),
      );
    });
  });

  group('logInfo', () {
    test('logs at info level.', () {
      repository.logInfo('message');
      verify(() => logger.i('message'));
    });
  });

  group('logWarning', () {
    test('logs at warning level.', () {
      repository.logWarning('message');
      verify(() => logger.w('message'));
    });
  });
}
