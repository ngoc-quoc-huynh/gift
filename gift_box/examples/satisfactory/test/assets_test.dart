import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/gift_box.dart';

void main() {
  test('bundles photos for the countdown.', () async {
    TestWidgetsFlutterBinding.ensureInitialized();

    final repository = BundleCarouselImageRepository(
      rootBundle,
      ConsoleLoggerRepository.pretty(),
    );

    expect(await repository.loadPaths(), isNotEmpty);
  });
}
