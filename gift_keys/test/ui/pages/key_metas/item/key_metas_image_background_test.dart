import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/pages/key_metas/item/key_metas_image_background.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows the current image.', (tester) async {
    final fileSystem = MemoryFileSystem.test();

    Widget build(File image) => MaterialApp(
      // Offstage skips painting, so the missing file is never decoded.
      home: Offstage(
        child: KeyMetasImageBackground(image: image, child: const SizedBox()),
      ),
    );

    await tester.pumpWidget(build(fileSystem.file('1.jpg')));
    await tester.pumpWidget(build(fileSystem.file('2.jpg')));

    final box = tester.widget<DecoratedBox>(
      find.byType(DecoratedBox, skipOffstage: false).first,
    );
    final image = (box.decoration as BoxDecoration).image!.image as FileImage;
    expect(image.file.path, endsWith('2.jpg'));
  });
}
