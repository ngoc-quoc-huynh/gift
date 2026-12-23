import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_basic/ui/blocs/gift_box/gift_box_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final startEmulation = MockStartEmulationUseCase();
  const aid = 'F000000001';
  const pin = '1234';

  GiftBoxCubit build() => GiftBoxCubit(startEmulation);

  tearDown(() => reset(startEmulation));

  When<Stream<NfcStatus>> whenStartEmulation() =>
      when(() => startEmulation(aid: aid, pin: pin));

  test(
    'initial state is GiftBoxWaiting.',
    () => expect(build().state, const GiftBoxWaiting()),
  );

  blocTest<GiftBoxCubit, GiftBoxState>(
    'emits a new state for every wrong key.',
    setUp: () => whenStartEmulation().thenAnswer(
      (_) => Stream.fromIterable(const [.error, .idle, .error]),
    ),
    build: build,
    act: (cubit) => cubit.start(aid: aid, pin: pin),
    expect: () => const [GiftBoxWrongKey(1), GiftBoxWrongKey(2)],
  );

  blocTest<GiftBoxCubit, GiftBoxState>(
    'keeps GiftBoxWrongKey when the connection is lost.',
    setUp: () => whenStartEmulation().thenAnswer((_) => Stream.value(.idle)),
    build: build,
    seed: () => const GiftBoxWrongKey(1),
    act: (cubit) => cubit.start(aid: aid, pin: pin),
    expect: () => const <GiftBoxState>[],
  );

  test(
    'emits GiftBoxOpened and stops the emulation on the right key.',
    () async {
      var cancelled = 0;
      final controller = StreamController<NfcStatus>(
        onCancel: () => cancelled++,
      );
      addTearDown(controller.close);
      whenStartEmulation().thenAnswer((_) => controller.stream);
      final cubit = build();
      addTearDown(cubit.close);

      await cubit.start(aid: aid, pin: pin);
      controller.add(.success);
      await pumpEventQueue();

      expect(cubit.state, const GiftBoxOpened());
      expect(cancelled, 1);
    },
  );

  blocTest<GiftBoxCubit, GiftBoxState>(
    'emits GiftBoxEmulationOnFailure when the emulation stops.',
    setUp: () => whenStartEmulation().thenAnswer(
      (_) => Stream.error(const NfcEmulationException()),
    ),
    build: build,
    act: (cubit) => cubit.start(aid: aid, pin: pin),
    expect: () => const [GiftBoxEmulationOnFailure()],
  );

  test(
    'emits GiftBoxEmulationOnFailure and rethrows unexpected errors.',
    () async {
      whenStartEmulation().thenAnswer((_) => Stream.error(StateError('bug')));
      final errors = <Object>[];
      late GiftBoxCubit cubit;

      await runZonedGuarded(
        () async {
          cubit = build();
          addTearDown(cubit.close);
          await cubit.start(aid: aid, pin: pin);
          await pumpEventQueue();
        },
        (error, _) => errors.add(error),
      );

      expect(cubit.state, const GiftBoxEmulationOnFailure());
      expect(errors, [isA<StateError>()]);
    },
  );

  test('start cancels the previous emulation.', () async {
    var cancelled = 0;
    whenStartEmulation().thenAnswer(
      (_) => StreamController<NfcStatus>(onCancel: () => cancelled++).stream,
    );
    final cubit = build();

    await cubit.start(aid: aid, pin: pin);
    await cubit.start(aid: aid, pin: pin);

    expect(cancelled, 1);
    await cubit.close();
    expect(cancelled, 2);
  });

  test('an emulation error stops the emulation.', () async {
    var cancelled = 0;
    final controller = StreamController<NfcStatus>(
      onCancel: () => cancelled++,
    );
    addTearDown(controller.close);
    whenStartEmulation().thenAnswer((_) => controller.stream);
    final cubit = build();
    addTearDown(cubit.close);

    await cubit.start(aid: aid, pin: pin);
    controller.addError(const NfcEmulationException());
    await pumpEventQueue();

    expect(cancelled, 1);
  });

  test('start does not emulate after close.', () async {
    final cubit = build();
    await cubit.close();

    await expectLater(cubit.start(aid: aid, pin: pin), completes);

    verifyNever(() => startEmulation(aid: aid, pin: pin));
  });
}
