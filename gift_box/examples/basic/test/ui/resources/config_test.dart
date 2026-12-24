import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_basic/ui/resources/config.dart';

void main() {
  test('Android routes the configured AID to the app.', () {
    final service = File(
      'android/app/src/main/res/xml/apduservice.xml',
    ).readAsStringSync();
    final aids = RegExp(
      '<aid-filter android:name="([^"]+)"',
    ).allMatches(service).map((match) => match[1]);

    expect(aids, contains(Config.aid));
  });
}
