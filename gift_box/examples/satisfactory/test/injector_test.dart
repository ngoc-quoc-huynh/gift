import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/injector.dart';

void main() {
  tearDown(Injector.instance.reset);

  test('setupLogger registers the logger synchronously.', () {
    Injector.setupLogger();

    expect(
      Injector.instance<LoggerRepository>(),
      isA<ConsoleLoggerRepository>(),
    );
  });

  test('The logger keeps the throw site of an error.', () {
    Injector.setupLogger();
    final StackTrace stackTrace;
    try {
      _throwError();
    } on FormatException catch (_, trace) {
      stackTrace = trace;
    }

    final output = _capturePrints(
      () => Injector.instance<LoggerRepository>().logError(
        'Failed.',
        error: const FormatException('Failed.'),
        stackTrace: stackTrace,
      ),
    );

    expect(output, contains('_throwError'));
  });

  test('The logger shows the caller instead of itself.', () {
    Injector.setupLogger();

    final output = _capturePrints(
      () => Injector.instance<LoggerRepository>().logInfo('Info.'),
    );

    expect(output, contains('injector_test.dart'));
    expect(output, isNot(contains('console_logger_repository.dart')));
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
