import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/src/ui/widgets/status_bar_shade.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('keeps white status bar icons readable on a white photo.', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800)
      ..padding = const FakeViewPadding(top: 24);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: ColoredBox(color: Colors.white, child: StatusBarShade()),
      ),
    );
    final page = tester.element(find.byType(StatusBarShade));
    final pixels = (await tester.runAsync(() async {
      final image = await captureImage(page);
      return await image.toByteData().whenComplete(image.dispose);
    }))!;
    int brightnessAt(int y) => pixels.getUint8(y * 400 * 4);

    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
    // White has a contrast of 4.5:1 on #767676, and less on lighter grays.
    expect(brightnessAt(0), lessThanOrEqualTo(0x76));
    expect(brightnessAt(23), lessThanOrEqualTo(0x76));
    expect(brightnessAt(400), 0xff, reason: 'The photo stays clear.');
  });
}
