import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/gift_box.dart';

void main() {
  test('bundles photos for the countdown.', () async {
    TestWidgetsFlutterBinding.ensureInitialized();

    expect(
      await BundleCarouselImageRepository(rootBundle).loadPaths(),
      isNotEmpty,
    );
  });
}
