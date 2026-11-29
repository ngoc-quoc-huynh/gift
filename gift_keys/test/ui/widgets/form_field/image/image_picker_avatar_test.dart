import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_avatar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('shows a missing file without throwing.', (tester) async {
    final file = MemoryFileSystem().file('missing.webp');

    await tester.pumpWidget(
      MaterialApp(
        home: ImagePickerAvatar.selected(file: file, onImagePicked: () {}),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(CircleAvatar), findsOneWidget);
  });
}
