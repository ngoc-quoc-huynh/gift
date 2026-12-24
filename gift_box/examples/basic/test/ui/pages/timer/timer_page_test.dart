import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_basic/injector.dart';
import 'package:gift_box_basic/main.dart';
import 'package:gift_box_basic/ui/blocs/gift_box/gift_box_cubit.dart';
import 'package:gift_box_basic/ui/pages/gift/gift_page.dart';
import 'package:gift_box_basic/ui/pages/timer/timer_page.dart';
import 'package:gift_box_basic/ui/resources/config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

void main() {
  final countdown = MockCountdownCubit();
  final images = MockImagesCubit();
  final giftBox = MockGiftBoxCubit();

  setUpAll(() {
    keepAssetsLoading();
    Injector.instance
      ..registerFactory<CountdownCubit>(() => countdown)
      ..registerFactory<ImagesCubit>(() => images)
      ..registerFactory<GiftBoxCubit>(() => giftBox);
  });

  tearDownAll(Injector.instance.reset);

  setUp(() {
    whenListen(
      images,
      const Stream<ImagesState>.empty(),
      initialState: const ImagesLoadOnSuccess(['a.webp']),
    );
    whenListen(
      giftBox,
      const Stream<GiftBoxState>.empty(),
      initialState: const GiftBoxWaiting(),
    );
    when(
      () => countdown.watch(Config.countdownEnd),
    ).thenAnswer((_) => Future<void>.value());
    when(images.load).thenAnswer((_) => Future<void>.value());
    when(
      () => giftBox.start(aid: Config.aid, pin: Config.pin),
    ).thenAnswer((_) => Future<void>.value());
    when(countdown.close).thenAnswer((_) => Future<void>.value());
    when(images.close).thenAnswer((_) => Future<void>.value());
    when(giftBox.close).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() {
    reset(countdown);
    reset(images);
    reset(giftBox);
  });

  Future<void> pumpPage(WidgetTester tester, CountdownState state) {
    whenListen(
      countdown,
      const Stream<CountdownState>.empty(),
      initialState: state,
    );

    return tester.pumpWidget(const App());
  }

  testWidgets(
    'starts by counting down to the configured date in front of the photos.',
    (
      tester,
    ) async {
      await pumpPage(tester, const CountdownRunning(Duration(seconds: 9)));

      verify(() => countdown.watch(Config.countdownEnd)).called(1);
      verify(images.load).called(1);
      expect(find.bySemanticsLabel('Less than a minute'), findsOneWidget);
      expect(find.byType(CarouselView), findsOneWidget);
    },
  );

  testWidgets('goes to the gift once the time is up.', (tester) async {
    await pumpPage(tester, const CountdownFinished());

    await tester.tap(find.text('See your gift'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(GiftPage), findsOneWidget);
    expect(find.byType(TimerPage, skipOffstage: false), findsNothing);
  });
}
