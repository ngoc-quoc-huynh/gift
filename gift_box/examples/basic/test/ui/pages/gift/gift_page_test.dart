import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/ui.dart';
import 'package:gift_box_basic/injector.dart';
import 'package:gift_box_basic/ui/blocs/gift_box/gift_box_cubit.dart';
import 'package:gift_box_basic/ui/pages/gift/gift_page.dart';
import 'package:gift_box_basic/ui/resources/config.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';
import '../../../utils.dart';

void main() {
  final cubit = MockGiftBoxCubit();

  setUpAll(() {
    keepAssetsLoading();
    Injector.instance.registerFactory<GiftBoxCubit>(() => cubit);
  });

  tearDownAll(Injector.instance.reset);

  setUp(() {
    when(
      () => cubit.start(aid: Config.aid, pin: Config.pin),
    ).thenAnswer((_) => Future<void>.value());
    when(cubit.close).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() => reset(cubit));

  Future<void> pumpPage(
    WidgetTester tester, [
    GiftBoxState state = const GiftBoxWaiting(),
    Stream<GiftBoxState> states = const Stream.empty(),
  ]) {
    whenListen(
      cubit,
      states,
      initialState: state,
    );

    return tester.pumpWidget(const MaterialApp(home: GiftPage()));
  }

  testWidgets('starts the emulation with the configured key.', (tester) async {
    await pumpPage(tester);

    verify(() => cubit.start(aid: Config.aid, pin: Config.pin)).called(1);
  });

  for (final (state, text, isOpen, wrongKeys) in const [
    (GiftBoxWaiting(), 'Hold your key to the phone.', false, 0),
    (GiftBoxOpened(), 'Your gift is open!', true, 0),
    (GiftBoxWrongKey(2), 'Wrong key, try again.', false, 2),
    (
      GiftBoxEmulationOnFailure(),
      'NFC stopped. Restart the app to try again.',
      false,
      0,
    ),
  ]) {
    testWidgets('shows the gift and "$text" for ${state.runtimeType}.', (
      tester,
    ) async {
      await pumpPage(tester, state);

      final gift = tester.widget<GiftAnimation>(find.byType(GiftAnimation));
      expect(gift.isOpen, isOpen);
      expect(gift.wrongKeys, wrongKeys);
      expect(find.text(text), findsOneWidget);
    });
  }

  testWidgets('follows the keys from waiting to open.', (tester) async {
    final states = StreamController<GiftBoxState>();
    addTearDown(states.close);
    await pumpPage(tester, const GiftBoxWaiting(), states.stream);

    for (final (state, text, isOpen, wrongKeys) in const [
      (GiftBoxWrongKey(1), 'Wrong key, try again.', false, 1),
      (GiftBoxWrongKey(2), 'Wrong key, try again.', false, 2),
      (GiftBoxOpened(), 'Your gift is open!', true, 0),
    ]) {
      states.add(state);
      await tester.pump();

      final gift = tester.widget<GiftAnimation>(find.byType(GiftAnimation));
      expect(gift.isOpen, isOpen);
      expect(gift.wrongKeys, wrongKeys);
      expect(find.text(text), findsOneWidget);
    }
  });

  testWidgets('announces the status to screen readers.', (tester) async {
    await pumpPage(tester);

    expect(
      tester.getSemantics(find.text('Hold your key to the phone.')),
      isSemantics(isLiveRegion: true),
    );
  });
}
