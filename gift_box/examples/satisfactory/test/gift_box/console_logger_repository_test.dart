import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/gift_box.dart';
import 'package:mocktail/mocktail.dart';

import '../mocks.dart';

void main() {
  final logger = MockLogger();
  final repository = ConsoleLoggerRepository(logger);

  tearDown(() => reset(logger));

  test('logException logs at error level.', () {
    const exception = FormatException('bad');
    repository.logException(
      'message',
      exception: exception,
      stackTrace: StackTrace.empty,
    );

    verify(
      () => logger.e('message', error: exception, stackTrace: StackTrace.empty),
    ).called(1);
  });

  test('logError logs at error level.', () {
    final error = StateError('bug');
    repository.logError('message', error: error, stackTrace: StackTrace.empty);

    verify(
      () => logger.e('message', error: error, stackTrace: StackTrace.empty),
    ).called(1);
  });

  test('logInfo logs at info level.', () {
    repository.logInfo('message');

    verify(() => logger.i('message')).called(1);
  });

  test('logWarning logs at warning level.', () {
    repository.logWarning('message');

    verify(() => logger.w('message')).called(1);
  });
}
