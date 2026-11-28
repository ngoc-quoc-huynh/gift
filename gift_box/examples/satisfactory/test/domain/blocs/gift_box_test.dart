import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/gift_box.dart';
import 'package:gift_box_satisfactory/domain/blocs/gift_box/bloc.dart';
import 'package:gift_box_satisfactory/injector.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  const aid = 'F000000001';
  const pin = '1234';
  final nfcRepository = MockNfcRepository();

  setUpAll(
    () => Injector.instance.registerSingleton<NfcRepository>(nfcRepository),
  );

  tearDownAll(Injector.instance.reset);

  test(
    'initial state is GiftBoxIdle.',
    () => expect(GiftBoxBloc(aid: aid, pin: pin).state, const GiftBoxIdle()),
  );

  group('GiftBoxInitializeEvent', () {
    blocTest<GiftBoxBloc, GiftBoxState>(
      'emits GiftBoxOpenWrongEvent when NfcStatus is error.',
      setUp: () {
        when(
          () => nfcRepository.startEmulation(aid: aid, pin: pin),
        ).thenAnswer((_) => Stream.value(NfcStatus.error));
      },
      build: () => GiftBoxBloc(aid: aid, pin: pin),
      act: (bloc) => bloc.add(const GiftBoxInitializeEvent()),
      expect: () => const [GiftBoxOpenOnFailure(), GiftBoxIdle()],
      verify: (_) => verify(
        () => nfcRepository.startEmulation(aid: aid, pin: pin),
      ).called(1),
    );

    blocTest<GiftBoxBloc, GiftBoxState>(
      'emits GiftBoxOpenWrongEvent when NfcStatus is idle.',
      setUp: () {
        when(
          () => nfcRepository.startEmulation(aid: aid, pin: pin),
        ).thenAnswer((_) => Stream.value(NfcStatus.idle));
      },
      build: () => GiftBoxBloc(aid: aid, pin: pin),
      act: (bloc) => bloc.add(const GiftBoxInitializeEvent()),
      expect: () => const [GiftBoxIdle()],
      verify: (_) => verify(
        () => nfcRepository.startEmulation(aid: aid, pin: pin),
      ).called(1),
    );

    blocTest<GiftBoxBloc, GiftBoxState>(
      'emits GiftBoxOpenCorrectEvent when NfcStatus is success.',
      setUp: () {
        when(
          () => nfcRepository.startEmulation(aid: aid, pin: pin),
        ).thenAnswer((_) => Stream.value(NfcStatus.success));
      },
      build: () => GiftBoxBloc(aid: aid, pin: pin),
      act: (bloc) => bloc.add(const GiftBoxInitializeEvent()),
      expect: () => const [GiftBoxOpenOnSuccess(), GiftBoxIdle()],
      verify: (_) => verify(
        () => nfcRepository.startEmulation(aid: aid, pin: pin),
      ).called(1),
    );
  });

  group('GiftBoxOpenCorrectEvent', () {
    blocTest<GiftBoxBloc, GiftBoxState>(
      'emits GiftBoxOpenOnSuccess.',
      build: () => GiftBoxBloc(aid: aid, pin: pin),
      act: (bloc) => bloc.add(const GiftBoxOpenCorrectEvent()),
      expect: () => const [GiftBoxOpenOnSuccess(), GiftBoxIdle()],
    );
  });

  group('GiftBoxOpenWrongEvent', () {
    blocTest<GiftBoxBloc, GiftBoxState>(
      'emits GiftBoxOpenOnFailure.',
      build: () => GiftBoxBloc(aid: aid, pin: pin),
      act: (bloc) => bloc.add(const GiftBoxOpenWrongEvent()),
      expect: () => const [GiftBoxOpenOnFailure(), GiftBoxIdle()],
    );
  });

  group('GiftBoxIdleEvent', () {
    blocTest<GiftBoxBloc, GiftBoxState>(
      'emits GiftBoxIdle.',
      build: () => GiftBoxBloc(aid: aid, pin: pin),
      act: (bloc) => bloc.add(const GiftBoxIdleEvent()),
      expect: () => const [GiftBoxIdle()],
    );
  });
}
