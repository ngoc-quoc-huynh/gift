import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

void main() {
  final button = find.byType(FilledButton);
  late StreamController<CountdownState> states;
  setUpAll(() async {
    serveAssets({
      'meadow.webp': await createImage(Colors.blue, ground: Colors.orange),
      'red.webp': await createImage(Colors.red),
      'orange.webp': await createImage(Colors.orange),
    });
  });

  setUp(() => states = StreamController<CountdownState>());

  tearDown(() => states.close());

  Future<void> pumpPage(
    WidgetTester tester, {
    List<String> paths = const ['a.webp', 'b.webp'],
    ValueChanged<String?>? onPressed,
  }) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(400, 800)
      ..padding = const FakeViewPadding(top: 24, bottom: 48);
    addTearDown(tester.view.reset);
    final images = MockImagesCubit();
    final countdown = MockCountdownCubit();
    whenListen(
      images,
      const Stream<ImagesState>.empty(),
      initialState: ImagesLoadOnSuccess(paths),
    );
    whenListen(
      countdown,
      states.stream,
      initialState: const CountdownRunning(Duration(hours: 1)),
    );
    return tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<ImagesCubit>.value(value: images),
            BlocProvider<CountdownCubit>.value(value: countdown),
          ],
          child: PhotoCountdown(
            labels: countdownLabels,
            onPressed: onPressed ?? (_) {},
          ),
        ),
      ),
    );
  }

  ({Color? background, Color? foreground}) colors(WidgetTester tester) =>
      buttonColors(tester, button);

  testWidgets('shows the time above the navigation bar.', (tester) async {
    await pumpPage(tester);
    expect(tester.getBottomLeft(button).dy, 800 - 48 - 24);
    expect(tester.getCenter(button).dx, 200);
  });

  testWidgets('has white status bar icons.', (tester) async {
    await pumpPage(tester);
    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  });

  testWidgets('lets swipes on the time and the shade through to the images.', (
    tester,
  ) async {
    await pumpPage(tester);
    for (final (start, photo) in [
      (tester.getCenter(button), 'b.webp'),
      (const Offset(200, 36), 'a.webp'),
    ]) {
      await tester.flingFrom(start, const Offset(-200, 0), 1000);
      await tester.pumpAndSettle();
      expect(
        tester.widget<Image>(find.byType(Image)).image,
        screenPhoto(photo),
      );
    }
  });

  testWidgets('keeps the current photo when the countdown ticks.', (
    tester,
  ) async {
    await pumpPage(tester);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    ImageProvider currentPhoto() =>
        tester.widget<Image>(find.byType(Image)).image;
    expect(currentPhoto(), screenPhoto('b.webp'));

    states.add(const CountdownRunning(Duration(minutes: 59, seconds: 59)));
    await tester.pumpAndSettle();
    expect(currentPhoto(), screenPhoto('b.webp'));
    expect(find.bySemanticsLabel('59 minutes'), findsOneWidget);
  });

  testWidgets('hands over the photo in front.', (tester) async {
    final photos = <String?>[];
    await pumpPage(tester, onPressed: photos.add);
    states.add(const CountdownFinished());
    await tester.pumpAndSettle();

    await tester.tap(button);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(button);

    expect(photos, ['a.webp', 'b.webp']);
  });

  testWidgets('hands over no photo when there is none.', (tester) async {
    final photos = <String?>[];
    await pumpPage(tester, paths: const [], onPressed: photos.add);
    states.add(const CountdownFinished());
    await tester.pumpAndSettle();

    await tester.tap(button);

    expect(photos, [null]);
  });

  testWidgets('takes its color from the theme until an image has loaded.', (
    tester,
  ) async {
    await pumpPage(tester);
    expect(
      colors(tester),
      muted(ColorScheme.of(tester.element(button)).primary),
    );
  });

  testWidgets('keeps both photo colors when the gift button appears.', (
    tester,
  ) async {
    await pumpPage(tester, paths: ['orange.webp']);
    final orange = muted(Colors.orange);
    await pumpUntil(
      tester,
      'the orange photo colors',
      () => colors(tester) == orange,
    );
    states.add(const CountdownFinished());
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(button).enabled, isTrue);
    expect(colors(tester), muted(Colors.orange));
  });

  testWidgets('resamples the visible crop of the current photo on rotation.', (
    tester,
  ) async {
    await pumpPage(tester, paths: ['red.webp', 'meadow.webp']);
    final red = muted(Colors.red);
    final orange = muted(Colors.orange);
    final blue = muted(Colors.blue);
    await pumpUntil(
      tester,
      'the first photo colors',
      () => colors(tester) == red,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await pumpUntil(
      tester,
      'the portrait crop',
      () => colors(tester) == orange,
    );
    tester.view.physicalSize = const Size(1200, 300);
    await tester.pumpAndSettle();
    await pumpUntil(
      tester,
      'the landscape crop',
      () => colors(tester) != orange,
    );
    expect(colors(tester), blue);
  });
}
