import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box/domain.dart';
import 'package:gift_box/ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final checkNfcEnabled = MockCheckNfcEnabledUseCase();
  final openNfcSettings = MockOpenNfcSettingsUseCase();

  tearDown(() {
    reset(checkNfcEnabled);
    reset(openNfcSettings);
  });

  NfcStatusCubit createCubit() =>
      NfcStatusCubit(checkNfcEnabled, openNfcSettings);

  When<Future<bool>> whenCheckNfcEnabled() => when(checkNfcEnabled.call);

  When<Future<void>> whenOpenNfcSettings() => when(openNfcSettings.call);

  test(
    'initial state is NfcStatusLoadInProgress.',
    () => expect(
      createCubit().state,
      const NfcStatusLoadInProgress(),
    ),
  );

  for (final isEnabled in [true, false]) {
    blocTest<NfcStatusCubit, NfcStatusState>(
      'check emits isEnabled $isEnabled.',
      setUp: () => whenCheckNfcEnabled().thenAnswer((_) async => isEnabled),
      build: createCubit,
      act: (cubit) => cubit.check(),
      expect: () => [NfcStatusLoadOnSuccess(isEnabled: isEnabled)],
    );
  }

  blocTest<NfcStatusCubit, NfcStatusState>(
    'check emits NfcStatusLoadOnFailure when NFC cannot be read.',
    setUp: () =>
        whenCheckNfcEnabled().thenThrow(const NfcUnavailableException()),
    build: createCubit,
    act: (cubit) => cubit.check(),
    expect: () => const [NfcStatusLoadOnFailure()],
  );

  test('check emits nothing when the cubit is closed meanwhile.', () async {
    final isEnabled = Completer<bool>();
    whenCheckNfcEnabled().thenAnswer((_) => isEnabled.future);
    final cubit = createCubit();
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
      final cubit = createCubit();
      final states = <NfcStatusState>[];
      cubit.stream.listen(states.add);

      final check = cubit.check();
      await cubit.close();
      isEnabled.completeError(const NfcUnavailableException());
      await check;

      expect(states, isEmpty);
    },
  );

  blocTest<NfcStatusCubit, NfcStatusState>(
    'openSettings keeps the state.',
    setUp: () => whenOpenNfcSettings().thenAnswer((_) => Future<void>.value()),
    build: createCubit,
    act: (cubit) => cubit.openSettings(),
    expect: () => const <NfcStatusState>[],
    verify: (_) => verify(openNfcSettings.call).called(1),
  );

  blocTest<NfcStatusCubit, NfcStatusState>(
    'reports each failed attempt and keeps NFC off.',
    setUp: () => whenOpenNfcSettings().thenThrow(const NfcSettingsException()),
    build: createCubit,
    seed: () => const NfcStatusLoadOnSuccess(isEnabled: false),
    act: (cubit) async {
      await cubit.openSettings();
      await cubit.openSettings();
    },
    expect: () => const [
      NfcSettingsOpenOnFailure(),
      NfcStatusLoadOnSuccess(isEnabled: false),
      NfcSettingsOpenOnFailure(),
      NfcStatusLoadOnSuccess(isEnabled: false),
    ],
  );
}
