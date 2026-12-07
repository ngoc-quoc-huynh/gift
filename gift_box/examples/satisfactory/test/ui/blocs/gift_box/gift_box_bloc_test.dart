import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/ui/blocs/gift_box/gift_box_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final startEmulation = MockStartEmulationUseCase();
  final vibrate = MockVibrateUseCase();
  const aid = 'F000000001';
  const pin = '1234';

  GiftBoxBloc build() => GiftBoxBloc(startEmulation, vibrate);

  setUp(() => when(vibrate.call).thenAnswer((_) => Future.value()));

  tearDown(() {
    reset(startEmulation);
    reset(vibrate);
  });

  void stub(NfcStatus status) => when(
    () => startEmulation(aid: aid, pin: pin),
  ).thenAnswer((_) => Stream.value(status));

  test(
    'initial state is GiftBoxIdle.',
    () => expect(build().state, const GiftBoxIdle()),
  );

  blocTest<GiftBoxBloc, GiftBoxState>(
    'emits GiftBoxOpenOnFailure and vibrates on a wrong key.',
    setUp: () => stub(NfcStatus.error),
    build: build,
    act: (bloc) => bloc.add(const GiftBoxInitializeEvent(aid: aid, pin: pin)),
    expect: () => const [GiftBoxOpenOnFailure(), GiftBoxIdle()],
    verify: (_) => verify(vibrate.call).called(1),
  );

  blocTest<GiftBoxBloc, GiftBoxState>(
    'emits GiftBoxOpenOnSuccess and vibrates on the right key.',
    setUp: () => stub(NfcStatus.success),
    build: build,
    act: (bloc) => bloc.add(const GiftBoxInitializeEvent(aid: aid, pin: pin)),
    expect: () => const [GiftBoxOpenOnSuccess(), GiftBoxIdle()],
    verify: (_) => verify(vibrate.call).called(1),
  );

  blocTest<GiftBoxBloc, GiftBoxState>(
    'emits GiftBoxIdle when idle.',
    setUp: () => stub(NfcStatus.idle),
    build: build,
    seed: () => const GiftBoxOpenOnFailure(),
    act: (bloc) => bloc.add(const GiftBoxInitializeEvent(aid: aid, pin: pin)),
    expect: () => const [GiftBoxIdle()],
  );

  blocTest<GiftBoxBloc, GiftBoxState>(
    'emits GiftBoxEmulationOnFailure when the emulation stops.',
    setUp: () => when(
      () => startEmulation(aid: aid, pin: pin),
    ).thenAnswer((_) => Stream.error(const NfcEmulationException())),
    build: build,
    act: (bloc) => bloc.add(const GiftBoxInitializeEvent(aid: aid, pin: pin)),
    expect: () => const [GiftBoxEmulationOnFailure()],
  );

  test(
    'emits GiftBoxEmulationOnFailure and rethrows unexpected errors.',
    () async {
      when(
        () => startEmulation(aid: aid, pin: pin),
      ).thenAnswer((_) => Stream.error(StateError('bug')));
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
    when(() => startEmulation(aid: aid, pin: pin)).thenAnswer(
      (_) => StreamController<NfcStatus>(onCancel: () => cancelled++).stream,
    );
    final bloc = build()..add(const GiftBoxInitializeEvent(aid: aid, pin: pin));
    await Future<void>.delayed(Duration.zero);
    bloc.add(const GiftBoxInitializeEvent(aid: aid, pin: pin));
    await Future<void>.delayed(Duration.zero);

    expect(cancelled, 1);
    await bloc.close();
  });

  test('an emulation error stops the emulation.', () async {
    var cancelled = 0;
    final controller = StreamController<NfcStatus>(
      onCancel: () => cancelled++,
    );
    addTearDown(controller.close);
    when(
      () => startEmulation(aid: aid, pin: pin),
    ).thenAnswer((_) => controller.stream);
    final bloc = build()..add(const GiftBoxInitializeEvent(aid: aid, pin: pin));
    await Future<void>.delayed(Duration.zero);
    controller.addError(const NfcEmulationException());
    await Future<void>.delayed(Duration.zero);

    expect(cancelled, 1);
    await bloc.close();
  });
}
