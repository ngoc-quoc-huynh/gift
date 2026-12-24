import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../mocks.dart';
import '../../utils.dart';

void main() {
  const imageDuration = Duration(seconds: 10);

  setUpAll(keepAssetsLoading);

  Future<void> pumpCarousel(
    WidgetTester tester,
    ImagesState state, {
    bool disableAnimations = false,
    Brightness brightness = .light,
  }) {
    final cubit = MockImagesCubit();
    whenListen(cubit, const Stream<ImagesState>.empty(), initialState: state);

    return tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: disableAnimations),
          child: BlocProvider<ImagesCubit>.value(
            value: cubit,
            child: const ImageCarousel(
              imageDuration: imageDuration,
              animationDuration: Duration(milliseconds: 500),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('shows the first image again after the last one.', (
    tester,
  ) async {
    await pumpCarousel(tester, const ImagesLoadOnSuccess(['a.webp', 'b.webp']));
    expect(_findImage('a.webp'), findsOneWidget);
    expect(_findImage('b.webp'), findsNothing);

    const tick = Duration(milliseconds: 1);
    await tester.pump(imageDuration - tick);
    expect(_findImage('b.webp'), findsNothing);

    await tester.pump(tick);
    await tester.pumpAndSettle();
    expect(_findImage('a.webp'), findsNothing);
    expect(_findImage('b.webp'), findsOneWidget);

    await tester.pump(imageDuration);
    await tester.pumpAndSettle();
    expect(_findImage('a.webp'), findsOneWidget);
    expect(_findImage('b.webp'), findsNothing);
  });

  testWidgets('cuts to the next image when animations are turned off.', (
    tester,
  ) async {
    await pumpCarousel(
      tester,
      const ImagesLoadOnSuccess(['a.webp', 'b.webp']),
      disableAnimations: true,
    );

    await tester.pump(imageDuration);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));

    expect(_findImage('a.webp'), findsNothing);
    expect(_findImage('b.webp'), findsOneWidget);
  });

  testWidgets('darkens the images only in dark mode.', (tester) async {
    const state = ImagesLoadOnSuccess(['a.webp']);

    await pumpCarousel(tester, state);
    expect(_getColorFilter(tester, 'a.webp'), isNull);

    await pumpCarousel(tester, state, brightness: .dark);
    await tester.pumpAndSettle();
    expect(_getColorFilter(tester, 'a.webp'), isNotNull);
  });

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

Finder _findImage(String path) => find.byWidgetPredicate(
  (widget) => switch (widget) {
    DecoratedBox(
      decoration: BoxDecoration(
        image: DecorationImage(image: AssetImage(:final assetName)),
      ),
    ) =>
      assetName == path,
    _ => false,
  },
);

ColorFilter? _getColorFilter(WidgetTester tester, String path) {
  final image = tester.widget<DecoratedBox>(_findImage(path));

  return (image.decoration as BoxDecoration).image?.colorFilter;
}
