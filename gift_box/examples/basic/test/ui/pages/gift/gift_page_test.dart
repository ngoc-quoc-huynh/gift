import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_basic/injector.dart';
import 'package:gift_box_basic/ui/blocs/gift_box/gift_box_cubit.dart';
import 'package:gift_box_basic/ui/pages/gift/gift_page.dart';
import 'package:gift_box_basic/ui/resources/config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final cubit = MockGiftBoxCubit();

  setUpAll(
    () => Injector.instance.registerFactory<GiftBoxCubit>(() => cubit),
  );

  tearDownAll(Injector.instance.reset);

  setUp(() {
    when(
      () => cubit.start(aid: Config.aid, pin: Config.pin),
    ).thenAnswer((_) => Future<void>.value());
    when(cubit.close).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() => reset(cubit));

  testWidgets('starts the emulation with the configured key.', (tester) async {
    whenListen(
      cubit,
      const Stream<GiftBoxState>.empty(),
      initialState: const GiftBoxWaiting(),
    );

    await tester.pumpWidget(const MaterialApp(home: GiftPage()));

    verify(() => cubit.start(aid: Config.aid, pin: Config.pin)).called(1);
  });

  for (final (state, text) in const [
    (GiftBoxWaiting(), 'Hold your key to the phone.'),
    (GiftBoxOpened(), 'Your gift is open!'),
    (GiftBoxWrongKey(), 'Wrong key, try again.'),
    (GiftBoxEmulationOnFailure(), 'NFC stopped. Restart the app to try again.'),
  ]) {
    testWidgets('shows "$text" for ${state.runtimeType}.', (tester) async {
      whenListen(
        cubit,
        const Stream<GiftBoxState>.empty(),
        initialState: state,
      );

      await tester.pumpWidget(const MaterialApp(home: GiftPage()));

      expect(find.text(text), findsOneWidget);
    });
  }
}
