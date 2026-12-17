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
}
