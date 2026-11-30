import 'dart:async';

import 'package:file/file.dart';
import 'package:file/memory.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/widgets/form_field/image/image_picker_avatar.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final fileSystem = MemoryFileSystem();
  final first = fileSystem.file('first.webp')..createSync();
  final second = fileSystem.file('second.webp')..createSync();

  Widget build(
    File? file, {
    VoidCallback? onImagePicked,
    ThemeData? theme,
    bool isPicking = false,
  }) => MaterialApp(
    theme: theme,
    home: Center(
      child: ImagePickerAvatar(
        file: file,
        isPicking: isPicking,
        onImagePicked: onImagePicked ?? () {},
      ),
    ),
  );

  ImageProvider? backgroundImage(WidgetTester tester) =>
      tester.widget<CircleAvatar>(find.byType(CircleAvatar)).backgroundImage;

  testWidgets('shows an icon without a file.', (tester) async {
    await tester.pumpWidget(build(null));

    expect(find.byIcon(Icons.image), findsOneWidget);
    expect(backgroundImage(tester), isNull);
  });

  testWidgets('shows the file decoded at the avatar size.', (tester) async {
    await tester.pumpWidget(build(first));

    final image = backgroundImage(tester)! as ResizeImage;
    expect(image.imageProvider, FileImage(first));
    expect(image.width, (100 * tester.view.devicePixelRatio).toInt());
    expect(find.byIcon(Icons.image), findsNothing);
  });

  testWidgets('shows a new file.', (tester) async {
    await tester.pumpWidget(build(first));
    await tester.pumpWidget(build(second));

    final image = backgroundImage(tester)! as ResizeImage;
    expect(image.imageProvider, FileImage(second));
  });

  testWidgets('shows a spinner while picking.', (tester) async {
    await tester.pumpWidget(build(first, isPicking: true));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byIcon(Icons.image), findsNothing);
  });

  for (final (description, file) in [
    ('without a file', null),
    ('with a file', first),
  ]) {
    testWidgets('calls onImagePicked on a tap anywhere in the circle '
        '$description.', (tester) async {
      var taps = 0;
      await tester.pumpWidget(build(file, onImagePicked: () => taps++));

      // Inside the circle of radius 50, but away from the centered icon.
      await tester.tapAt(
        tester.getCenter(find.byType(CircleAvatar)) + const Offset(30, 30),
      );

      expect(taps, 1);
    });
  }

  group('evicts the decoded image', () {
    Future<Object> cache(WidgetTester tester) async {
      final image = backgroundImage(tester)!;
      final key = await image.obtainKey(.empty);
      imageCache.putIfAbsent(
        key,
        () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
      );

      return key;
    }

    tearDown(() => imageCache.clear());

    testWidgets('when the file changes.', (tester) async {
      await tester.pumpWidget(build(first));
      final key = await cache(tester);

      await tester.pumpWidget(build(second));
      await tester.pump();

      expect(imageCache.statusForKey(key).untracked, isTrue);
    });

    testWidgets('only when the path changes, not the File.', (
      tester,
    ) async {
      await tester.pumpWidget(build(first));
      final key = await cache(tester);

      await tester.pumpWidget(build(fileSystem.file(first.path)));
      await tester.pump();

      expect(imageCache.statusForKey(key).pending, isTrue);
    });

    testWidgets('only when the size changes, not the theme.', (tester) async {
      await tester.pumpWidget(build(first));
      final key = await cache(tester);

      await tester.pumpWidget(build(first, theme: ThemeData.dark()));
      // Let the theme animation finish.
      await tester.pump(const Duration(seconds: 1));

      expect(imageCache.statusForKey(key).pending, isTrue);
    });

    testWidgets('when the pixel ratio changes.', (tester) async {
      await tester.pumpWidget(build(first));
      final key = await cache(tester);

      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pump();

      expect(imageCache.statusForKey(key).untracked, isTrue);
      final image = backgroundImage(tester)! as ResizeImage;
      expect(image.width, 200);
    });

    testWidgets('when disposed.', (tester) async {
      await tester.pumpWidget(build(first));
      final key = await cache(tester);

      await tester.pumpWidget(const SizedBox());
      await tester.pump();

      expect(imageCache.statusForKey(key).untracked, isTrue);
    });
  });

  testWidgets('shows a missing file without throwing.', (tester) async {
    await tester.pumpWidget(build(fileSystem.file('missing.webp')));

    expect(tester.takeException(), isNull);
    expect(find.byType(CircleAvatar), findsOneWidget);
  });
}
