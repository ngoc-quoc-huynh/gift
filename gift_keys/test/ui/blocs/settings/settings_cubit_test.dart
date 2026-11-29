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
  final loadAppVersion = MockLoadAppVersionUseCase();

  SettingsCubit build() =>
      SettingsCubit(clearCache, openUri, resetKeys, loadAppVersion);

  setUp(() => when(loadAppVersion.call).thenReturn('1.0.0'));

  tearDown(() {
    reset(clearCache);
    reset(openUri);
    reset(resetKeys);
    reset(loadAppVersion);
  });

  test(
    'initial state contains the app version.',
    () => expect(build().state, const SettingsInitial(version: '1.0.0')),
  );

  blocTest<SettingsCubit, SettingsState>(
    'clearCache emits SettingsCacheOnSuccess.',
    setUp: () => when(clearCache.call).thenAnswer((_) => Future<void>.value()),
    build: build,
    act: (cubit) => cubit.clearCache(),
    expect: () => const [SettingsCacheOnSuccess(version: '1.0.0')],
    verify: (_) => verify(clearCache.call).called(1),
  );

  blocTest<SettingsCubit, SettingsState>(
    'clearCache emits SettingsCacheOnFailure on AppException.',
    setUp: () => when(clearCache.call).thenThrow(const ImageStorageException()),
    build: build,
    act: (cubit) => cubit.clearCache(),
    expect: () => const [SettingsCacheOnFailure(version: '1.0.0')],
  );

  blocTest<SettingsCubit, SettingsState>(
    'clearCache emits a repeated success again.',
    setUp: () => when(clearCache.call).thenAnswer((_) => Future<void>.value()),
    build: build,
    seed: () => const SettingsCacheOnSuccess(version: '1.0.0'),
    act: (cubit) => cubit.clearCache(),
    expect: () => const [
      SettingsInitial(version: '1.0.0'),
      SettingsCacheOnSuccess(version: '1.0.0'),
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
    expect: () => const [SettingsFeedbackOnFailure(version: '1.0.0')],
  );

  blocTest<SettingsCubit, SettingsState>(
    'openFeedback emits a repeated failure again.',
    setUp: () => when(
      () => openUri(Config.githubDiscussionUri),
    ).thenThrow(const LauncherException()),
    build: build,
    seed: () => const SettingsFeedbackOnFailure(version: '1.0.0'),
    act: (cubit) => cubit.openFeedback(),
    expect: () => const [
      SettingsInitial(version: '1.0.0'),
      SettingsFeedbackOnFailure(version: '1.0.0'),
    ],
  );

  blocTest<SettingsCubit, SettingsState>(
    'resetKeys emits SettingsResetOnSuccess.',
    setUp: () => when(resetKeys.call).thenAnswer((_) => Future<void>.value()),
    build: build,
    act: (cubit) => cubit.resetKeys(),
    expect: () => const [SettingsResetOnSuccess(version: '1.0.0')],
    verify: (_) => verify(resetKeys.call).called(1),
  );

  blocTest<SettingsCubit, SettingsState>(
    'resetKeys emits SettingsResetOnFailure on AppException.',
    setUp: () => when(resetKeys.call).thenThrow(const KeyStorageException()),
    build: build,
    act: (cubit) => cubit.resetKeys(),
    expect: () => const [SettingsResetOnFailure(version: '1.0.0')],
  );

  blocTest<SettingsCubit, SettingsState>(
    'resetKeys emits a repeated success again.',
    setUp: () => when(resetKeys.call).thenAnswer((_) => Future<void>.value()),
    build: build,
    seed: () => const SettingsResetOnSuccess(version: '1.0.0'),
    act: (cubit) => cubit.resetKeys(),
    expect: () => const [
      SettingsInitial(version: '1.0.0'),
      SettingsResetOnSuccess(version: '1.0.0'),
    ],
  );

  blocTest<SettingsCubit, SettingsState>(
    'resetKeys emits a repeated failure again.',
    setUp: () => when(resetKeys.call).thenThrow(const KeyStorageException()),
    build: build,
    seed: () => const SettingsResetOnFailure(version: '1.0.0'),
    act: (cubit) => cubit.resetKeys(),
    expect: () => const [
      SettingsInitial(version: '1.0.0'),
      SettingsResetOnFailure(version: '1.0.0'),
    ],
  );
}
