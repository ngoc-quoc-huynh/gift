import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/src/ui/utils/image_extension.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('matches Flutter color selection on a multicolored crop.', () async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawColor(Colors.blue, .src)
      ..drawRect(
        const Rect.fromLTWH(0, 0, 42, 112),
        Paint()..color = Colors.red,
      )
      ..drawRect(
        const Rect.fromLTWH(42, 0, 30, 112),
        Paint()..color = Colors.lime,
      );
    final picture = recorder.endRecording();
    addTearDown(picture.dispose);
    final image = picture.toImageSync(112, 112);
    addTearDown(image.dispose);
    // Identical rows give the crop and full image the same color distribution.
    final png = await image.toByteData(format: .png);
    final expected = await ColorScheme.fromImageProvider(
      provider: MemoryImage(png!.buffer.asUint8List()),
      brightness: .dark,
      dynamicSchemeVariant: .neutral,
    );

    expect(await image.readMutedColors(const Size.square(112)), (
      background: expected.primaryContainer,
      foreground: expected.onPrimaryContainer,
    ));
  });
}
