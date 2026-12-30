import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/src/ui/utils/countdown_colors.dart';
import 'package:gift_box/src/ui/widgets/countdown/image_carousel.dart';
import 'package:gift_box/ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

void main() {
  const rest = Duration(seconds: 5);
  const tick = Duration(milliseconds: 1);
  const pair = ImagesLoadOnSuccess(['a.webp', 'b.webp']);
  const photos = ImagesLoadOnSuccess([
    'blue.webp',
    'orange.webp',
    'broken.webp',
    'red.webp',
  ]);
  final colors = <CountdownColors>[];
  final reportedPhotos = <String>[];
  late Map<String, ByteData> assets;

  setUpAll(() async {
    assets = {
      'blue.webp': await createImage(Colors.blue),
      'orange.webp': await createImage(Colors.orange),
      'red.webp': await createImage(Colors.red),
      'meadow.webp': await createImage(Colors.blue, ground: Colors.orange),
      'large.webp': await createImage(Colors.blue, size: 300),
      'broken.webp': ByteData(1),
    };
  });

  setUp(() {
    colors.clear();
    reportedPhotos.clear();
    // All tests share one image cache.
    imageCache
      ..clear()
      ..clearLiveImages();
    serveAssets(assets);
  });

  Future<void> waitForColor(WidgetTester tester, Color color) {
    final expected = muted(color);
    return pumpUntil(
      tester,
      'muted colors for $color',
      () => colors.lastOrNull == expected,
    );
  }

  Future<void> pumpCarousel(WidgetTester tester, ImagesState state) {
    final cubit = MockImagesCubit();
    whenListen(cubit, const Stream<ImagesState>.empty(), initialState: state);
    return tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<ImagesCubit>.value(
          value: cubit,
          child: ImageCarousel(
            onColorsChanged: colors.add,
            onPhotoChanged: reportedPhotos.add,
          ),
        ),
      ),
    );
  }

  void disableAnimations(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  Future<void> swipe(WidgetTester tester, double dx) async {
    await tester.timedDrag(
      find.byType(CarouselView),
      Offset(dx, 0),
      const Duration(milliseconds: 100),
    );
    await tester.pump();
  }

  Future<Object> photoKey(WidgetTester tester, String path) {
    final context = tester.element(find.byType(ImageCarousel));
    return screenPhoto(path).obtainKey(createLocalImageConfiguration(context));
  }

  Future<void> waitForNeighbors(WidgetTester tester) async {
    final keys = [
      for (final path in ['blue.webp', 'orange.webp', 'red.webp'])
        await photoKey(tester, path),
    ];
    await pumpUntil(
      tester,
      'the photo in front and both neighbors to load',
      () =>
          imageCache.currentSize == 3 &&
          keys.every((key) => imageCache.statusForKey(key).keepAlive),
    );
  }

  testWidgets('shows the first image again after the last one.', (
    tester,
  ) async {
    await pumpCarousel(tester, pair);
    await tester.pump(rest - tick);
    expect(_findImage('a.webp'), findsOneWidget);
    expect(_findImage('b.webp'), findsNothing);
    await tester.pump(tick);
    await tester.pumpAndSettle();
    expect(_findImage('b.webp'), findsOneWidget);
    await tester.pump(rest);
    await tester.pumpAndSettle();
    expect(_findImage('a.webp'), findsOneWidget);
  });

  testWidgets('rests again after a swipe before it moves on.', (tester) async {
    await pumpCarousel(
      tester,
      const ImagesLoadOnSuccess(['a.webp', 'b.webp', 'c.webp']),
    );
    await tester.pump(rest - tick);
    await tester.fling(find.byType(CarouselView), const Offset(300, 0), 1000);
    await tester.pumpAndSettle();
    expect(_findImage('c.webp'), findsOneWidget);
    await tester.pump(rest - tick);
    expect(_findImage('c.webp'), findsOneWidget);
    await tester.pump(tick);
    await tester.pumpAndSettle();
    expect(_findImage('a.webp'), findsOneWidget);
  });

  testWidgets('rests again when the app returns before it moves on.', (
    tester,
  ) async {
    await pumpCarousel(tester, pair);
    await tester.pump(rest - tick);
    hideApp(tester);
    await tester.pump(rest);
    showApp(tester);
    await tester.pump();
    await tester.pump(rest - tick);
    expect(_findImage('b.webp'), findsNothing);
    await tester.pump(tick);
    await tester.pumpAndSettle();
    expect(_findImage('b.webp'), findsOneWidget);
  });

  testWidgets('rests while another page covers it.', (tester) async {
    await pumpCarousel(tester, pair);
    final navigator = tester.state<NavigatorState>(find.byType(Navigator))
      ..push(
        PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
      );
    await tester.pumpAndSettle();
    await tester.pump(rest);
    // The other page can send the user to the settings and back.
    hideApp(tester);
    showApp(tester);
    await tester.pump(rest);

    navigator.pop();
    await tester.pumpAndSettle();
    expect(_findImage('b.webp'), findsNothing);
    await tester.pump(rest);
    await tester.pumpAndSettle();
    expect(_findImage('b.webp'), findsOneWidget);
  });

  testWidgets('leaves no timer behind when the app returns during a slide.', (
    tester,
  ) async {
    await pumpCarousel(tester, pair);
    await tester.pump(rest);
    hideApp(tester);
    showApp(tester);
    await tester.pumpAndSettle();
    // The framework fails this test if a timer outlives the carousel.
    expect(_findImage('b.webp'), findsOneWidget);
  });

  testWidgets('cuts to the next image when animations are turned off.', (
    tester,
  ) async {
    disableAnimations(tester);
    await pumpCarousel(tester, pair);
    await tester.pump(rest);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(_findImage('b.webp'), findsOneWidget);
    expect(_findImage('a.webp'), findsNothing);
  });

  testWidgets('moves the photo slower than the swipe.', (tester) async {
    await pumpCarousel(tester, pair);
    final photo = _findImage('a.webp');
    final width = tester.getSize(photo).width;
    final drag = -width / 3;

    await swipe(tester, drag);

    expect(tester.getTopLeft(photo).dx, inExclusiveRange(drag, 0));
    expect(tester.getSize(photo).width, width);
  });

  testWidgets(
    'moves the photo with the swipe when animations are turned off.',
    (
      tester,
    ) async {
      disableAnimations(tester);
      await pumpCarousel(tester, pair);
      final photo = _findImage('a.webp');
      final width = tester.getSize(photo).width;
      final drag = -width / 3;

      await swipe(tester, drag);

      expect(tester.getTopLeft(photo).dx, closeTo(drag, 0.01));
      expect(tester.getSize(photo).width, width);
    },
  );

  testWidgets('reports the photo that covers most of the screen.', (
    tester,
  ) async {
    await pumpCarousel(tester, pair);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(CarouselView)),
    );
    // Only starts the drag. Its distance does not count.
    await gesture.moveBy(const Offset(-20, 0));

    // The screen is 800 dp wide.
    for (final (dx, photos) in const [
      (-300.0, ['a.webp']),
      (-200.0, ['a.webp', 'b.webp']),
      (250.0, ['a.webp', 'b.webp', 'a.webp']),
    ]) {
      await gesture.moveBy(Offset(dx, 0));
      await tester.pump();
      expect(reportedPhotos, photos, reason: 'after $dx');
    }
    await gesture.up();
  });

  testWidgets('hides the images from screen readers.', (tester) async {
    await pumpCarousel(tester, pair);
    expect(find.semantics.byFlag(SemanticsFlag.isImage), findsNothing);
  });

  testWidgets('keeps a single image in place.', (tester) async {
    await pumpCarousel(tester, const ImagesLoadOnSuccess(['a.webp']));
    await swipe(tester, -300);
    expect(_findImage('a.webp'), findsOneWidget);
    expect(tester.getTopLeft(_findImage('a.webp')).dx, 0);
  });

  testWidgets('allows both neighbors to be evicted while hidden.', (
    tester,
  ) async {
    await pumpCarousel(tester, photos);
    await waitForColor(tester, Colors.blue);
    await waitForNeighbors(tester);
    // precacheImage holds on to its photo until the next frame ends.
    tester.binding.scheduleFrame();
    await tester.pump();
    hideApp(tester);
    // Only the photo in front is still held.
    expect(imageCache.liveImageCount, 1);
    for (final path in ['orange.webp', 'red.webp']) {
      expect(
        imageCache.statusForKey(await photoKey(tester, path)).untracked,
        isTrue,
      );
    }
  });

  for (final (path, dx) in [('orange.webp', -200.0), ('red.webp', 200.0)]) {
    testWidgets('has $path ready again when the app returns.', (tester) async {
      await pumpCarousel(tester, photos);
      await waitForColor(tester, Colors.blue);
      await waitForNeighbors(tester);
      hideApp(tester);
      showApp(tester);
      await waitForNeighbors(tester);
      await swipe(tester, dx);
      final raw = find.descendant(
        of: _findImage(path),
        matching: find.byType(RawImage),
      );
      expect(tester.widget<RawImage>(raw).image, isNotNull);
    });
  }

  testWidgets('swipes back to a photo that is still loading.', (tester) async {
    final pending = Completer<ByteData>();
    serveAssets({...assets, 'pending.webp': pending.future});
    await pumpCarousel(
      tester,
      const ImagesLoadOnSuccess([
        'pending.webp',
        'orange.webp',
        'red.webp',
        'meadow.webp',
      ]),
    );
    expect(colors, isEmpty);
    await swipe(tester, -500);
    await tester.pumpAndSettle();
    await waitForColor(tester, Colors.orange);
    await swipe(tester, 500);
    pending.complete(assets['blue.webp']!);
    await tester.pumpAndSettle();
    await waitForColor(tester, Colors.blue);
  });

  testWidgets('a broken first photo does not block its neighbors.', (
    tester,
  ) async {
    await pumpCarousel(
      tester,
      const ImagesLoadOnSuccess(['broken.webp', 'blue.webp', 'orange.webp']),
    );
    await tester.pump(rest);
    await tester.pumpAndSettle();
    expect(_findImage('blue.webp'), findsOneWidget);
    await waitForColor(tester, Colors.blue);
  });

  testWidgets('loads the first photo color after a zero-size startup frame.', (
    tester,
  ) async {
    tester.view.physicalSize = Size.zero;
    addTearDown(tester.view.reset);
    await pumpCarousel(
      tester,
      const ImagesLoadOnSuccess(['blue.webp', 'orange.webp']),
    );
    tester.view.physicalSize = const Size(800, 1600);
    await tester.pump();
    await pumpUntil(tester, 'the first photo colors', () => colors.isNotEmpty);
    expect(colors.first, muted(Colors.blue));
  });

  testWidgets('takes the colors from the lower third of an image.', (
    tester,
  ) async {
    await pumpCarousel(tester, const ImagesLoadOnSuccess(['meadow.webp']));
    await pumpUntil(tester, 'the meadow colors', () => colors.isNotEmpty);
    expect(colors.first, muted(Colors.orange));
  });

  testWidgets('blends both photo colors halfway through a swipe.', (
    tester,
  ) async {
    await pumpCarousel(
      tester,
      const ImagesLoadOnSuccess(['blue.webp', 'orange.webp']),
    );
    await waitForColor(tester, Colors.blue);
    final width = tester.getSize(find.byType(CarouselView)).width;
    await swipe(tester, -width / 2);
    final from = muted(Colors.blue);
    final to = muted(Colors.orange);
    final blend = (
      background: Color.lerp(from.background, to.background, 0.5),
      foreground: Color.lerp(from.foreground, to.foreground, 0.5),
    );
    await pumpUntil(
      tester,
      'the halfway blend',
      () => colors.lastOrNull == blend,
    );
    await tester.pumpAndSettle();
    expect(colors.last, muted(Colors.orange));
  });

  testWidgets('keeps the colors of the image before a broken one.', (
    tester,
  ) async {
    await pumpCarousel(
      tester,
      const ImagesLoadOnSuccess(['blue.webp', 'broken.webp', 'orange.webp']),
    );
    await waitForColor(tester, Colors.blue);
    await tester.pump(rest);
    await tester.pumpAndSettle();
    expect(_findImage('broken.webp'), findsOneWidget);
    await waitForDecodingError(tester, _findImage('broken.webp'));
    expect(colors.toSet(), {muted(Colors.blue)});
  });

  for (final (screen, size) in const [
    ('an upright', Size(100, 200)),
    ('a sideways', Size(200, 100)),
  ]) {
    testWidgets('decodes a photo no taller than $screen screen is long.', (
      tester,
    ) async {
      tester.view
        ..devicePixelRatio = 2
        ..physicalSize = size;
      addTearDown(tester.view.reset);
      await pumpCarousel(tester, const ImagesLoadOnSuccess(['large.webp']));

      int? height() =>
          tester.widget<RawImage>(find.byType(RawImage)).image?.height;
      await pumpUntil(tester, 'the photo', () => height() != null);

      expect(height(), 200);
    });
  }

  for (final state in const [
    ImagesLoadInProgress(),
    ImagesLoadOnSuccess([]),
  ]) {
    testWidgets('shows nothing for $state.', (tester) async {
      await pumpCarousel(tester, state);

      expect(find.byType(CarouselView), findsNothing);
    });
  }
}

Finder _findImage(String path) => find.image(screenPhoto(path));
