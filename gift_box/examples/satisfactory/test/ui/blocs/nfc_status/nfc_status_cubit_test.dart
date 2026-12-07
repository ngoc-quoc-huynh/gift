import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box_satisfactory/ui/blocs/nfc_status/nfc_status_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final checkNfcEnabled = MockCheckNfcEnabledUseCase();

  tearDown(() => reset(checkNfcEnabled));

  When<Future<bool>> whenCheckNfcEnabled() => when(checkNfcEnabled.call);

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
      setUp: () => whenCheckNfcEnabled().thenAnswer((_) async => isEnabled),
      build: () => NfcStatusCubit(checkNfcEnabled),
      act: (cubit) => cubit.check(),
      expect: () => [NfcStatusLoadOnSuccess(isEnabled: isEnabled)],
    );
  }

  blocTest<NfcStatusCubit, NfcStatusState>(
    'check emits NfcStatusLoadOnFailure when NFC cannot be read.',
    setUp: () =>
        whenCheckNfcEnabled().thenThrow(const NfcUnavailableException()),
    build: () => NfcStatusCubit(checkNfcEnabled),
    act: (cubit) => cubit.check(),
    expect: () => const [NfcStatusLoadOnFailure()],
  );

  test('check emits nothing when the cubit is closed meanwhile.', () async {
    final isEnabled = Completer<bool>();
    whenCheckNfcEnabled().thenAnswer((_) => isEnabled.future);
    final cubit = NfcStatusCubit(checkNfcEnabled);
    final states = <NfcStatusState>[];
    cubit.stream.listen(states.add);

    final check = cubit.check();
    await cubit.close();
    isEnabled.complete(true);
    await check;

    expect(states, isEmpty);
  });

  test(
    'check emits nothing on failure when the cubit is closed meanwhile.',
    () async {
      final isEnabled = Completer<bool>();
      whenCheckNfcEnabled().thenAnswer((_) => isEnabled.future);
      final cubit = NfcStatusCubit(checkNfcEnabled);
      final states = <NfcStatusState>[];
      cubit.stream.listen(states.add);

      final check = cubit.check();
      await cubit.close();
      isEnabled.completeError(const NfcUnavailableException());
      await check;

      expect(states, isEmpty);
    },
  );
}
