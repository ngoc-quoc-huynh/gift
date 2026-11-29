import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/domain/exceptions/image_exception.dart';
import 'package:gift_keys/domain/exceptions/key_exception.dart';
import 'package:gift_keys/domain/exceptions/launcher_exception.dart';
import 'package:gift_keys/ui/blocs/settings/settings_cubit.dart';
import 'package:gift_keys/ui/resources/config.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final clearCache = MockClearCacheUseCase();
  final openUri = MockOpenUriUseCase();
  final resetKeys = MockResetKeysUseCase();

  SettingsCubit build() => SettingsCubit(clearCache, openUri, resetKeys);

  tearDown(() {
    reset(clearCache);
    reset(openUri);
    reset(resetKeys);
  });

  test(
    'initial state is SettingsInitial.',
    () => expect(build().state, const SettingsInitial()),
  );

  blocTest<SettingsCubit, SettingsState>(
    'clearCache emits SettingsCacheOnSuccess.',
    setUp: () => when(clearCache.call).thenAnswer((_) => Future<void>.value()),
    build: build,
    act: (cubit) => cubit.clearCache(),
    expect: () => const [SettingsCacheOnSuccess()],
    verify: (_) => verify(clearCache.call).called(1),
  );

  blocTest<SettingsCubit, SettingsState>(
    'clearCache emits SettingsCacheOnFailure on AppException.',
    setUp: () => when(clearCache.call).thenThrow(const ImageStorageException()),
    build: build,
    act: (cubit) => cubit.clearCache(),
    expect: () => const [SettingsCacheOnFailure()],
  );

  blocTest<SettingsCubit, SettingsState>(
    'clearCache emits a repeated success again.',
    setUp: () => when(clearCache.call).thenAnswer((_) => Future<void>.value()),
    build: build,
    seed: () => const SettingsCacheOnSuccess(),
    act: (cubit) => cubit.clearCache(),
    expect: () => const [
      SettingsInitial(),
      SettingsCacheOnSuccess(),
    ],
  );

  blocTest<SettingsCubit, SettingsState>(
    'clearCache does not emit after close.',
    setUp: () => when(clearCache.call).thenAnswer(
      (_) => Future<void>.error(const ImageStorageException()),
    ),
    build: build,
    act: (cubit) async {
      final result = cubit.clearCache();
      await cubit.close();
      await result;
    },
    expect: () => const <SettingsState>[],
  );

  blocTest<SettingsCubit, SettingsState>(
    'openFeedback opens the discussion page.',
    setUp: () => when(
      () => openUri(Config.githubDiscussionUri),
    ).thenAnswer((_) => Future<void>.value()),
    build: build,
    act: (cubit) => cubit.openFeedback(),
    expect: () => const <SettingsState>[],
    verify: (_) => verify(() => openUri(Config.githubDiscussionUri)).called(1),
  );

  blocTest<SettingsCubit, SettingsState>(
    'openFeedback emits SettingsFeedbackOnFailure on LauncherException.',
    setUp: () => when(
      () => openUri(Config.githubDiscussionUri),
    ).thenThrow(const LauncherException()),
    build: build,
    act: (cubit) => cubit.openFeedback(),
    expect: () => const [SettingsFeedbackOnFailure()],
  );

  blocTest<SettingsCubit, SettingsState>(
    'openFeedback emits a repeated failure again.',
    setUp: () => when(
      () => openUri(Config.githubDiscussionUri),
    ).thenThrow(const LauncherException()),
    build: build,
    seed: () => const SettingsFeedbackOnFailure(),
    act: (cubit) => cubit.openFeedback(),
    expect: () => const [
      SettingsInitial(),
      SettingsFeedbackOnFailure(),
    ],
  );

  blocTest<SettingsCubit, SettingsState>(
    'resetKeys emits SettingsResetOnSuccess.',
    setUp: () => when(resetKeys.call).thenAnswer((_) => Future<void>.value()),
    build: build,
    act: (cubit) => cubit.resetKeys(),
    expect: () => const [SettingsResetOnSuccess()],
    verify: (_) => verify(resetKeys.call).called(1),
  );

  blocTest<SettingsCubit, SettingsState>(
    'resetKeys emits SettingsResetOnFailure on AppException.',
    setUp: () => when(resetKeys.call).thenThrow(const KeyStorageException()),
    build: build,
    act: (cubit) => cubit.resetKeys(),
    expect: () => const [SettingsResetOnFailure()],
  );

  blocTest<SettingsCubit, SettingsState>(
    'resetKeys emits a repeated success again.',
    setUp: () => when(resetKeys.call).thenAnswer((_) => Future<void>.value()),
    build: build,
    seed: () => const SettingsResetOnSuccess(),
    act: (cubit) => cubit.resetKeys(),
    expect: () => const [
      SettingsInitial(),
      SettingsResetOnSuccess(),
    ],
  );

  blocTest<SettingsCubit, SettingsState>(
    'resetKeys emits a repeated failure again.',
    setUp: () => when(resetKeys.call).thenThrow(const KeyStorageException()),
    build: build,
    seed: () => const SettingsResetOnFailure(),
    act: (cubit) => cubit.resetKeys(),
    expect: () => const [
      SettingsInitial(),
      SettingsResetOnFailure(),
    ],
  );
}
