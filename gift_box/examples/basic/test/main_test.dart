import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_basic/injector.dart';
import 'package:gift_box_basic/main.dart';
import 'package:gift_box_basic/ui/pages/timer/timer_page.dart';
import 'package:gift_box_basic/ui/resources/config.dart';
import 'package:mocktail/mocktail.dart';

import 'mocks.dart';

void main() {
  final countdown = MockCountdownCubit();
  final images = MockImagesCubit();

  setUpAll(
    () => Injector.instance
      ..registerFactory<CountdownCubit>(() => countdown)
      ..registerFactory<ImagesCubit>(() => images),
  );

  tearDownAll(Injector.instance.reset);

  testWidgets('starts with the countdown.', (tester) async {
    whenListen(
      countdown,
      const Stream<CountdownState>.empty(),
      initialState: const CountdownLoadInProgress(),
    );
    whenListen(
      images,
      const Stream<ImagesState>.empty(),
      initialState: const ImagesLoadInProgress(),
    );
    when(
      () => countdown.watch(Config.countdownEnd),
    ).thenAnswer((_) => Future<void>.value());
    when(images.load).thenAnswer((_) => Future<void>.value());
    when(countdown.close).thenAnswer((_) => Future<void>.value());
    when(images.close).thenAnswer((_) => Future<void>.value());

    await tester.pumpWidget(const App());

    expect(find.byType(TimerPage), findsOneWidget);
  });
}
