import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/gift_box.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final logger = MockLogger();
  final repository = ConsoleLoggerRepository(logger);

  tearDown(() => reset(logger));

  test('logError logs at error level.', () {
    final error = StateError('bug');
    repository.logError('message', error: error, stackTrace: .empty);

    verify(
      () => logger.e('message', error: error, stackTrace: .empty),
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

  group('pretty', () {
    final repository = ConsoleLoggerRepository.pretty();

    test('keeps the throw site of an error.', () {
      final StackTrace stackTrace;
      try {
        _throwError();
      } on FormatException catch (_, trace) {
        stackTrace = trace;
      }

      final output = _capturePrints(
        () => repository.logError(
          'Failed.',
          error: const FormatException('Failed.'),
          stackTrace: stackTrace,
        ),
      );

      expect(output, contains('_throwError'));
    });

    test('shows the caller instead of itself.', () {
      final output = _capturePrints(() => repository.logInfo('Info.'));

      expect(output, contains('console_logger_repository_test.dart'));
      expect(output, isNot(contains('console_logger_repository.dart')));
    });
  });
}

Never _throwError() => throw const FormatException('Failed.');

String _capturePrints(void Function() body) {
  final lines = <String>[];
  runZoned(
    body,
    zoneSpecification: ZoneSpecification(
      print: (_, _, _, line) => lines.add(line),
    ),
  );

  return lines.join('\n');
}
