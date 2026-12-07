import 'package:flutter_test/flutter_test.dart';
import 'package:gift_box_satisfactory/ui/blocs/app_version/app_version_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../mocks.dart';

void main() {
  final loadAppVersion = MockLoadAppVersionUseCase();

  test('initial state is the app version.', () {
    when(loadAppVersion.call).thenReturn('1.0.0');
    final cubit = AppVersionCubit(loadAppVersion);
    addTearDown(cubit.close);

    expect(cubit.state, '1.0.0');
  });
}
