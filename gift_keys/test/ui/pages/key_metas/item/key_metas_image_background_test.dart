import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/pages/key_metas/item/key_metas_image_background.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final fileSystem = MemoryFileSystem.test();

  Widget build(File image, {Brightness brightness = .light}) => MaterialApp(
    theme: ThemeData(brightness: brightness),
    // Offstage skips painting, so the missing file is never decoded.
    home: Offstage(
      child: KeyMetasImageBackground(image: image, child: const SizedBox()),
    ),
  );

  DecorationImage decorationImage(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(KeyMetasImageBackground, skipOffstage: false),
        matching: find.byType(DecoratedBox, skipOffstage: false),
      ),
    );

    return (box.decoration as BoxDecoration).image!;
  }

  testWidgets('shows the new image when the file changes.', (tester) async {
    await tester.pumpWidget(build(fileSystem.file('1.jpg')));
    await tester.pumpWidget(build(fileSystem.file('2.jpg')));

    final image = decorationImage(tester).image as FileImage;
    expect(image.file.path, endsWith('2.jpg'));
  });

  testWidgets('darkens the image only in dark mode.', (tester) async {
    final image = fileSystem.file('1.jpg');

    await tester.pumpWidget(build(image));
    expect(decorationImage(tester).colorFilter, isNull);

    await tester.pumpWidget(build(image, brightness: .dark));
    // MaterialApp animates the theme change.
    await tester.pumpAndSettle();
    expect(
      decorationImage(tester).colorFilter,
      ColorFilter.mode(Colors.black.withValues(alpha: 0.2), .darken),
    );
  });
}
