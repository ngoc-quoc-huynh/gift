import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/domain/exceptions/launcher_exception.dart';
import 'package:gift_box_satisfactory/ui/blocs/settings_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final openUri = MockOpenUriUseCase();
  final loadAppVersion = MockLoadAppVersionUseCase();

  setUp(() => when(loadAppVersion.call).thenReturn('1.0.0'));

  tearDown(() => reset(openUri));

  test(
    'initial state carries the app version.',
    () => expect(
      SettingsCubit(openUri, loadAppVersion).state,
      const SettingsState(version: '1.0.0'),
    ),
  );

  final uri = Uri.parse('https://example.com');
  blocTest<SettingsCubit, SettingsState>(
    'openFeedback opens the uri.',
    setUp: () => when(() => openUri(uri)).thenAnswer((_) => Future.value()),
    build: () => SettingsCubit(openUri, loadAppVersion),
    act: (cubit) async => expect(await cubit.openFeedback(uri), isTrue),
    expect: () => const <SettingsState>[],
    verify: (_) => verify(() => openUri(uri)).called(1),
  );

  test('openFeedback returns false when no app can open the link.', () async {
    when(() => openUri(uri)).thenThrow(const LauncherException());
    final cubit = SettingsCubit(openUri, loadAppVersion);
    addTearDown(cubit.close);

    expect(await cubit.openFeedback(uri), isFalse);
  });
}
