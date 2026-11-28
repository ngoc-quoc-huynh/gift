import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/ui/blocs/settings_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../mocks.dart';

void main() {
  final openUri = MockOpenUriUseCase();
  final loadAppVersion = MockLoadAppVersionUseCase();

  setUp(() => when(loadAppVersion.call).thenReturn('1.0.0'));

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
    act: (cubit) => cubit.openFeedback(uri),
    expect: () => const <SettingsState>[],
    verify: (_) => verify(() => openUri(uri)).called(1),
  );
}
