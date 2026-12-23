import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/domain/exceptions/gift_exception.dart';
import 'package:gift_box_satisfactory/ui/blocs/gift_box/gift_box_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final startEmulation = MockStartEmulationUseCase();
  final vibrate = MockVibrateUseCase();
  final markGiftOpened = MockMarkGiftOpenedUseCase();
  const aid = 'F000000001';
  const pin = '1234';

  GiftBoxBloc build() => GiftBoxBloc(startEmulation, vibrate, markGiftOpened);

  setUp(() {
    when(vibrate.call).thenAnswer((_) => Future.value());
    when(markGiftOpened.call).thenAnswer((_) => Future.value());
  });

  tearDown(() {
    reset(startEmulation);
    reset(vibrate);
    reset(markGiftOpened);
  });

  When<Stream<NfcStatus>> whenStartEmulation() =>
      when(() => startEmulation(aid: aid, pin: pin));

  void stub(NfcStatus status) =>
      whenStartEmulation().thenAnswer((_) => Stream.value(status));

  test(
    'initial state is GiftBoxIdle.',
    () => expect(build().state, const GiftBoxIdle()),
  );

  blocTest<GiftBoxBloc, GiftBoxState>(
    'emits GiftBoxOpenOnFailure and vibrates on a wrong key.',
    setUp: () => stub(.error),
    build: build,
    act: (bloc) => bloc.add(const GiftBoxInitializeEvent(aid: aid, pin: pin)),
    expect: () => const [GiftBoxOpenOnFailure(1)],
    verify: (_) {
      verify(vibrate.call).called(1);
      verifyNever(markGiftOpened.call);
    },
  );

  blocTest<GiftBoxBloc, GiftBoxState>(
    'emits GiftBoxOpenOnSuccess, vibrates and marks the gift opened on the '
    'right key.',
    setUp: () => stub(.success),
    build: build,
    act: (bloc) => bloc.add(const GiftBoxInitializeEvent(aid: aid, pin: pin)),
    expect: () => const [GiftBoxOpenOnSuccess()],
    verify: (_) {
      verify(vibrate.call).called(1);
      verify(markGiftOpened.call).called(1);
    },
  );

  blocTest<GiftBoxBloc, GiftBoxState>(
    'emits GiftBoxOpenOnSuccess when marking the gift opened fails.',
    setUp: () {
      stub(.success);
      when(markGiftOpened.call).thenThrow(const GiftStorageException());
    },
    build: build,
    act: (bloc) => bloc.add(const GiftBoxInitializeEvent(aid: aid, pin: pin)),
    expect: () => const [GiftBoxOpenOnSuccess()],
  );

  blocTest<GiftBoxBloc, GiftBoxState>(
    'counts every wrong key, also after a lost connection.',
    setUp: () => whenStartEmulation().thenAnswer(
      (_) => Stream.fromIterable([.error, .idle, .error, .error]),
    ),
    build: build,
    act: (bloc) => bloc.add(const GiftBoxInitializeEvent(aid: aid, pin: pin)),
    expect: () => const [
      GiftBoxOpenOnFailure(1),
      GiftBoxOpenOnFailure(2),
      GiftBoxOpenOnFailure(3),
    ],
    verify: (_) => verify(vibrate.call).called(3),
  );

  blocTest<GiftBoxBloc, GiftBoxState>(
    'emits GiftBoxEmulationOnFailure when the emulation stops.',
    setUp: () => whenStartEmulation().thenAnswer(
      (_) => Stream.error(const NfcEmulationException()),
    ),
    build: build,
    act: (bloc) => bloc.add(const GiftBoxInitializeEvent(aid: aid, pin: pin)),
    expect: () => const [GiftBoxEmulationOnFailure()],
    verify: (_) => verifyNever(vibrate.call),
  );

  test(
    'emits GiftBoxEmulationOnFailure and rethrows unexpected errors.',
    () async {
      whenStartEmulation().thenAnswer((_) => Stream.error(StateError('bug')));
      final errors = <Object>[];
      late GiftBoxBloc bloc;

      await runZonedGuarded(
        () async {
          bloc = build()..add(const GiftBoxInitializeEvent(aid: aid, pin: pin));
          addTearDown(bloc.close);
          await pumpEventQueue();
        },
        (error, _) => errors.add(error),
      );

      expect(bloc.state, const GiftBoxEmulationOnFailure());
      expect(errors, [isA<StateError>()]);
    },
  );

  test('initialize cancels the previous emulation.', () async {
    var cancelled = 0;
    whenStartEmulation().thenAnswer(
      (_) => StreamController<NfcStatus>(onCancel: () => cancelled++).stream,
    );
    final bloc = build()..add(const GiftBoxInitializeEvent(aid: aid, pin: pin));
    await Future<void>.delayed(.zero);
    bloc.add(const GiftBoxInitializeEvent(aid: aid, pin: pin));
    await Future<void>.delayed(.zero);

    expect(cancelled, 1);
    await bloc.close();
  });

  test('an emulation error stops the emulation.', () async {
    var cancelled = 0;
    final controller = StreamController<NfcStatus>(
      onCancel: () => cancelled++,
    );
    addTearDown(controller.close);
    whenStartEmulation().thenAnswer((_) => controller.stream);
    final bloc = build()..add(const GiftBoxInitializeEvent(aid: aid, pin: pin));
    await pumpEventQueue();
    controller.addError(const NfcEmulationException());
    await pumpEventQueue();

    expect(cancelled, 1);
    await bloc.close();
  });
}
