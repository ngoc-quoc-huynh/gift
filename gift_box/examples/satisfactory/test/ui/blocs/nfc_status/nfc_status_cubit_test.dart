import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/ui/blocs/nfc_status/nfc_status_cubit.dart';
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

  for (final isEnabled in [true, false]) {
    blocTest<NfcStatusCubit, NfcStatusState>(
      'check emits isEnabled $isEnabled.',
      setUp: () =>
          when(checkNfcEnabled.call).thenAnswer((_) async => isEnabled),
      build: () => NfcStatusCubit(checkNfcEnabled),
      act: (cubit) => cubit.check(),
      expect: () => [NfcStatusLoadOnSuccess(isEnabled: isEnabled)],
    );
  }

  blocTest<NfcStatusCubit, NfcStatusState>(
    'check emits NfcStatusLoadOnFailure when NFC cannot be read.',
    setUp: () =>
        when(checkNfcEnabled.call).thenThrow(const NfcUnavailableException()),
    build: () => NfcStatusCubit(checkNfcEnabled),
    act: (cubit) => cubit.check(),
    expect: () => const [NfcStatusLoadOnFailure()],
  );
}
