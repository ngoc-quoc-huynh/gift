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
  final nfcStatus = MockNfcStatusCubit();

  setUpAll(() {
    keepAssetsLoading();
    Injector.instance
      ..registerFactory<GiftBoxCubit>(() => cubit)
      ..registerFactory<NfcStatusCubit>(() => nfcStatus);
  });

  tearDownAll(Injector.instance.reset);

  setUp(() {
    when(
      () => cubit.start(aid: Config.aid, pin: Config.pin),
    ).thenAnswer((_) => Future<void>.value());
    when(cubit.close).thenAnswer((_) => Future<void>.value());
    whenListen(
      nfcStatus,
      const Stream<NfcStatusState>.empty(),
      initialState: const NfcStatusLoadOnSuccess(isEnabled: false),
    );
    when(nfcStatus.check).thenAnswer((_) => Future<void>.value());
    when(nfcStatus.close).thenAnswer((_) => Future<void>.value());
  });

  tearDown(() {
    reset(cubit);
    reset(nfcStatus);
  });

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

    return tester.pumpWidget(
      const MaterialApp(home: GiftPage(photo: 'a.webp')),
    );
  }

  testWidgets('starts the emulation with the configured key.', (tester) async {
    await pumpPage(tester);

    verify(() => cubit.start(aid: Config.aid, pin: Config.pin)).called(1);
  });

  testWidgets('checks on arrival whether NFC is on.', (tester) async {
    await pumpPage(tester);

    verify(nfcStatus.check).called(1);
  });

  for (final (state, isOpen, wrongKeys, isStopped) in const [
    (GiftBoxWaiting(), false, 0, false),
    (GiftBoxWrongKey(2), false, 2, false),
    (GiftBoxOpened(), true, 0, false),
    (GiftBoxEmulationOnFailure(), false, 0, true),
  ]) {
    testWidgets('shows the gift with the photo for ${state.runtimeType}.', (
      tester,
    ) async {
      await pumpPage(tester, state);

      final gift = tester.widget<PhotoGift>(find.byType(PhotoGift));
      expect(gift.photo, 'a.webp');
      expect(gift.isOpen, isOpen);
      expect(gift.wrongKeys, wrongKeys);
      expect(gift.isStopped, isStopped);
    });
  }

  for (final (state, text) in const [
    (GiftBoxWaiting(), 'Hold your key to the phone'),
    (GiftBoxWaiting(), 'Turn on NFC'),
    (GiftBoxWrongKey(1), 'Wrong key, try again'),
    (GiftBoxOpened(), 'Your gift is open!'),
    (
      GiftBoxEmulationOnFailure(),
      'NFC stopped. Restart the app to try again.',
    ),
  ]) {
    testWidgets('reads out "$text".', (tester) async {
      await pumpPage(tester, state);
      // Without the animation, a key shows its result at once.
      tester.widget<RivePlayer>(find.byType(RivePlayer)).onFailed!();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();

      expect(find.bySemanticsLabel(text), findsOneWidget);
    });
  }

  testWidgets('follows the keys from waiting to open.', (tester) async {
    final states = StreamController<GiftBoxState>();
    addTearDown(states.close);
    await pumpPage(tester, const GiftBoxWaiting(), states.stream);

    for (final (state, isOpen, wrongKeys) in const [
      (GiftBoxWrongKey(1), false, 1),
      (GiftBoxWrongKey(2), false, 2),
      (GiftBoxOpened(), true, 0),
    ]) {
      states.add(state);
      await tester.pump();

      final gift = tester.widget<PhotoGift>(find.byType(PhotoGift));
      expect(gift.isOpen, isOpen);
      expect(gift.wrongKeys, wrongKeys);
    }
  });
}
