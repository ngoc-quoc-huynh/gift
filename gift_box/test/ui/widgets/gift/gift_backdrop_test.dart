import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/src/ui/utils/countdown_colors.dart';
import 'package:gift_box/src/ui/widgets/gift/gift_backdrop.dart';
import 'package:material_ui/material_ui.dart';

import '../../../utils.dart';

void main() {
  // The copy is as wide as the screen. The photos are only 9 px wide.
  final softCopy = find.byWidgetPredicate(
    (widget) => widget is RawImage && widget.image?.width == 400,
  );
  final front = find.byType(StatefulBuilder);
  final colors = <CountdownColors>[];

  setUpAll(() async {
    serveAssets({
      'meadow.webp': await createImage(Colors.blue, ground: Colors.orange),
      'orange.webp': await createImage(Colors.orange),
      'large.webp': await createImage(Colors.orange, size: 900),
    });
  });

  setUp(colors.clear);

  Future<void> pumpBackdrop(WidgetTester tester, String? photo) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        home: GiftBackdrop(
          photo: photo,
          builder: (_, photoColors) {
            colors.add(photoColors);
            return StatefulBuilder(
              builder: (_, _) => const SizedBox.shrink(),
            );
          },
        ),
      ),
    );
  }

  Future<ui.Image> waitForSoftCopy(WidgetTester tester) async {
    await pumpUntil(tester, 'the soft copy', () => tester.any(softCopy));
    return tester.widget<RawImage>(softCopy).image!;
  }

  CountdownColors themeColors(WidgetTester tester) =>
      muted(ColorScheme.of(tester.element(front)).primary);

  testWidgets('fades in the soft copy once it is drawn.', (tester) async {
    double opacity() => tester
        .widget<FadeTransition>(
          find
              .ancestor(of: softCopy, matching: find.byType(FadeTransition))
              .first,
        )
        .opacity
        .value;
    await pumpBackdrop(tester, 'orange.webp');

    await waitForSoftCopy(tester);
    expect(opacity(), 0);

    await tester.pump(const Duration(milliseconds: 350));
    expect(opacity(), inExclusiveRange(0, 1));

    await tester.pump(const Duration(milliseconds: 350));
    expect(opacity(), 1);
  });

  testWidgets('passes on the colors of the photo.', (tester) async {
    await pumpBackdrop(tester, 'meadow.webp');
    final theme = themeColors(tester);
    expect(colors, [theme]);

    final orange = muted(Colors.orange);
    await pumpUntil(tester, 'the photo colors', () => colors.last == orange);
    expect(colors.toSet(), {theme, orange});
  });

  testWidgets('stays plain without a photo.', (tester) async {
    await pumpBackdrop(tester, null);
    await tester.pumpAndSettle();

    expect(colors.toSet(), {themeColors(tester)});
    expect(softCopy, findsNothing);
  });

  testWidgets('keeps what stands in front when the photo arrives.', (
    tester,
  ) async {
    await pumpBackdrop(tester, 'orange.webp');
    final state = tester.state(front);

    await waitForSoftCopy(tester);
    final orange = muted(Colors.orange);
    await pumpUntil(tester, 'the photo colors', () => colors.last == orange);

    expect(tester.state(front), same(state));
  });

  testWidgets('decodes the photo no taller than the screen.', (tester) async {
    await pumpBackdrop(tester, 'large.webp');
    await waitForSoftCopy(tester);

    final photo = find.descendant(
      of: find.byType(Image),
      matching: find.byType(RawImage),
    );
    expect(tester.widget<RawImage>(photo).image!.height, 800);
  });

  testWidgets('draws the soft copy again for another size.', (tester) async {
    await pumpBackdrop(tester, 'orange.webp');
    final first = await waitForSoftCopy(tester);
    expect(first.height, 800);

    tester.view.physicalSize = const Size(400, 700);
    ui.Image copy() => tester.widget<RawImage>(softCopy).image!;
    await pumpUntil(tester, 'the new soft copy', () => copy() != first);

    expect(copy().height, 700);
    expect(first.debugDisposed, isTrue);
  });

  testWidgets('releases the soft copy when it is removed.', (tester) async {
    await pumpBackdrop(tester, 'orange.webp');
    final copy = await waitForSoftCopy(tester);

    await tester.pumpWidget(const SizedBox.shrink());

    expect(copy.debugDisposed, isTrue);
  });
}
