import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/src/ui/utils/image_extension.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Red and blue in the middle, and green on both sides, which a viewport of
  /// 90 × 180 cuts off.
  ui.Image drawPhoto() {
    final recorder = ui.PictureRecorder();
    Canvas(recorder)
      ..drawColor(const Color(0xff00ff00), .src)
      ..drawRect(
        const Rect.fromLTWH(45, 0, 45, 180),
        Paint()..color = const Color(0xffff0000),
      )
      ..drawRect(
        const Rect.fromLTWH(90, 0, 45, 180),
        Paint()..color = const Color(0xff0000ff),
      );
    final picture = recorder.endRecording();
    final photo = picture.toImageSync(180, 180);
    picture.dispose();
    addTearDown(photo.dispose);
    return photo;
  }

  Future<({int red, int green, int blue, int alpha}) Function(int x, int y)>
  readSoftCopy() async {
    final copy = drawPhoto().drawSoftCopy(const Size(90, 180));
    addTearDown(copy.dispose);
    final bytes = (await copy.toByteData())!;
    return (int x, int y) {
      final pixel = (y * copy.width + x) * 4;
      return (
        red: bytes.getUint8(pixel),
        green: bytes.getUint8(pixel + 1),
        blue: bytes.getUint8(pixel + 2),
        alpha: bytes.getUint8(pixel + 3),
      );
    };
  }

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

  test('draws the soft copy in the size of the screen.', () {
    final copy = drawPhoto().drawSoftCopy(const Size(90.5, 180));
    addTearDown(copy.dispose);

    expect((copy.width, copy.height), (91, 180));
  });

  test('keeps the top of the soft copy clear.', () async {
    final pixelAt = await readSoftCopy();

    expect(pixelAt(45, 36).alpha, 0);
    expect(pixelAt(45, 90).alpha, 255);
    expect(pixelAt(0, 179).alpha, 255);
    expect(pixelAt(89, 179).alpha, 255);
  });

  test('blurs only the visible part of the photo.', () async {
    final pixelAt = await readSoftCopy();

    final middle = pixelAt(45, 170);
    expect(middle.red, inInclusiveRange(96, 160));
    expect(middle.blue, inInclusiveRange(96, 160));
    expect(pixelAt(0, 170).green, lessThan(8));
  });
}
