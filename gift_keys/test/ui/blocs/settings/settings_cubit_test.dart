import 'dart:async';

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

  Future<void> openDiscussion() => openUri(Config.githubDiscussionUri);

  tearDown(() {
    reset(clearCache);
    reset(openUri);
    reset(resetKeys);
  });

  test(
    'initial state is SettingsInitial.',
    () => expect(build().state, const SettingsInitial()),
  );

  group('clearCache', () {
    blocTest<SettingsCubit, SettingsState>(
      'emits SettingsCacheOnSuccess.',
      setUp: () =>
          when(clearCache.call).thenAnswer((_) => Future<void>.value()),
      build: build,
      act: (cubit) => cubit.clearCache(),
      expect: () => const [SettingsCacheOnSuccess()],
      verify: (_) => verify(clearCache.call).called(1),
    );

    blocTest<SettingsCubit, SettingsState>(
      'emits SettingsCacheOnFailure when clearing fails.',
      setUp: () =>
          when(clearCache.call).thenThrow(const ImageStorageException()),
      build: build,
      act: (cubit) => cubit.clearCache(),
      expect: () => const [SettingsCacheOnFailure()],
    );

    blocTest<SettingsCubit, SettingsState>(
      'emits SettingsInitial, then SettingsCacheOnSuccess when it succeeds '
      'again.',
      setUp: () =>
          when(clearCache.call).thenAnswer((_) => Future<void>.value()),
      build: build,
      seed: () => const SettingsCacheOnSuccess(),
      act: (cubit) => cubit.clearCache(),
      expect: () => const [
        SettingsInitial(),
        SettingsCacheOnSuccess(),
      ],
    );

    test('emits nothing when the result arrives after close.', () async {
      final result = Completer<void>();
      when(clearCache.call).thenAnswer((_) => result.future);
      final cubit = build();

      final action = cubit.clearCache();
      await cubit.close();
      result.complete();

      await action;
      expect(cubit.state, const SettingsInitial());
    });

    test('emits nothing when the failure arrives after close.', () async {
      final result = Completer<void>();
      when(clearCache.call).thenAnswer((_) => result.future);
      final cubit = build();

      final action = cubit.clearCache();
      await cubit.close();
      result.completeError(const ImageStorageException());

      await action;
      expect(cubit.state, const SettingsInitial());
    });
  });

  group('openFeedback', () {
    blocTest<SettingsCubit, SettingsState>(
      'opens the discussion page and emits nothing.',
      setUp: () => when(openDiscussion).thenAnswer((_) => Future<void>.value()),
      build: build,
      act: (cubit) => cubit.openFeedback(),
      expect: () => const <SettingsState>[],
      verify: (_) => verify(openDiscussion).called(1),
    );

    blocTest<SettingsCubit, SettingsState>(
      'emits SettingsFeedbackOnFailure when no app can open it.',
      setUp: () => when(openDiscussion).thenThrow(const LauncherException()),
      build: build,
      act: (cubit) => cubit.openFeedback(),
      expect: () => const [SettingsFeedbackOnFailure()],
    );

    blocTest<SettingsCubit, SettingsState>(
      'emits SettingsInitial, then SettingsFeedbackOnFailure when it fails '
      'again.',
      setUp: () => when(openDiscussion).thenThrow(const LauncherException()),
      build: build,
      seed: () => const SettingsFeedbackOnFailure(),
      act: (cubit) => cubit.openFeedback(),
      expect: () => const [
        SettingsInitial(),
        SettingsFeedbackOnFailure(),
      ],
    );

    test('emits nothing when the failure arrives after close.', () async {
      final result = Completer<void>();
      when(openDiscussion).thenAnswer((_) => result.future);
      final cubit = build();

      final action = cubit.openFeedback();
      await cubit.close();
      result.completeError(const LauncherException());

      await action;
      expect(cubit.state, const SettingsInitial());
    });
  });

  group('resetKeys', () {
    blocTest<SettingsCubit, SettingsState>(
      'emits SettingsResetOnSuccess.',
      setUp: () => when(resetKeys.call).thenAnswer((_) => Future<void>.value()),
      build: build,
      act: (cubit) => cubit.resetKeys(),
      expect: () => const [SettingsResetOnSuccess()],
      verify: (_) => verify(resetKeys.call).called(1),
    );

    blocTest<SettingsCubit, SettingsState>(
      'emits SettingsResetOnFailure when resetting fails.',
      setUp: () => when(resetKeys.call).thenThrow(const KeyStorageException()),
      build: build,
      act: (cubit) => cubit.resetKeys(),
      expect: () => const [SettingsResetOnFailure()],
    );

    blocTest<SettingsCubit, SettingsState>(
      'emits SettingsInitial, then SettingsResetOnSuccess when it succeeds '
      'again.',
      setUp: () => when(resetKeys.call).thenAnswer((_) => Future<void>.value()),
      build: build,
      seed: () => const SettingsResetOnSuccess(),
      act: (cubit) => cubit.resetKeys(),
      expect: () => const [
        SettingsInitial(),
        SettingsResetOnSuccess(),
      ],
    );

    test('emits nothing when the result arrives after close.', () async {
      final result = Completer<void>();
      when(resetKeys.call).thenAnswer((_) => result.future);
      final cubit = build();

      final action = cubit.resetKeys();
      await cubit.close();
      result.complete();

      await action;
      expect(cubit.state, const SettingsInitial());
    });

    test('emits nothing when the failure arrives after close.', () async {
      final result = Completer<void>();
      when(resetKeys.call).thenAnswer((_) => result.future);
      final cubit = build();

      final action = cubit.resetKeys();
      await cubit.close();
      result.completeError(const KeyStorageException());

      await action;
      expect(cubit.state, const SettingsInitial());
    });
  });
}
