import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/launcher_exception.dart';
import 'package:gift_box_satisfactory/ui/blocs/settings/settings_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final openUri = MockOpenUriUseCase();
  final uri = Uri.parse('https://example.com');

  tearDown(() => reset(openUri));

  test(
    'initial state is SettingsInitial.',
    () => expect(SettingsCubit(openUri).state, const SettingsInitial()),
  );

  blocTest<SettingsCubit, SettingsState>(
    'openFeedback opens the uri.',
    setUp: () => when(() => openUri(uri)).thenAnswer((_) => Future.value()),
    build: () => SettingsCubit(openUri),
    act: (cubit) => cubit.openFeedback(uri),
    expect: () => const [SettingsFeedbackInProgress(), SettingsInitial()],
    verify: (_) => verify(() => openUri(uri)).called(1),
  );

  blocTest<SettingsCubit, SettingsState>(
    'openFeedback emits SettingsFeedbackOnFailure when no app can open the '
    'link.',
    setUp: () => when(() => openUri(uri)).thenThrow(const LauncherException()),
    build: () => SettingsCubit(openUri),
    act: (cubit) => cubit.openFeedback(uri),
    expect: () => const [
      SettingsFeedbackInProgress(),
      SettingsFeedbackOnFailure(),
    ],
  );

  blocTest<SettingsCubit, SettingsState>(
    'openFeedback emits a repeated failure again.',
    setUp: () => when(() => openUri(uri)).thenThrow(const LauncherException()),
    build: () => SettingsCubit(openUri),
    seed: () => const SettingsFeedbackOnFailure(),
    act: (cubit) => cubit.openFeedback(uri),
    expect: () => const [
      SettingsFeedbackInProgress(),
      SettingsFeedbackOnFailure(),
    ],
  );

  test('openFeedback does not emit after the cubit is closed.', () async {
    final completer = Completer<void>();
    when(() => openUri(uri)).thenAnswer((_) => completer.future);
    final cubit = SettingsCubit(openUri);

    final opening = cubit.openFeedback(uri);
    await cubit.close();
    completer.completeError(const LauncherException());

    await expectLater(opening, completes);
  });
}
