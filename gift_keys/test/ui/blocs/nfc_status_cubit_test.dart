import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/nfc_status_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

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
}
