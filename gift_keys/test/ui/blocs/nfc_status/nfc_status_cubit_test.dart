import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/nfc_exception.dart';
import 'package:gift_keys/ui/blocs/nfc_status/nfc_status_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final checkNfcEnabled = MockCheckNfcEnabledUseCase();

  test(
    'initial state is NfcStatusLoadInProgress.',
    () => expect(
      NfcStatusCubit(checkNfcEnabled).state,
      const NfcStatusLoadInProgress(),
    ),
  );

  blocTest<NfcStatusCubit, NfcStatusState>(
    'check emits NfcStatusLoadOnSuccess.',
    setUp: () => when(checkNfcEnabled.call).thenAnswer((_) async => true),
    build: () => NfcStatusCubit(checkNfcEnabled),
    act: (cubit) => cubit.check(),
    expect: () => const [NfcStatusLoadOnSuccess(isEnabled: true)],
  );

  blocTest<NfcStatusCubit, NfcStatusState>(
    'check emits NfcStatusLoadOnSuccess if NFC is disabled.',
    setUp: () => when(checkNfcEnabled.call).thenAnswer((_) async => false),
    build: () => NfcStatusCubit(checkNfcEnabled),
    act: (cubit) => cubit.check(),
    expect: () => const [NfcStatusLoadOnSuccess(isEnabled: false)],
  );

  blocTest<NfcStatusCubit, NfcStatusState>(
    'check emits nothing if closed before the check completes.',
    setUp: () => when(checkNfcEnabled.call).thenAnswer((_) async => true),
    build: () => NfcStatusCubit(checkNfcEnabled),
    act: (cubit) async {
      final check = cubit.check();
      await cubit.close();
      await check;
    },
    expect: () => const <NfcStatusState>[],
  );

  blocTest<NfcStatusCubit, NfcStatusState>(
    'check emits nothing if closed before the check fails.',
    setUp: () => when(
      checkNfcEnabled.call,
    ).thenAnswer((_) async => throw const NfcUnavailableException()),
    build: () => NfcStatusCubit(checkNfcEnabled),
    act: (cubit) async {
      final check = cubit.check();
      await cubit.close();
      await check;
    },
    expect: () => const <NfcStatusState>[],
  );

  blocTest<NfcStatusCubit, NfcStatusState>(
    'check emits NfcStatusLoadOnFailure if NFC is unavailable.',
    setUp: () => when(
      checkNfcEnabled.call,
    ).thenThrow(const NfcUnavailableException()),
    build: () => NfcStatusCubit(checkNfcEnabled),
    act: (cubit) => cubit.check(),
    expect: () => const [NfcStatusLoadOnFailure()],
  );
}
