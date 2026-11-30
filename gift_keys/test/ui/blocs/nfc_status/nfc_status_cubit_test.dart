import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/nfc_exception.dart';
import 'package:gift_keys/ui/blocs/nfc_status/nfc_status_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final checkNfcEnabled = MockCheckNfcEnabledUseCase();

  NfcStatusCubit build() => NfcStatusCubit(checkNfcEnabled);
  When<Future<bool>> whenCheck() => when(checkNfcEnabled.call);

  tearDown(() => reset(checkNfcEnabled));

  test(
    'initial state is NfcStatusLoadInProgress.',
    () => expect(build().state, const NfcStatusLoadInProgress()),
  );

  group('check', () {
    blocTest<NfcStatusCubit, NfcStatusState>(
      'emits NfcStatusLoadOnSuccess when NFC is enabled.',
      setUp: () => whenCheck().thenAnswer((_) async => true),
      build: build,
      act: (cubit) => cubit.check(),
      expect: () => const [NfcStatusLoadOnSuccess(isEnabled: true)],
    );

    blocTest<NfcStatusCubit, NfcStatusState>(
      'emits NfcStatusLoadOnSuccess when NFC is disabled.',
      setUp: () => whenCheck().thenAnswer((_) async => false),
      build: build,
      act: (cubit) => cubit.check(),
      expect: () => const [NfcStatusLoadOnSuccess(isEnabled: false)],
    );

    blocTest<NfcStatusCubit, NfcStatusState>(
      'emits NfcStatusLoadOnFailure when NFC is unavailable.',
      setUp: () => whenCheck().thenThrow(const NfcUnavailableException()),
      build: build,
      act: (cubit) => cubit.check(),
      expect: () => const [NfcStatusLoadOnFailure()],
    );

    blocTest<NfcStatusCubit, NfcStatusState>(
      'rethrows errors that are not NfcUnavailableException.',
      setUp: () => whenCheck().thenThrow(StateError('bug')),
      build: build,
      act: (cubit) => cubit.check(),
      expect: () => const <NfcStatusState>[],
      errors: () => [isA<StateError>()],
    );

    test('emits nothing when the result arrives after close.', () async {
      final result = Completer<bool>();
      whenCheck().thenAnswer((_) => result.future);
      final cubit = build();

      final check = cubit.check();
      await cubit.close();
      result.complete(true);

      await check;
      expect(cubit.state, const NfcStatusLoadInProgress());
    });

    test('emits nothing when the failure arrives after close.', () async {
      final result = Completer<bool>();
      whenCheck().thenAnswer((_) => result.future);
      final cubit = build();

      final check = cubit.check();
      await cubit.close();
      result.completeError(const NfcUnavailableException());

      await check;
      expect(cubit.state, const NfcStatusLoadInProgress());
    });
  });
}
