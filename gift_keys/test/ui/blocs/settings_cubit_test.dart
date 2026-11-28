import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_keys/ui/blocs/settings_cubit.dart';
import 'package:gift_keys/ui/resources/config.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final clearCache = MockClearCacheUseCase();
  final openUri = MockOpenUriUseCase();
  final loadAppVersion = MockLoadAppVersionUseCase();

  SettingsCubit build() => SettingsCubit(clearCache, openUri, loadAppVersion);

  setUp(() => when(loadAppVersion.call).thenReturn('1.0.0'));

  tearDown(() {
    reset(clearCache);
    reset(openUri);
    reset(loadAppVersion);
  });

  test(
    'initial state contains the app version.',
    () => expect(build().state, const SettingsState(version: '1.0.0')),
  );

  blocTest<SettingsCubit, SettingsState>(
    'clearCache clears the cache.',
    setUp: () => when(clearCache.call).thenAnswer((_) => Future<void>.value()),
    build: build,
    act: (cubit) => cubit.clearCache(),
    expect: () => const <SettingsState>[],
    verify: (_) => verify(clearCache.call).called(1),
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
}
